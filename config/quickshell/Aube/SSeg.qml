// Sélecteur segmenté : options = [{ label, value }], current = valeur choisie.
import QtQuick

Rectangle {
    id: seg
    property var options: []
    property var current
    signal picked(var v)
    readonly property int idx: { for (var i = 0; i < options.length; i++) if (options[i].value === current) return i; return -1; }
    property int itemWidth: 76
    width: options.length * itemWidth + 6; height: 30; radius: 9
    color: Theme.dark ? "#10131d" : "#ecebe7"

    Rectangle {
        visible: seg.idx >= 0
        x: 3 + seg.idx * seg.itemWidth; y: 3
        width: seg.itemWidth; height: parent.height - 6; radius: 7
        color: Theme.dark ? "#2a3044" : "#ffffff"
        border.width: Theme.dark ? 0 : 1
        border.color: "#e0ddd6"
        Behavior on x { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutCubic } }
    }
    Row {
        x: 3; y: 3
        Repeater {
            model: seg.options
            Item {
                required property var modelData
                required property int index
                width: seg.itemWidth; height: seg.height - 6
                Text {
                    anchors.centerIn: parent
                    text: parent.modelData.label
                    color: parent.index === seg.idx ? Theme.fg : Theme.dim
                    font.family: Theme.font; font.pixelSize: 12
                    font.weight: parent.index === seg.idx ? Font.DemiBold : Font.Medium
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: seg.picked(parent.modelData.value) }
            }
        }
    }
}
