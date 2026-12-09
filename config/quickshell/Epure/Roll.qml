// Texte dont chaque caractère défile vers le haut quand il change (horloge façon compteur).
import QtQuick

Row {
    id: roll
    property string text: ""
    property color color: Theme.barFg
    property string family: Theme.font
    property int pixelSize: 12
    property int weight: Font.Bold

    Repeater {
        model: roll.text.length
        Item {
            id: cell
            required property int index
            readonly property string ch: roll.text.charAt(index)
            property string shown: ch
            width: now.implicitWidth; height: now.implicitHeight
            clip: true
            onChChanged: { before.text = shown; shown = ch; if (Theme.anim) flip.restart(); }
            Text { id: before; y: -cell.height; color: roll.color; font.family: roll.family; font.pixelSize: roll.pixelSize
                font.weight: roll.weight; font.features: { "tnum": 1 } }
            Text { id: now; text: cell.shown; color: roll.color; font.family: roll.family; font.pixelSize: roll.pixelSize
                font.weight: roll.weight; font.features: { "tnum": 1 } }
            ParallelAnimation {
                id: flip
                NumberAnimation { target: before; property: "y"; from: 0; to: -cell.height; duration: Theme.ms(420); easing.type: Easing.InOutCubic }
                NumberAnimation { target: before; property: "opacity"; from: 1; to: 0; duration: Theme.ms(380) }
                NumberAnimation { target: now; property: "y"; from: cell.height; to: 0; duration: Theme.ms(520); easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                NumberAnimation { target: now; property: "opacity"; from: 0; to: 1; duration: Theme.ms(300) }
            }
        }
    }
}
