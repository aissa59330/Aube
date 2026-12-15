// Ligne de réglage : titre + sous-titre à gauche, contrôle à droite (enfants).
import QtQuick

Item {
    id: r
    property string title: ""
    property string sub: ""
    property string icon: ""
    property color iconColor: Theme.accent
    property bool clickable: false
    default property alias content: slot.data
    signal clicked()
    width: parent ? parent.width : 600
    height: Math.max(sub ? 58 : 48, slot.childrenRect.height + 20)

    readonly property Item card: parent && parent.parent && parent.parent.parent && parent.parent.parent.hot !== undefined ? parent.parent.parent : null
    Rectangle { anchors.fill: parent; color: Theme.hover; visible: r.clickable && ma.containsMouse && !r.card }
    Rectangle {
        visible: r.Positioner.index > 0
        x: 16; width: parent.width - 32; height: 1
        color: Theme.line
    }
    MouseArea { id: ma; anchors.fill: parent; enabled: r.clickable; hoverEnabled: true
        cursorShape: Qt.PointingHandCursor; onClicked: { press.restart(); r.clicked(); }
        onContainsMouseChanged: if (r.card) { if (containsMouse) r.card.hot = r; else if (r.card.hot === r) r.card.hot = null; } }
    // trouvée par la recherche des Réglages : la ligne clignote deux fois en couleur d'accent
    Rectangle { id: flashBg; anchors.fill: parent; color: Theme.soft; opacity: 0 }
    SequentialAnimation {
        id: blink
        loops: 2
        NumberAnimation { target: flashBg; property: "opacity"; to: 1; duration: Theme.ms(260) }
        NumberAnimation { target: flashBg; property: "opacity"; to: 0; duration: Theme.ms(420) }
    }
    Connections { target: Ui; function onFlashSeqChanged() { if (Ui.flash === r.title) { Ui.scrollTo(r); blink.restart(); } } }
    // retour visuel au clic : le contenu s'enfonce légèrement
    SequentialAnimation {
        id: press
        NumberAnimation { target: r; property: "scale"; to: 0.985; duration: Theme.ms(70) }
        NumberAnimation { target: r; property: "scale"; to: 1; duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 3 }
    }

    Rectangle {
        id: ib
        visible: r.icon !== ""
        x: 16; width: 28; height: 28; radius: 8
        anchors.verticalCenter: parent.verticalCenter
        color: Qt.rgba(r.iconColor.r, r.iconColor.g, r.iconColor.b, Theme.dark ? 0.18 : 0.12)
        Icon { anchors.centerIn: parent; size: 15; color: r.iconColor; d: r.icon }
    }
    Column {
        anchors.left: ib.visible ? ib.right : parent.left
        anchors.leftMargin: ib.visible ? 12 : 16
        anchors.right: slot.left
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        Text {
            width: parent.width
            text: r.title
            color: Theme.fg
            elide: Text.ElideRight
            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Medium
        }
        Text {
            visible: r.sub !== ""
            width: parent.width
            text: r.sub
            color: Theme.dim
            elide: Text.ElideRight
            font.family: Theme.font; font.pixelSize: 12
        }
    }
    Item {
        id: slot
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
}
