pragma Singleton
// Minuteur libre : lancé depuis le menu de l'heure (clic droit), affiché à côté de l'heure.
//   qs -c Aube ipc call timer start 5   ·   pause   ·   stop   ·   add 1
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: c
    property bool active: false
    property bool paused: false
    property real endAt: 0                // fin prévue (ms), quand il tourne
    property int total: 0                 // durée choisie (s), pour l'anneau
    property int left: 0                  // secondes restantes
    property int lastTotal: 0             // dernière durée lancée (pour « relancer »)
    readonly property real progress: total > 0 ? 1 - left / total : 0
    signal rang()                         // fin : l'alerte s'affiche

    function start(secs) {
        secs = Math.max(1, Math.round(secs));
        total = secs; lastTotal = secs; left = secs;
        endAt = Date.now() + secs * 1000;
        paused = false; active = true;
    }
    function pause() {
        if (!active) return;
        if (paused) { endAt = Date.now() + left * 1000; paused = false; }
        else { tick(); paused = true; }
    }
    function stop() { active = false; paused = false; left = 0; total = 0; }
    function add(secs) {
        if (!active) { start(secs); return; }
        left = Math.max(1, left + secs); total = Math.max(total + secs, left);
        if (!paused) endAt = Date.now() + left * 1000;
    }
    function tick() {
        if (!active || paused) return;
        left = Math.max(0, Math.ceil((endAt - Date.now()) / 1000));
        if (left <= 0) { active = false; rang(); }
    }
    // « 4:59 », « 1:02:30 »
    function fmt(s) {
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60;
        return (h > 0 ? h + ":" + (m < 10 ? "0" : "") : "") + m + ":" + (r < 10 ? "0" : "") + r;
    }
    // « 5 min », « 1 h 30 », « 45 s »
    function label(s) {
        if (s < 60) return s + " s";
        var h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60);
        return h > 0 ? h + " h" + (m ? " " + (m < 10 ? "0" : "") + m : "") : m + " min";
    }

    Timer { interval: 250; repeat: true; running: c.active && !c.paused; onTriggered: c.tick() }

    // ── mode cours : pendant un cours, le minuteur montre tout seul le temps jusqu'à la fin ──
    //   (un minuteur lancé à la main reste prioritaire)
    readonly property var course: Config.s.edtTimer !== false ? Schedule.current : null
    property int courseLeft: 0
    // en concentration, sa pastille montre déjà le temps : pas de doublon
    readonly property bool courseMode: !active && !Focus.active && course !== null && courseLeft > 0
    readonly property real courseProgress: course ? 1 - courseLeft / Math.max(1, (course.end - course.start) / 1000) : 0
    readonly property bool shown: active || courseMode
    function courseTick() { courseLeft = course ? Math.max(0, Math.ceil((course.end - Date.now()) / 1000)) : 0; }
    onCourseChanged: courseTick()
    Timer { interval: 1000; repeat: true; running: c.course !== null; onTriggered: c.courseTick() }

    IpcHandler {
        target: "timer"
        function start(min: real): void { c.start(min * 60); }
        function pause(): void { c.pause(); }
        function stop(): void { c.stop(); }
        function add(min: real): void { c.add(min * 60); }
        function left(): string { return c.active ? c.fmt(c.left) + (c.paused ? " (pause)" : "") : Tr.s("(arrêté)"); }
    }
}
