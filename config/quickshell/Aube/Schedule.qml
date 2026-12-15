pragma Singleton
// Emploi du temps : lit le lien iCal de l'ENT (réglage « icalUrl »), le garde en cache pour marcher hors ligne,
// et donne le cours en cours / le prochain cours de la journée.
//   qs -c Aube ipc call edt url "https://…"   ·   qs -c Aube ipc call edt refresh
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: s
    readonly property string url: Config.s.icalUrl || ""
    readonly property string cache: Quickshell.env("HOME") + "/.cache/aube/edt.ics"
    property var events: []               // { start, end (ms), title, room, info }, triés
    property real now: Date.now()
    property string error: ""
    property real updated: 0
    readonly property bool loading: fetch.running

    // ── cours de la journée choisie, en cours, prochain ──
    function dayEvents(d) {
        var a = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime(), b = a + 86400000, r = [];
        for (var i = 0; i < events.length; i++) if (events[i].start < b && events[i].end > a) r.push(events[i]);
        return r;
    }
    readonly property var today: { now; return dayEvents(new Date(now)); }
    readonly property var current: { for (var i = 0; i < today.length; i++) if (today[i].start <= now && today[i].end > now) return today[i]; return null; }
    readonly property var next: { for (var i = 0; i < today.length; i++) if (today[i].start > now) return today[i]; return null; }
    // prochain jour qui a des cours (pour le menu quand la journée est finie)
    readonly property var upcoming: {
        now;
        var d = new Date(now);
        for (var k = 1; k <= 7; k++) { var dd = new Date(d.getFullYear(), d.getMonth(), d.getDate() + k), r = dayEvents(dd); if (r.length) return { date: dd, list: r }; }
        return null;
    }

    function hm(ms) { var d = new Date(ms); return d.getHours() + ":" + (d.getMinutes() < 10 ? "0" : "") + d.getMinutes(); }
    // « dans 1 h 05 », « dans 12 min »
    function inTime(ms) {
        var m = Math.max(0, Math.round((ms - now) / 60000)), h = Math.floor(m / 60);
        return h > 0 ? "dans " + h + " h " + ((m % 60) < 10 ? "0" : "") + (m % 60) : "dans " + m + " min";
    }
    // titre court : « R3.02 Algorithmes - TD » → « R3.02 Algorithmes »
    function short(t) { return (t || "").replace(/\s*[-–]\s*(CM|TD|TP)\b.*$/i, "").trim(); }

    // ── lecture du fichier iCal ──
    function unesc(v) { return v.replace(/\\n/gi, "\n").replace(/\\([,;\\])/g, "$1").trim(); }
    function parseDate(key, v) {
        var m = v.match(/^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z)?)?/);
        if (!m) return NaN;
        if (m[4] === undefined) return new Date(+m[1], +m[2] - 1, +m[3]).getTime();
        if (m[7]) return Date.UTC(+m[1], +m[2] - 1, +m[3], +m[4], +m[5], +m[6]);
        return new Date(+m[1], +m[2] - 1, +m[3], +m[4], +m[5], +m[6]).getTime();   // heure locale (TZID=Europe/Paris)
    }
    // ── mise en forme (format de l'UPHF, marche aussi pour un iCal ordinaire) ──
    //   « TD : INFFIS03R3.08 PROBABILITES (T3BUTINFFIS03R3.08) »  →  « R3.08 Probabilites », type « TD »
    //   « PUM 103 (MAUBEUGE) » → « Salle 103 » ; « Prof : OLIVEIRA KATHIA » → « Oliveira Kathia »
    readonly property var keepCaps: ["SI", "SQL", "IHM", "BD", "IA", "UE", Tr.s("SAÉ")]
    function sentence(t) {
        var w = t.toLowerCase().split(" ");
        for (var i = 0; i < w.length; i++) if (keepCaps.indexOf(w[i].toUpperCase()) >= 0) w[i] = w[i].toUpperCase();
        var r = w.join(" ");
        return r.charAt(0).toUpperCase() + r.slice(1);
    }
    function words(t) { return t.toLowerCase().replace(/(^|[\s'-])(\S)/g, (m, a, b) => a + b.toUpperCase()); }
    function tidy(e) {
        var title = e.title || Tr.s("Cours"), type = "", desc = e.desc || "";
        var m = title.match(/^([A-ZÉ ]{2,12}?)\s*:\s*(.*)$/);
        if (m) { type = m[1].trim(); title = m[2]; }
        title = title.replace(/\s*\([^)]*\)?\s*$/, "").replace(/^INF[A-Z]{2,4}\d{2}/, "").replace(/^R?MO\s+/, "");
        var c = title.match(/^(\S*\d\S*)\s+(.*)$/), code = "", name = title;
        if (c) { code = c[1]; name = c[2]; }
        if (/^S\d/.test(code)) code = Tr.s("SAÉ ") + code.slice(1).replace(/-.*$/, "").replace(/\.GP$/, "");
        else if (/^R?MO$/.test(code)) code = "";
        title = (code ? code + " " : "") + (/[a-z]/.test(name) ? name : sentence(name));
        // réservation sans nom : on prend le commentaire (« +Rentrée »)
        var com = desc.match(/Commentaire\s*:\s*\+?(.+)/);
        if (/^RES$/i.test(title.trim()) && com) title = com[1].trim();
        var types = { "AUTO": Tr.s("Autonomie"), "TP APP": "TP", "RES": "" };
        if (types[type] !== undefined) type = types[type];
        var room = (e.room || "").split(/\s*,\s*/).map(r => r.replace(/\s*\([^)]*\)\s*$/, "").replace(/^PUM\s+/, "")
                       .replace(/^(\d+\w?)$/, Tr.s("Salle $1")).replace(/^AMPHI\b/i, Tr.s("Amphi"))).filter(x => x).join(", ");
        var prof = desc.match(/Prof\s*:\s*(.+)/), info = [];
        if (type) info.push(type);
        if (prof) info.push(prof[1].split(/\s*,\s*/).map(words).join(", "));
        else if (!m && desc && !/^(Reservation|Enseignement)/.test(desc)) info.push(desc.split("\n")[0]);
        return { start: e.start, end: e.end, title: title.trim(), room: room, info: info.join(" · ") };
    }
    function parse(txt) {
        var lines = txt.replace(/\r\n[ \t]/g, "").replace(/\n[ \t]/g, "").split(/\r?\n/), out = [], e = null;
        var lim = Date.now() - 2 * 86400000;
        for (var i = 0; i < lines.length; i++) {
            var l = lines[i];
            if (l === "BEGIN:VEVENT") { e = {}; continue; }
            if (l === "END:VEVENT") {
                if (e && isFinite(e.start) && (!isFinite(e.end) || e.end >= lim)) {
                    if (!isFinite(e.end)) e.end = e.start + 3600000;
                    out.push(tidy(e));
                }
                e = null; continue;
            }
            if (!e) continue;
            var c = l.indexOf(":"); if (c < 0) continue;
            var key = l.substring(0, c), val = l.substring(c + 1), name = key.split(";")[0];
            if (name === "DTSTART") e.start = parseDate(key, val);
            else if (name === "DTEND") e.end = parseDate(key, val);
            else if (name === "SUMMARY") e.title = unesc(val);
            else if (name === "LOCATION") e.room = unesc(val).replace(/\n/g, ", ");
            else if (name === "DESCRIPTION") e.desc = unesc(val);
        }
        out.sort((a, b) => a.start - b.start);
        return out;
    }

    // dernier cours connu : quand il approche, le fichier exporté arrive au bout
    readonly property real lastEnd: events.length ? events[events.length - 1].end : 0
    readonly property bool stale: url === "" && events.length > 0 && lastEnd < now + 7 * 86400000
    property bool hasFile: false          // un emploi du temps est en cache (lien ou fichier importé)

    function load() { reader.running = true; }
    // avec un lien : téléchargement ; sans lien : on prend le plus récent Edt*.ics de Téléchargements s'il est plus neuf
    // source UPHF : c'est aube-edt qui télécharge (chaque matin ou bouton « Mettre à jour ») ; ici on relit le cache
    function refresh() {
        if (source === "uphf") { load(); return; }
        if (fetch.running) return;
        fetch.command = ["sh", "-c", 'mkdir -p "$(dirname "$2")"; '
            + 'if [ -n "$1" ]; then curl -sfL --max-time 25 "$1" -o "$2.tmp" && grep -q BEGIN:VCALENDAR "$2.tmp" && mv "$2.tmp" "$2"; exit $?; fi; '
            + 'f=$(ls -t "$HOME"/Téléchargements/Edt*.ics "$HOME"/Downloads/Edt*.ics 2>/dev/null | head -1); '
            + 'if [ -n "$f" ] && { [ ! -e "$2" ] || [ "$f" -nt "$2" ]; } && grep -q BEGIN:VCALENDAR "$f"; then cp "$f" "$2"; fi; exit 0',
            "edt", url, cache];
        fetch.running = true;
    }
    Process {
        id: fetch
        onExited: code => { s.error = code === 0 ? "" : Tr.s("Téléchargement impossible (hors ligne ou lien invalide)"); if (code === 0) s.updated = Date.now(); s.load(); }
    }
    Process {
        id: reader
        command: ["sh", "-c", 'cat "$1" 2>/dev/null', "edt", s.cache]
        stdout: StdioCollector { onStreamFinished: { s.events = s.parse(text); s.hasFile = text.indexOf("BEGIN:VCALENDAR") >= 0; } }
    }
    // ── source : « ical » (lien ou fichier .ics) ou « uphf » (connexion à l'ENT, identifiants dans le trousseau) ──
    readonly property string source: Config.s.edtSource || "ical"
    readonly property string bin: Quickshell.env("HOME") + "/.local/bin/aube-edt"
    property string uphfUser: ""          // identifiant (~/.config/aube/edt-user)
    property bool uphfHasPw: false        // un mot de passe est rangé dans le trousseau (sa valeur n'est jamais lue ici)
    property bool uphfDaily: false        // minuteur systemd aube-edt.timer activé
    property string syncMsg: ""           // résultat de la dernière mise à jour
    property bool syncOk: true
    readonly property bool syncing: syncProc.running
    function checkUphf() { uphfState.running = true; }
    Process {
        id: uphfState
        command: ["sh", "-c", 'cat "$HOME/.config/aube/edt-user" 2>/dev/null | head -1; echo "|"; '
            + 'secret-tool lookup service aube-cas >/dev/null 2>&1 && echo pw || echo nopw; '
            + 'systemctl --user is-enabled aube-edt.timer 2>/dev/null']
        stdout: StdioCollector { onStreamFinished: {
            var p = text.split("|");
            s.uphfUser = p[0].trim();
            var r = (p[1] || "").trim().split("\n");
            s.uphfHasPw = r[0] === "pw";
            s.uphfDaily = (r[1] || "") === "enabled";
        } }
    }
    function setUser(u) {
        u = u.trim();
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$HOME/.config/aube" && printf "%s\n" "$1" > "$HOME/.config/aube/edt-user" && chmod 600 "$HOME/.config/aube/edt-user"', "edt", u]);
        uphfUser = u;
    }
    // le mot de passe passe par l'entrée standard de secret-tool : jamais en argument, jamais dans un fichier
    property string pendingPw: ""
    function setPassword(pw) {
        if (!pw) return;
        pendingPw = pw;
        pwStore.running = true;
    }
    Process {
        id: pwStore
        command: ["secret-tool", "store", "--label=CAS UPHF (Aube)", "service", "aube-cas"]
        stdinEnabled: true
        onStarted: { write(s.pendingPw); s.pendingPw = ""; stdinEnabled = false; }
        onExited: code => { stdinEnabled = true; s.checkUphf(); if (code === 0 && s.uphfUser) s.sync(); }
    }
    function forgetPassword() { Quickshell.execDetached(["secret-tool", "clear", "service", "aube-cas"]); uphfHasPw = false; }
    function sync() { if (!syncProc.running) { syncMsg = ""; syncProc.running = true; } }
    Process {
        id: syncProc
        command: [s.bin]
        stdout: StdioCollector { id: syncOut }
        stderr: StdioCollector { id: syncErr }
        onExited: code => {
            s.syncOk = code === 0;
            var m = (code === 0 ? syncOut.text : syncErr.text).trim().replace(/^aube-edt : /, "");
            s.syncMsg = m ? m.charAt(0).toUpperCase() + m.slice(1) : (code === 0 ? Tr.s("À jour") : Tr.s("Échec"));
            s.updated = Date.now();
            s.load();
        }
    }
    function setDaily(on) {
        Quickshell.execDetached(["systemctl", "--user", on ? "enable" : "disable", "--now", "aube-edt.timer"]);
        uphfDaily = on;
    }
    onSourceChanged: { checkUphf(); refresh(); }

    onUrlChanged: refresh()
    Component.onCompleted: { load(); refresh(); checkUphf(); }
    // l'heure avance toutes les 30 s ; le lien est relu toutes les 30 min, Téléchargements toutes les 2 min
    Timer { interval: 30000; repeat: true; running: true; onTriggered: s.now = Date.now() }
    Timer { interval: s.url ? 1800000 : 120000; repeat: true; running: true; onTriggered: s.refresh() }

    IpcHandler {
        target: "edt"
        function url(u: string): void { Config.set("icalUrl", u); }
        function refresh(): void { s.refresh(); }
        function reload(): void { s.load(); }
        function source(v: string): void { Config.set("edtSource", v); }
        function sync(): void { s.sync(); }
        function next(): string { return s.current ? Tr.s("en cours : ") + s.current.title + " " + s.current.room : s.next ? s.hm(s.next.start) + " " + s.next.title + " " + s.next.room : "(rien)"; }
    }
}
