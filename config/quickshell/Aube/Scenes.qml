pragma Singleton
// Scènes : un clic règle plusieurs choses d'un coup, un second clic remet tout comme avant.
//   Cours : ne pas déranger, profil équilibré, concentration lancée.
//   Jeu   : performance, ne pas déranger, lumière nuit coupée.
//   Soir  : lumière nuit, thème nuit, son à 30 %.
//   qs -c Aube ipc call scenes toggle cours | jeu | soir
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: sc
    readonly property var list: [
        { id: "cours", name: Tr.s("Cours"), sub: Tr.s("Concentration, silence"),
          icon: "M2 7l10-4 10 4-10 4zM6 9v5c0 1.7 2.7 3 6 3s6-1.3 6-3V9M22 7v6" },
        { id: "jeu", name: Tr.s("Jeu"), sub: Tr.s("Performance, silence"),
          icon: "M6 11h4M8 9v4M15 12h.01M18 10h.01M17.3 5H6.7a4 4 0 0 0-4 3.6L2 15a3 3 0 0 0 5.4 1.8L9 15h6l1.6 1.8A3 3 0 0 0 22 15l-.7-6.4a4 4 0 0 0-4-3.6z" },
        { id: "soir", name: Tr.s("Soir"), sub: Tr.s("Lumière nuit, son 30 %"),
          icon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z" }
    ]
    property string active: ""            // scène en cours ("" = aucune)
    property var saved: null              // l'état d'avant, pour pouvoir tout remettre
    property bool focusByScene: false
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [sc.sink] }

    function toggle(id) {
        if (active === id) { restore(); return; }
        if (active !== "") restore();
        // on retient l'état actuel (le profil d'énergie est lu par profGet, juste avant d'appliquer)
        saved = { dnd: Config.s.dnd, nightLight: Config.s.nightLight, themeMode: Config.s.themeMode,
                  volume: sink && sink.audio ? sink.audio.volume : -1, profile: "", until: Focus.until };
        pending = id;
        profGet.running = true;
    }
    property string pending: ""
    Process {
        id: profGet
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector { onStreamFinished: { if (sc.saved) sc.saved.profile = text.trim(); sc.apply(sc.pending); } }
    }
    function profile(p) { Quickshell.execDetached(["powerprofilesctl", "set", p]); }

    function apply(id) {
        active = id;
        focusByScene = false;
        if (id === "cours") {
            Config.set("dnd", true);
            profile("balanced");
            if (!Focus.active) {
                // pendant un cours : la concentration s'arrête à la fin du cours (sinon 60 min qui débordent)
                var c = Schedule.current;
                if (c) { var e = new Date(c.end); Focus.setUntil(e.getHours(), e.getMinutes()); }
                Focus.start(); focusByScene = true;
            }
        } else if (id === "jeu") {
            profile("performance");
            Config.set("dnd", true);
            Config.set("nightLight", false);
        } else if (id === "soir") {
            Config.set("nightLight", true);
            Config.set("themeMode", "nuit");
            if (sink && sink.audio) sink.audio.volume = 0.3;
        }
    }
    function restore() {
        var s = saved, id = active;
        active = ""; saved = null;
        if (!s) return;
        if (id === "cours" && focusByScene) { if (Focus.active) Focus.stop(); if (s.until !== undefined && Focus.until !== s.until) { if (s.until) { var p = s.until.split(":"); Focus.setUntil(+p[0], +p[1]); } else Focus.clearUntil(); } }
        focusByScene = false;
        // Focus.stop() remet déjà « ne pas déranger » comme avant la séance ; on repose quand même l'état gardé
        Config.set("dnd", s.dnd);
        if (Config.s.nightLight !== s.nightLight) Config.set("nightLight", s.nightLight);
        if (Config.s.themeMode !== s.themeMode) Config.set("themeMode", s.themeMode);
        if (s.volume >= 0 && sink && sink.audio && id === "soir") sink.audio.volume = s.volume;
        if (s.profile) profile(s.profile);
    }

    // fin du cours (heure de fin de la concentration atteinte) : la scène Cours se retire d'elle-même
    Connections {
        target: Focus
        function onEnded() { if (sc.active === "cours" && sc.focusByScene) { sc.focusByScene = false; sc.restore(); } }
    }

    IpcHandler {
        target: "scenes"
        function toggle(id: string): void { sc.toggle(id); }
        function current(): string { return sc.active || "(aucune)"; }
    }
}
