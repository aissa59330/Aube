// Curseur horizontal : value entre from et to, arrondi à step. Émet moved(v) pendant le glisser.
import QtQuick

Item {
    id: sl
    property real from: 0
    property real to: 100
    property real step: 1
    property real value: 0
    property string suffix: ""
    property int decimals: 0
    property bool showValue: true
    signal moved(real v)
    width: 220; height: 24

    property bool muted: false            // ex. son coupé : le remplissage reste visible, mais en gris
    // une valeur pas encore prête (NaN) bloquait l'animation pour toujours : on la ramène à 0
    readonly property real frac: { var f = (value - from) / (to - from); return isFinite(f) ? Math.max(0, Math.min(1, f)) : 0; }
    property real shown: frac
    onShownChanged: if (!isFinite(shown)) shown = frac
    Behavior on shown { SpringAnimation { spring: Theme.springK * 1.6; damping: 0.34; epsilon: 0.002 } }
    readonly property real tw: width - (showValue ? 48 : 0)

    function pick(px) {
        var f = Math.max(0, Math.min(1, (px - 8) / (tw - 16)));
        var v = from + Math.round(f * (to - from) / step) * step;
        v = Math.max(from, Math.min(to, v));
        if (Math.abs(v - value) > 1e-9) moved(Number(v.toFixed(4)));
    }

    Rectangle {
        id: track
        width: sl.tw; height: 4; radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.dark ? "#2c3247" : "#e3e1dc"
        Rectangle {
            width: 8 + (track.width - 16) * sl.shown; height: parent.height; radius: 2
            color: sl.muted ? Theme.dim : Theme.accent
            opacity: sl.muted ? 0.55 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
        Rectangle {
            id: knob
            width: ma.pressed ? 18 : 16; height: width; radius: width / 2
            x: (track.width - 16) * sl.shown - (width - 16) / 2
            anchors.verticalCenter: parent.verticalCenter
            color: "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "transparent" : "#d4d2cc"
            Behavior on width { NumberAnimation { duration: Theme.ms(120) } }
            Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: Theme.accent; opacity: ma.pressed || ma.containsMouse ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.ms(120) } } }
        }
        MouseArea {
            id: ma
            anchors.fill: parent; anchors.margins: -10
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            onPressed: m => sl.pick(m.x - 10)
            onPositionChanged: m => { if (pressed) sl.pick(m.x - 10); }
            onWheel: w => { var v = sl.value + (w.angleDelta.y > 0 ? sl.step : -sl.step);
                            v = Math.max(sl.from, Math.min(sl.to, v)); if (v !== sl.value) sl.moved(Number(v.toFixed(4))); }
        }
    }
    Roll {
        visible: sl.showValue
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: sl.value.toFixed(sl.decimals) + sl.suffix
        color: Theme.dim
        family: Theme.font; pixelSize: 12; weight: Font.Medium
    }
}
