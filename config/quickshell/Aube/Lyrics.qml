pragma Singleton
// Paroles synchronisées du morceau en cours (aube-lyrics → LRCLIB, gardées en cache).
// Double-clic sur la musique dans la barre : le titre laisse la place à la ligne chantée.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: l
    property bool shown: false                 // paroles demandées (double-clic)
    property string status: ""                 // "" (en cours) · ok · instrumental · none · error
    property var lines: []                     // [[secondes, "texte"], …]
    property real pos: 0
    readonly property string key: Player.has ? Player.artist + "\n" + Player.title : ""
    readonly property bool active: shown && Player.has

    function toggle() { shown = !shown; if (shown) fetch(); }

    function fetch() {
        if (!active) return;
        status = ""; lines = [];
        proc.running = false;
        proc.command = [Quickshell.env("HOME") + "/.local/bin/aube-lyrics", Player.artist, Player.title, String(Math.round(Player.length || 0))];
        proc.running = true;
    }
    onKeyChanged: if (active) fetch()

    // ligne en cours : la dernière dont l'heure est passée (0,25 s d'avance pour suivre la voix)
    readonly property int idx: {
        var a = lines, t = pos + 0.25, lo = 0, hi = a.length - 1, r = -1;
        while (lo <= hi) { var mid = (lo + hi) >> 1; if (a[mid][0] <= t) { r = mid; lo = mid + 1; } else hi = mid - 1; }
        return r;
    }
    // mot par mot : LRCLIB ne donne que l'heure de chaque ligne, alors les mots sont répartis
    // sur la ligne selon leur longueur (la ligne dure jusqu'à la suivante, ~0,08 s par lettre au plus)
    // et on n'affiche que les derniers mots chantés (28 caractères max) : une pastille courte
    readonly property var cutInfo: {
        if (idx < 0 || lines[idx][1] === "") return { pre: "", last: "♪", key: "i" + idx };
        var text = lines[idx][1];
        var w = text.split(/\s+/), start = lines[idx][0];
        var gap = idx + 1 < lines.length ? lines[idx + 1][0] - start : 5;
        var chars = 0;
        for (var i = 0; i < w.length; i++) chars += w[i].length + 1;
        var dur = Math.max(0.6, Math.min(gap - 0.15, chars * 0.08));
        var done = Math.max(0, (pos + 0.25 - start) / dur) * chars;
        var cur = 0, acc = 0;
        for (i = 0; i < w.length; i++) { acc += w[i].length + 1; cur = i; if (acc > done) break; }
        var pre = "", n = w[cur].length;
        for (i = cur - 1; i >= 0 && n + w[i].length + 1 <= 28; i--) { pre = w[i] + (pre ? " " + pre : ""); n += w[i].length + 1; }
        return { pre: pre, last: w[cur], key: idx + ":" + cur };
    }
    readonly property string words: cutInfo.pre ? cutInfo.pre + " " + cutInfo.last : cutInfo.last
    // pour l'animation de la barre : mots déjà chantés, mot en cours, et un identifiant qui change à chaque mot
    readonly property bool sync: status === "ok"
    readonly property string pre: sync ? cutInfo.pre : ""
    readonly property string last: sync ? cutInfo.last : line
    readonly property string wordKey: sync ? cutInfo.key : status
    // texte à afficher dans la barre
    readonly property string line: status === "" ? Tr.s("Recherche des paroles…")
        : status === "instrumental" ? "♪  " + Tr.s("Instrumental")
        : status === "none" ? Tr.s("Pas de paroles")
        : status === "error" ? Tr.s("Hors ligne")
        : words

    // qs -c Aube ipc call lyrics toggle   (pour un raccourci clavier)
    IpcHandler { target: "lyrics"; function toggle(): void { l.toggle(); }
        function get(): string { return JSON.stringify({ active: l.active, has: Player.has, playing: Player.playing, title: Player.title, shown: l.shown, status: l.status, n: l.lines.length, idx: l.idx, pos: l.pos, pre: l.pre, last: l.last }); } }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                try { var d = JSON.parse(text); l.lines = d.lines || []; l.status = d.status || "none"; }
                catch (e) { l.status = "error"; }
            }
        }
    }

    // position fine (8 fois par seconde) seulement quand les paroles sont affichées
    Timer {
        interval: 120; repeat: true; triggeredOnStart: true
        running: l.active && Player.playing
        onTriggered: { var c = Player.cur; if (c) { c.positionChanged(); l.pos = c.positionSupported ? c.position : 0; } }
    }
    Connections { target: Player; function onPositionChanged() { if (!Player.playing) l.pos = Player.position; } }
}
