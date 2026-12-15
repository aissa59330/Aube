pragma Singleton
// Mode concentration : minuteur Pomodoro (travail puis pause, en boucle) avec « Ne pas déranger ».
//   Pendant le travail, les notifications sont masquées ; pendant la pause, elles reviennent.
//   Heure de fin facultative : la séance s'arrête seule à l'heure choisie (ex. 18:00).
//   qs -c Epure ipc call focus toggle | until 18:00 | until ""
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: f
    property bool active: false
    property bool pause: false            // false = travail, true = pause
    property int rounds: 0                // séances de travail terminées
    property real startAt: 0
    property real phaseEnd: 0             // fin normale de la phase (travail ou pause)
    // avec une heure de fin, le travail dure d'une traite jusqu'à cette heure (plus de coupure au bout de 25/60 min)
    readonly property real endAt: untilAt > 0 && !pause ? untilAt : phaseEnd
    property int left: 0                  // secondes restantes
    readonly property int total: Math.max(1, Math.round((endAt - startAt) / 1000))
    readonly property real progress: total > 0 ? 1 - left / total : 0
    readonly property int workMin: Config.s.focusWork || 25
    readonly property int breakMin: Config.s.focusBreak || 5
    property bool dndBefore: false
    signal phaseChanged()                 // pour l'alerte à l'écran
    signal ended()                        // heure de fin atteinte

    // ── heure de fin ──
    property string until: ""             // "HH:MM" ou "" (pas d'heure de fin)
    property real untilAt: 0              // instant de fin (ms) ; une heure déjà passée = demain
    // temps restant jusqu'à l'heure de fin (secondes), mis à jour chaque seconde
    property int untilLeft: 0
    function setUntil(h, m) {
        h = ((h % 24) + 24) % 24; m = ((m % 60) + 60) % 60;
        until = (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
        var d = new Date(), t = new Date(d.getFullYear(), d.getMonth(), d.getDate(), h, m, 0);
        if (t.getTime() <= Date.now()) t.setDate(t.getDate() + 1);
        untilAt = t.getTime();
        untilLeft = Math.max(0, Math.round((untilAt - Date.now()) / 1000));
        tick();
    }
    // recalcule tout de suite le temps restant (sans attendre la seconde suivante)
    function tick() { if (active) left = Math.max(0, Math.round((endAt - Date.now()) / 1000)); }
    // décale l'heure de fin de « min » minutes (arrondi au quart d'heure) ; sans heure : maintenant + 1 h
    function shiftUntil(min) {
        var d;
        if (!until) { d = new Date(Date.now() + 3600000); d.setMinutes(Math.ceil(d.getMinutes() / 15) * 15, 0, 0); }
        else { var p = until.split(":"); d = new Date(); d.setHours(parseInt(p[0]), parseInt(p[1]) + min, 0, 0); }
        setUntil(d.getHours(), d.getMinutes());
    }
    function clearUntil() { until = ""; untilAt = 0; untilLeft = 0; tick(); }
    function fmtLong(s) {
        var h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60);
        if (m === 60) { h++; m = 0; }
        return h > 0 ? h + " h " + (m < 10 ? "0" : "") + m : m + " min";
    }

    function fmt(s) {
        s = Math.max(0, s);
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), r = s % 60;
        return (h > 0 ? h + ":" + (m < 10 ? "0" : "") : "") + m + ":" + (r < 10 ? "0" : "") + r;   // 1:34:57 ou 24:57
    }
    // ── résumé de séance : temps de travail réel, pauses, total de la semaine ──
    property int workDone: 0              // secondes travaillées pendant la séance en cours
    property int pauses: 0
    property int lastWork: 0              // résumé de la dernière séance terminée
    property int lastPauses: 0
    property bool lastByTime: false       // terminée par l'heure de fin (sinon arrêtée à la main)
    signal finished()                     // séance finie : l'alerte affiche le résumé
    function dayKey(d) { return d.getFullYear() + "-" + (d.getMonth() < 9 ? "0" : "") + (d.getMonth() + 1) + "-" + (d.getDate() < 10 ? "0" : "") + d.getDate(); }
    // temps de travail depuis lundi (journal par jour dans les réglages, on ne garde que 4 semaines)
    readonly property int weekSecs: {
        var log = Config.s.focusLog || {}, now = new Date(), mon = new Date(now.getFullYear(), now.getMonth(), now.getDate() - ((now.getDay() + 6) % 7));
        var s = 0;
        for (var k in log) { var p = k.split("-"); if (new Date(+p[0], +p[1] - 1, +p[2]) >= mon) s += log[k]; }
        return s;
    }
    function record(secs) {
        if (secs < 60) return;
        var log = Object.assign({}, Config.s.focusLog || {}), key = dayKey(new Date()), limit = new Date(Date.now() - 28 * 86400000);
        log[key] = (log[key] || 0) + secs;
        for (var k in log) { var p = k.split("-"); if (new Date(+p[0], +p[1] - 1, +p[2]) < limit) delete log[k]; }
        Config.set("focusLog", log);
    }
    // ajoute le temps de la phase de travail qui se termine
    function bank() { if (active && !pause && startAt > 0) workDone += Math.max(0, Math.round((Math.min(Date.now(), endAt) - startAt) / 1000)); }

    function begin(isPause) {
        bank();
        if (isPause) pauses++;
        pause = isPause;
        startAt = Date.now();
        phaseEnd = startAt + (isPause ? breakMin : workMin) * 60000;
        left = Math.max(0, Math.round((endAt - startAt) / 1000));
        // notifications masquées pendant le travail seulement
        Config.set("dnd", isPause ? dndBefore : true);
    }
    function start() {
        if (active) return;
        dndBefore = Config.s.dnd;
        rounds = 0; workDone = 0; pauses = 0; startAt = 0;
        active = true;
        begin(false);
        phaseChanged();
    }
    function stop(byTime) {
        if (!active) return;
        bank();
        lastWork = workDone; lastPauses = pauses; lastByTime = !!byTime;
        record(workDone);
        active = false; pause = false; left = 0;
        Config.set("dnd", dndBefore);
        finished();
    }
    function toggle() { if (active) stop(); else start(); }
    function skip() {
        if (!active) return;
        if (!pause) rounds++;
        begin(!pause);
        phaseChanged();
    }

    Timer {
        interval: 1000; repeat: true
        running: f.active
        onTriggered: {
            f.tick();
            if (f.until) {
                f.untilLeft = Math.max(0, Math.round((f.untilAt - Date.now()) / 1000));
                if (f.untilLeft <= 0) { f.stop(true); f.clearUntil(); f.ended(); return; }
            }
            if (f.left <= 0) f.skip();
        }
    }

    IpcHandler {
        target: "focus"
        function toggle(): void { f.toggle(); }
        function skip(): void { f.skip(); }
        function until(hhmm: string): void { if (!hhmm) f.clearUntil(); else { var p = hhmm.split(":"); f.setUntil(parseInt(p[0]), parseInt(p[1] || 0)); } }
    }
}
