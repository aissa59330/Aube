// Interrupteur on/off.
import QtQuick

Rectangle {
    id: sw
    property bool on: false
    signal toggled()
    width: 34; height: 20; radius: 10
    color: on ? Theme.accent : (Theme.dark ? "#2c3247" : "#d9dbe2")
    Behavior on color { ColorAnimation { duration: Theme.ms(180) } }
    Rectangle {
        width: ma.pressed ? 20 : 16; height: 16; radius: 8
        Behavior on width { NumberAnimation { duration: Theme.ms(150) } }
        y: 2; x: sw.on ? sw.width - width - 2 : 2
        color: "#ffffff"
        Behavior on x { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 1.6 } }
    }
    MouseArea { id: ma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sw.toggled() }
}
