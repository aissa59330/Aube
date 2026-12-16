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
    // texte à afficher dans la barre
    readonly property string line: status === "" ? Tr.s("Recherche des paroles…")
        : status === "instrumental" ? "♪  " + Tr.s("Instrumental")
        : status === "none" ? Tr.s("Pas de paroles pour ce morceau")
        : status === "error" ? Tr.s("Paroles indisponibles (hors ligne)")
        : idx < 0 || lines[idx][1] === "" ? "♪" : lines[idx][1]

    // qs -c Aube ipc call lyrics toggle   (pour un raccourci clavier)
    IpcHandler { target: "lyrics"; function toggle(): void { l.toggle(); } }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                try { var d = JSON.parse(text); l.lines = d.lines || []; l.status = d.status || "none"; }
                catch (e) { l.status = "error"; }
            }
        }
    }

    // position fine (4 fois par seconde) seulement quand les paroles sont affichées
    Timer {
        interval: 250; repeat: true; triggeredOnStart: true
        running: l.active && Player.playing
        onTriggered: { var c = Player.cur; if (c) { c.positionChanged(); l.pos = c.positionSupported ? c.position : 0; } }
    }
    Connections { target: Player; function onPositionChanged() { if (!Player.playing) l.pos = Player.position; } }
}
