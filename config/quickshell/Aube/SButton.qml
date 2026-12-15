// Bouton : style "plein" (accent) ou discret ; danger pour les actions risquées.
import QtQuick

Rectangle {
    id: b
    property string text: ""
    property string icon: ""
    property bool primary: false
    property bool danger: false
    signal clicked()
    width: row.implicitWidth + 24; height: 30; radius: 8
    readonly property color tone: danger ? Theme.red : Theme.accent
    color: primary ? (ma.containsMouse ? Qt.darker(tone, 1.08) : tone)
                   : (ma.containsMouse ? Qt.rgba(tone.r, tone.g, tone.b, 0.14) : (Theme.dark ? "#232939" : "#f1efeb"))
    Behavior on color { ColorAnimation { duration: Theme.ms(120) } }
    scale: ma.pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: Theme.ms(90) } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon { visible: b.icon !== ""; anchors.verticalCenter: parent.verticalCenter; size: 13; d: b.icon
            color: b.primary ? "#ffffff" : (b.danger ? Theme.red : Theme.fg) }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: b.text
            color: b.primary ? "#ffffff" : (b.danger ? Theme.red : Theme.fg)
            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
        }
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
