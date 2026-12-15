// Carte de réglages : un titre de groupe facultatif, puis des lignes séparées par un filet.
import QtQuick

Column {
    id: c
    property string title: ""
    property string note: ""
    default property alias rows: box.data
    property Item hot: null        // ligne survolée (posée par SRow)
    property Item lastHot: null
    onHotChanged: if (hot) lastHot = hot
    width: parent ? parent.width : 600
    spacing: 8

    // apparition en cascade quand la page s'ouvre
    opacity: 0
    transform: Translate { id: tr; y: 14 }
    Component.onCompleted: show.start()
    SequentialAnimation {
        id: show
        PauseAnimation { duration: Theme.ms(40 + Math.max(0, c.Positioner.index) * 55) }
        ParallelAnimation {
            NumberAnimation { target: c; property: "opacity"; to: 1; duration: Theme.ms(260); easing.type: Easing.OutCubic }
            NumberAnimation { target: tr; property: "y"; to: 0; duration: Theme.ms(380); easing.type: Easing.OutCubic }
        }
    }

    // trouvée par la recherche des Réglages : le titre de la carte passe en accent un instant
    property bool flashing: false
    Timer { id: unflash; interval: 1400; onTriggered: c.flashing = false }
    Connections { target: Ui; function onFlashSeqChanged() { if (c.title !== "" && Ui.flash === c.title) { Ui.scrollTo(c); c.flashing = true; unflash.restart(); } } }
    Text {
        visible: c.title !== ""
        leftPadding: 4
        text: c.title.toUpperCase()
        color: c.flashing ? Theme.accent : Theme.dim
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        font.family: Theme.font; font.pixelSize: 11; font.weight: Font.DemiBold
        font.letterSpacing: 0.8
    }
    Rectangle {
        width: c.width
        height: box.implicitHeight
        radius: 12
        color: Theme.card
        border.width: 1
        border.color: Theme.line
        clip: true
        Rectangle {
            id: glide
            width: parent.width
            y: c.hot ? c.hot.y : (c.lastHot ? c.lastHot.y : 0)
            height: c.hot ? c.hot.height : (c.lastHot ? c.lastHot.height : 0)
            color: Theme.hover
            opacity: c.hot ? 1 : 0
            Behavior on y { SpringAnimation { spring: Theme.springK * 1.4; damping: 0.38; epsilon: 0.2 } }
            Behavior on height { SpringAnimation { spring: Theme.springK * 1.4; damping: 0.38; epsilon: 0.2 } }
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
        Column { id: box; width: parent.width }
    }
    Text {
        visible: c.note !== ""
        width: c.width
        leftPadding: 4
        wrapMode: Text.WordWrap
        text: c.note
        color: Theme.dim
        font.family: Theme.font; font.pixelSize: 11
    }
}
