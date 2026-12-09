pragma Singleton
// Lecteur multimédia courant (MPRIS : Spotify, Firefox, mpv…).
// Choisit celui qui joue ; sinon le dernier qui a joué ; sinon le premier.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: p
    // playerctld n'est qu'un relais : on l'ignore pour ne garder que les vrais lecteurs
    readonly property var all: Mpris.players.values.filter(function (x) { return (x.dbusName || "").indexOf("playerctld") < 0; })
    property var last: null
    readonly property var cur: {
        var v = all;
        for (var i = 0; i < v.length; i++) if (v[i].isPlaying) return v[i];
        if (last && v.indexOf(last) >= 0) return last;
        return v.length > 0 ? v[0] : null;
    }
    onCurChanged: if (cur && cur.isPlaying) last = cur

    readonly property bool has: cur !== null && (cur.trackTitle || "") !== ""
    readonly property bool playing: cur ? cur.isPlaying : false
    readonly property string title: cur ? (cur.trackTitle || "") : ""
    readonly property string artist: cur ? (cur.trackArtist || cur.identity || "") : ""
    readonly property string art: cur ? (cur.trackArtUrl || "") : ""
    readonly property real length: cur && cur.lengthSupported ? cur.length : 0
    property real position: 0

    function toggle() { if (cur && cur.canTogglePlaying) cur.togglePlaying(); }
    function next() { if (cur && cur.canGoNext) cur.next(); }
    function prev() { if (cur && cur.canGoPrevious) cur.previous(); }
    function seek(frac) { if (cur && cur.canSeek && length > 0) { cur.position = frac * length; position = cur.position; } }
    function fmt(s) {
        s = Math.max(0, Math.floor(s));
        var m = Math.floor(s / 60), r = s % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    // la position MPRIS n'est pas poussée en continu : on la relit
    Timer {
        interval: 1000; repeat: true; triggeredOnStart: true
        running: p.cur !== null && (p.playing || Ui.popup === "media" || Ui.popup === "cc")
        onTriggered: { if (p.cur) { p.cur.positionChanged(); p.position = p.cur.positionSupported ? p.cur.position : 0; } }
    }
    Connections { target: p.cur; ignoreUnknownSignals: true; function onTrackTitleChanged() { p.position = 0; } }
}
