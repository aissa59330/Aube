pragma Singleton
// Sortie audio courante : AirPods (par modèle), casque ou haut-parleurs (+ batterie si Bluetooth).
//   utilisé par la pastille de volume (OSD) et l'icône de son de la barre.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Bluetooth

Singleton {
    id: o
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [o.sink] }

    readonly property string desc: sink ? (sink.description || sink.nickname || "") : ""
    readonly property var props: sink && sink.properties ? sink.properties : ({})
    readonly property bool bt: sink ? (sink.name || "").indexOf("bluez") === 0 : false
    readonly property string btAddr: (props["api.bluez5.address"] || "").toUpperCase()

    // ── modèle Apple : lu dans le Modalias Bluetooth (marche même si les écouteurs sont renommés) ──
    //   v004C = Apple ; pXXXX = produit
    property string product: ""
    readonly property var apple: ({
        "2002": "airpods", "200F": "airpods", "2013": "airpods", "2019": "airpods", "201B": "airpods",
        "200E": "airpodsPro", "2014": "airpodsPro", "2024": "airpodsPro", "2027": "airpodsPro",
        "200A": "airpodsMax", "201F": "airpodsMax"
    })
    onBtAddrChanged: { product = ""; if (btAddr) info.running = true; }
    Component.onCompleted: if (btAddr) info.running = true
    Process {
        id: info
        command: ["bluetoothctl", "info", o.btAddr]
        stdout: StdioCollector { onStreamFinished: {
            var m = /Modalias:\s*bluetooth:v004Cp([0-9A-F]{4})/i.exec(text);
            o.product = m ? m[1].toUpperCase() : "";
        } }
    }

    // « airpods », « airpodsPro », « airpodsMax », « headphones » ou « speaker »
    readonly property string kind: {
        if (apple[product]) return apple[product];
        // secours : d'après le nom
        if (/airpods\s*max/i.test(desc)) return "airpodsMax";
        if (/airpods\s*pro/i.test(desc)) return "airpodsPro";
        if (/airpods/i.test(desc)) return "airpods";
        var ff = props["device.form-factor"] || "";
        if (bt || /headphone|headset|casque|buds|écouteur|earphone/i.test(desc)
            || ff === "headphone" || ff === "headset" || ff === "hands-free") return "headphones";
        return "speaker";
    }

    // batterie de l'appareil Bluetooth (-1 si inconnue)
    readonly property var btDev: {
        if (!btAddr) return null;
        var v = Bluetooth.devices.values;
        for (var i = 0; i < v.length; i++) if ((v[i].address || "").toUpperCase() === btAddr) return v[i];
        return null;
    }
    // AirPods : BlueZ ne donne pas leur batterie, on la lit dans leurs annonces BLE (~/.local/bin/aube-airpods-battery)
    readonly property bool isPods: kind.indexOf("airpods") === 0
    property var pods: null
    // relance le lecteur quand le modèle est connu (l'identifiant filtre les AirPods des voisins)
    function podsRestart() {
        podsProc.running = false;
        if (isPods && product !== "") Qt.callLater(function () { podsProc.running = true; });
    }
    onIsPodsChanged: podsRestart()
    onProductChanged: podsRestart()
    Process {
        id: podsProc
        command: [Quickshell.env("HOME") + "/.local/bin/aube-airpods-battery", o.product]
        stdout: SplitParser { onRead: l => {
            try { o.pods = JSON.parse(l); } catch (e) { return; }
            // boîtier : connu seulement quand un écouteur est rangé dedans → on garde la dernière valeur vue
            if (o.pods.case !== null && o.pods.case !== undefined) {
                o.caseAt = Date.now(); o.caseLast = o.pods.case;
                caseFile.setText(JSON.stringify({ pct: o.caseLast, at: o.caseAt, charging: !!o.pods.chargingCase }));
            }
        } }
        onRunningChanged: if (!running) o.pods = null
    }
    readonly property int battery: {
        if (pods) {
            var v = [pods.left, pods.right].filter(function (x) { return x !== null && x !== undefined; });
            if (v.length) return Math.min.apply(null, v);
        }
        return btDev && btDev.batteryAvailable ? Math.round(btDev.battery * 100) : -1;
    }
    // ── boîtier : dernière charge connue (gardée dans ~/.cache/aube/airpods-case.json) ──
    property int caseLast: -1
    property real caseAt: 0
    property real now: Date.now()
    Timer { interval: 60000; running: o.caseLast >= 0; repeat: true; onTriggered: o.now = Date.now() }
    FileView {
        id: caseFile
        path: Quickshell.env("HOME") + "/.cache/aube/airpods-case.json"
        printErrors: false
        onLoaded: { try { var j = JSON.parse(text()); o.caseAt = j.at; o.caseLast = j.pct; } catch (e) {} }
    }
    readonly property bool caseLive: pods !== null && pods.case !== null && pods.case !== undefined
    // « Boîtier 60 % », avec l'âge de la mesure si elle date (« Boîtier 60 % · 2 h »)
    readonly property string caseText: {
        if (!isPods || caseLast < 0) return "";
        var t = Tr.s("Boîtier") + " " + caseLast + " %";
        if (caseLive) return t;
        var m = Math.floor((now - caseAt) / 60000);
        if (m < 5) return t;
        return t + " · " + (m < 60 ? m + " min" : m < 1440 ? Math.floor(m / 60) + " h" : Math.floor(m / 1440) + " " + Tr.s("j"));
    }

    // texte court : « 80 % », ou « G 80 % · D 60 % » si les deux écouteurs sont très différents
    readonly property string batteryText: {
        if (pods && pods.left !== null && pods.right !== null && Math.abs(pods.left - pods.right) > 10)
            return Tr.s("G") + " " + pods.left + " % · " + Tr.s("D") + " " + pods.right + " %";
        return battery >= 0 ? battery + " %" : "";
    }

    // ── icônes 24×24 (trait) ──
    readonly property var icons: ({
        // AirPods : tête ronde + longue tige
        airpods: "M3.5 7a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0M9.5 9.5V20M13.5 7a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0M14.5 9.5V20",
        // AirPods Pro : embout en silicone + tige courte
        airpodsPro: "M4.2 8.5a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0-6.6 0M1.8 11.6a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0M9.3 11.2V16.5"
                  + "M13.2 8.5a3.3 3.3 0 1 0 6.6 0a3.3 3.3 0 1 0-6.6 0M19.4 11.6a1.4 1.4 0 1 0 2.8 0a1.4 1.4 0 1 0-2.8 0M14.7 11.2V16.5",
        // AirPods Max : arceau + coussinets rectangulaires
        airpodsMax: "M4 13v-2a8 8 0 0 1 16 0v2M8.5 4.8h7M3 13h4v7H4.5A1.5 1.5 0 0 1 3 18.5zM21 13h-4v7h2.5a1.5 1.5 0 0 0 1.5-1.5z",
        headphones: "M3 18v-6a9 9 0 0 1 18 0v6M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z"
    })

    // ── icône d'un appareil Bluetooth quelconque (listes Bluetooth, Réglages) ──
    //   modèle Apple de chaque appareil connu : adresse → identifiant produit (Modalias)
    property var models: ({})
    readonly property int devCount: Bluetooth.devices.values.length
    onDevCountChanged: scanModels.running = true
    Process {
        id: scanModels
        running: true
        command: ["sh", "-c", "bluetoothctl devices Paired | while read -r _ a _; do printf '%s ' \"$a\"; bluetoothctl info \"$a\" | grep -o 'v004Cp[0-9A-Fa-f]\\{4\\}' | head -1; echo; done"]
        stdout: StdioCollector { onStreamFinished: {
            var m = {};
            text.split("\n").forEach(function (l) {
                var r = /^([0-9A-F:]{17})\s+v004Cp([0-9A-F]{4})/i.exec(l.trim());
                if (r) m[r[1].toUpperCase()] = r[2].toUpperCase();
            });
            o.models = m;
        } }
    }
    function devKind(dev) {
        if (!dev) return "";
        var k = apple[models[(dev.address || "").toUpperCase()] || ""];
        if (k) return k;
        var n = dev.name || dev.deviceName || "";
        if (/airpods\s*max/i.test(n)) return "airpodsMax";
        if (/airpods\s*pro/i.test(n)) return "airpodsPro";
        if (/airpods/i.test(n)) return "airpods";
        if (/^audio-head/.test(dev.icon || "")
            || /buds|headphone|headset|casque|écouteur|earphone|\bjbl\b|bose|beats|\bwh-|\bwf-|soundcore/i.test(n)) return "headphones";
        return "";
    }
    // batterie à afficher pour un appareil : celle des AirPods (lue en BLE) s'il s'agit de la sortie actuelle
    function devBattery(dev) {
        if (dev && isPods && (dev.address || "").toUpperCase() === btAddr && batteryText) return batteryText;
        return dev && dev.batteryAvailable ? Math.round(dev.battery * 100) + " %" : "";
    }
    // chemin SVG, ou "" pour garder l'icône du système
    function devIcon(dev) { var k = devKind(dev); return icons[k] || ""; }

    // icône selon la sortie et le niveau ; muet : l'appareil est barré
    function icon(level, muted) {
        if (icons[kind]) return icons[kind] + (muted ? "M3 3l18 18" : "");
        return muted || level < 0.01 ? "M4 9h4l5-4v14l-5-4H4zM17 9l4 6M21 9l-4 6"
             : level < 0.5 ? "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6"
             : "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11";
    }
}
