pragma Singleton
// Wi-Fi (NetworkManager via nmcli) et Bluetooth (BlueZ) : état partagé par le menu de la barre et le centre de contrôle.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Singleton {
    id: root
    // liste affichée en ce moment : menu de la barre ou page du centre de contrôle
    readonly property string view: Ui.popup === "wifi" || Ui.popup === "bt" ? Ui.popup : (Ui.popup === "cc" ? Ui.ccPage : "")
    readonly property bool scanning: scanProc.running

    // ── batterie faible d'un appareil Bluetooth (casque, souris…) : une alerte à 15 %, une seule fois ──
    property var lowWarned: ({})
    Timer {
        interval: 60000; repeat: true; triggeredOnStart: true
        running: Bluetooth.defaultAdapter !== null
        onTriggered: {
            var a = Bluetooth.defaultAdapter;
            if (!a) return;
            var v = a.devices.values, w = Object.assign({}, root.lowWarned);
            for (var i = 0; i < v.length; i++) {
                var d = v[i];
                if (!d.connected || !d.batteryAvailable) continue;
                var name = (d.name || d.deviceName || Tr.s("Appareil")).replace(/\s+(de|d')\s*\S.*$/i, "");
                if (d.battery <= 0.15 && !w[d.address]) {
                    w[d.address] = true;
                    Quickshell.execDetached(["notify-send", "-a", Tr.s("Bluetooth"), "-i", "battery-low",
                        name + Tr.s(" : batterie faible"), Math.round(d.battery * 100) + Tr.s(" % restants, pense à le recharger.")]);
                } else if (d.battery > 0.3) delete w[d.address];
            }
            root.lowWarned = w;
        }
    }

    // ───────────── Wi-Fi ─────────────
    property bool wifiOn: true
    property var nets: []          // { ssid, signal, secure, enterprise, active, saved }
    property string wifiBusy: ""   // SSID en cours de connexion
    property string wifiError: ""
    property string askPass: ""    // SSID dont on demande le mot de passe

    function splitNm(line) {
        return line.replace(/\\:/g, "\u0001").split(":").map(function (s) { return s.replace(/\u0001/g, ":"); });
    }
    function scan(rescan) {
        if (scanProc.running) return;
        scanProc.command = ["sh", "-c",
            "echo \"R:$(nmcli radio wifi)\"; " +
            "nmcli -t -f NAME,TYPE con show | sed -n 's/:802-11-wireless$//p' | sed 's/^/S:/'; " +
            "nmcli -t -e yes -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan " + (rescan ? "yes" : "no")];
        scanProc.running = true;
    }
    Process {
        id: scanProc
        stdout: StdioCollector {
            onStreamFinished: {
                var saved = {}, seen = {}, out = [], lines = text.split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var l = lines[i];
                    if (!l) continue;
                    if (l.indexOf("R:") === 0) { root.wifiOn = l.slice(2).trim() === "enabled"; continue; }
                    if (l.indexOf("S:") === 0) { saved[l.slice(2)] = true; continue; }
                    var f = root.splitNm(l);
                    if (f.length < 4 || !f[1]) continue;
                    var n = { ssid: f[1], signal: parseInt(f[2]) || 0, secure: f[3] !== "" && f[3] !== "--",
                              enterprise: f[3].indexOf("802.1X") >= 0, active: f[0] === "*" };
                    if (seen[n.ssid] !== undefined) {
                        var o = out[seen[n.ssid]];
                        o.active = o.active || n.active; o.signal = Math.max(o.signal, n.signal);
                        continue;
                    }
                    seen[n.ssid] = out.length; out.push(n);
                }
                for (var j = 0; j < out.length; j++) out[j].saved = !!saved[out[j].ssid];
                out.sort(function (a, b) { return (b.active - a.active) || (b.saved - a.saved) || (b.signal - a.signal); });
                root.nets = out;
                root.syncNets(out);
            }
        }
    }
    readonly property ListModel netModel: ListModel {}
    function syncNets(out) {
        var want = out.map(function (n) { return n.ssid; });
        for (var i = netModel.count - 1; i >= 0; i--) if (want.indexOf(netModel.get(i).ssid) < 0) netModel.remove(i);
        for (var j = 0; j < out.length; j++) {
            var cur = -1;
            for (var k = j; k < netModel.count; k++) if (netModel.get(k).ssid === want[j]) { cur = k; break; }
            if (cur < 0) { netModel.insert(j, out[j]); continue; }
            if (cur !== j) netModel.move(cur, j, 1);
            var o = netModel.get(j), n = out[j];
            // on ne touche qu'aux valeurs qui ont changé
            ["signal", "secure", "enterprise", "active", "saved"].forEach(function (key) { if (o[key] !== n[key]) netModel.setProperty(j, key, n[key]); });
        }
    }
    function wifiClick(n) {
        wifiError = "";
        if (n.active) { run(["nmcli", "con", "down", "id", n.ssid], n.ssid, false); return; }
        if (n.saved) { run(["nmcli", "con", "up", "id", n.ssid], n.ssid, false); return; }
        if (n.enterprise) { wifiError = "« " + n.ssid + Tr.s(" » demande un identifiant d'entreprise : configure-le une fois avec nmtui."); return; }
        if (n.secure) { askPass = askPass === n.ssid ? "" : n.ssid; return; }
        run(["nmcli", "dev", "wifi", "connect", n.ssid], n.ssid, true);
    }
    function connectWithPass(ssid, pw) {
        askPass = "";
        run(["nmcli", "dev", "wifi", "connect", ssid, "password", pw], ssid, true);
    }
    function run(cmd, ssid, isNew) {
        wifiBusy = ssid;
        actProc.ssid = ssid; actProc.isNew = isNew;
        actProc.command = cmd;
        actProc.running = true;
    }
    Process {
        id: actProc
        property string ssid: ""
        property bool isNew: false
        onExited: (code) => {
            root.wifiBusy = "";
            if (code !== 0) {
                root.wifiError = Tr.s("Connexion à « ") + ssid + Tr.s(" » impossible. Vérifie le mot de passe et réessaie.");
                if (isNew) Quickshell.execDetached(["nmcli", "con", "delete", "id", ssid]);
            }
            root.scan(false);
        }
    }
    function setWifi(on) {
        wifiOn = on;
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]);
        if (on) rescanLater.restart(); else { nets = []; netModel.clear(); }
    }
    Timer { id: rescanLater; interval: 2500; onTriggered: root.scan(true) }
    Timer { interval: 6000; repeat: true; running: root.view === "wifi"; onTriggered: root.scan(false) }

    // ───────────── Bluetooth ─────────────
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: adapter ? adapter.enabled : false
    readonly property var btDevices: adapter ? adapter.devices.values : []
    // listes stables : on n'ajoute / retire que les lignes concernées (pas de reconstruction à chaque signal)
    property var devMap: ({})
    readonly property ListModel pairedModel: ListModel {}
    readonly property ListModel nearModel: ListModel {}
    function syncList(model, devs) {
        var want = devs.map(function (d) { return d.address; });
        for (var i = model.count - 1; i >= 0; i--) if (want.indexOf(model.get(i).addr) < 0) model.remove(i);
        for (var j = 0; j < want.length; j++) {
            var cur = -1;
            for (var k = j; k < model.count; k++) if (model.get(k).addr === want[j]) { cur = k; break; }
            if (cur < 0) model.insert(j, { addr: want[j] });
            else if (cur !== j) model.move(cur, j, 1);
        }
    }
    function syncBt() {
        var v = adapter && btOn ? adapter.devices.values : [], map = {}, p = [], n = [];
        for (var i = 0; i < v.length; i++) {
            var d = v[i];
            map[d.address] = d;
            if (d.paired || d.connected) p.push(d);
            else if (d.deviceName && d.deviceName !== d.address.replace(/:/g, "-")) n.push(d);
        }
        p.sort(function (a, b) { return b.connected - a.connected; });
        var changed = Object.keys(map).sort().join() !== Object.keys(devMap).sort().join();
        // d'abord l'union (les lignes qui partent gardent leur appareil), puis la liste exacte
        if (changed) devMap = Object.assign({}, devMap, map);
        syncList(pairedModel, p);
        syncList(nearModel, n.slice(0, 12));
        if (changed) devMap = map;
    }
    Timer { id: btSync; interval: 180; onTriggered: root.syncBt() }
    Timer { interval: 1500; repeat: true; running: root.view === "bt"; onTriggered: root.syncBt() }
    onBtDevicesChanged: btSync.restart()
    onBtOnChanged: btSync.restart()
    // la recherche démarre une fois le menu ouvert, pour ne pas gêner l'animation
    Timer { id: discoverStart; interval: 450; onTriggered: if (root.adapter && root.view === "bt" && root.btOn) root.adapter.discovering = true }

    function toggleBt() {
        if (!adapter) return;
        adapter.enabled = !adapter.enabled;
        if (adapter.enabled) discoverLater.restart();
    }
    Timer { id: discoverLater; interval: 800; onTriggered: if (root.adapter && root.view === "bt") root.adapter.discovering = true }

    onViewChanged: {
        root.wifiError = ""; root.askPass = "";
        if (view === "wifi") root.scan(true);
        if (view === "bt") { root.syncBt(); discoverStart.restart(); }
        else { discoverStart.stop(); if (root.adapter && root.adapter.discovering) root.adapter.discovering = false; }
    }
}
