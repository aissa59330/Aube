// Icône cliquable de la barre : pastille au survol, petit rebond au clic, pastille pleine quand son menu est ouvert.
import QtQuick

Item {
    id: b
    property string d: ""
    property color color: Theme.barFg
    property bool filled: false
    property real size: 14
    property bool active: false
    property bool wheelable: false
    signal clicked()
    signal wheel(var w)
    width: size; height: size
    // l'icône change (volume, wifi…) : petit rebond de transformation
    onDChanged: if (Theme.anim) morph.restart()
    SequentialAnimation {
        id: morph
        NumberAnimation { target: ic; property: "opacity"; to: 0.2; duration: Theme.ms(90) }
        ParallelAnimation {
            NumberAnimation { target: ic; property: "opacity"; to: 1; duration: Theme.ms(200) }
            NumberAnimation { target: ic; property: "rotation"; from: -14; to: 0; duration: Theme.ms(420); easing.type: Easing.OutBack; easing.overshoot: 3 }
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: b.size + 14; height: b.size + 10; radius: height / 2
        color: b.active ? Theme.accent : Theme.barFg
        opacity: b.active ? 0.18 : (ma.containsMouse ? 0.09 : 0)
        scale: b.active || ma.containsMouse ? 1 : 0.7
        Behavior on opacity { NumberAnimation { duration: Theme.ms(160) } }
        Behavior on scale { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutCubic } }
    }
    Icon {
        id: ic
        anchors.centerIn: parent
        size: b.size; d: b.d; filled: b.filled
        color: b.active ? Theme.accent : b.color
        scale: ma.pressed ? 0.8 : (ma.containsMouse ? 1.12 : 1)
        Behavior on scale { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 2.2 } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent; anchors.margins: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // mémorise d'où part le clic : les menus sortent de l'icône
        onClicked: { Ui.originX = b.mapToItem(null, b.width / 2, 0).x + (Config.s.barStyle === "pleine" ? 0 : 14); b.clicked(); }
        onWheel: w => { if (b.wheelable) b.wheel(w); else w.accepted = false; }
    }
}
