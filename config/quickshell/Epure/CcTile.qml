// Tuile du centre de contrôle : icône ronde, titre, sous-titre ; pleine (accent) quand active.
//   chevron : petite flèche à droite qui ouvre le menu détaillé (Wi-Fi, Bluetooth).
import QtQuick

Rectangle {
    id: t
    property string title: ""
    property string sub: ""
    property string icon: ""
    property bool on: false
    property bool chevron: false
    property int index: 0
    signal clicked()
    signal more()
    width: 172; height: 60; radius: 16
    // texte sur une tuile active : blanc en mode jour, foncé en mode nuit (l'accent de nuit est clair)
    readonly property color onFg: Theme.dark ? "#141824" : "#ffffff"
    property bool kbd: false              // choisie au clavier : un cadre d'accent autour
    Rectangle {
        anchors.fill: parent; anchors.margins: -3; radius: parent.radius + 3
        color: "transparent"; border.width: 2; border.color: Theme.accent
        opacity: t.kbd ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
    }

    color: on ? Theme.accent : (ma.containsMouse ? Qt.darker(Theme.card, Theme.dark ? 0.85 : 1.03) : Theme.card)
    border.width: on ? 0 : 1
    border.color: Theme.line
    Behavior on color { ColorAnimation { duration: Theme.ms(220) } }
    scale: ma.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 2.6 } }

    // entrée en cascade (déclenchée par le panneau)
    property real k: 1
    opacity: k
    transform: Translate { y: (1 - t.k) * 10 }
    function enter() { k = 0; cascade.restart(); }
    SequentialAnimation {
        id: cascade
        PauseAnimation { duration: Theme.ms(60 + t.index * 35) }
        NumberAnimation { target: t; property: "k"; to: 1; duration: Theme.ms(360); easing.type: Easing.OutCubic }
    }

    Rectangle {
        id: dot
        x: 12; anchors.verticalCenter: parent.verticalCenter
        width: 34; height: 34; radius: 17
        color: t.on ? Qt.rgba(t.onFg.r, t.onFg.g, t.onFg.b, Theme.dark ? 0.12 : 0.22) : Theme.soft
        Behavior on color { ColorAnimation { duration: Theme.ms(220) } }
        Icon {
            id: ic
            anchors.centerIn: parent; size: 16; d: t.icon
            color: t.on ? t.onFg : Theme.accent
            Behavior on color { ColorAnimation { duration: Theme.ms(220) } }
        }
    }
    // l'icône rebondit quand l'état change
    onOnChanged: if (Theme.anim) pop.restart()
    SequentialAnimation {
        id: pop
        NumberAnimation { target: dot; property: "scale"; to: 0.78; duration: Theme.ms(90); easing.type: Easing.InQuad }
        NumberAnimation { target: dot; property: "scale"; to: 1; duration: Theme.ms(420); easing.type: Easing.OutBack; easing.overshoot: 3 }
    }

    Column {
        anchors.left: dot.right; anchors.leftMargin: 10
        anchors.right: parent.right; anchors.rightMargin: t.chevron ? 30 : 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Text {
            width: parent.width; elide: Text.ElideRight
            text: t.title
            color: t.on ? t.onFg : Theme.fg
            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold
            // un titre un peu long (« Concentration ») rétrécit légèrement au lieu d'être coupé
            fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
        }
        Text {
            id: subT
            visible: text !== ""
            width: parent.width; elide: Text.ElideRight
            text: t.sub
            color: t.on ? Qt.rgba(t.onFg.r, t.onFg.g, t.onFg.b, 0.72) : Theme.dim
            font.family: Theme.font; font.pixelSize: 11
            onTextChanged: if (Theme.anim) subIn.restart()
            NumberAnimation { id: subIn; target: subT; property: "opacity"; from: 0; to: 1; duration: Theme.ms(300) }
        }
    }

    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.clicked() }

    Rectangle {
        visible: t.chevron
        anchors.right: parent.right; anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        width: 24; height: 40; radius: 10
        color: chm.containsMouse ? (t.on ? Qt.rgba(1, 1, 1, 0.18) : Theme.hover) : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        Icon {
            anchors.centerIn: parent; size: 13
            color: t.on ? t.onFg : Theme.dim
            d: "M9 6l6 6-6 6"
            anchors.horizontalCenterOffset: chm.containsMouse ? 2 : 0
            Behavior on anchors.horizontalCenterOffset { NumberAnimation { duration: Theme.fast } }
        }
        MouseArea { id: chm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: t.more() }
    }
}
