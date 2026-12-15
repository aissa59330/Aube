// Mini-lecteur : pochette, titre, artiste, progression (cliquable) et commandes.
import QtQuick

Rectangle {
    id: mc
    width: 340; height: 132
    radius: 14
    color: Theme.card
    border.width: 1; border.color: Theme.line
    clip: true

    // fond : la pochette floutée, très discrète
    RoundImg {
        anchors.fill: parent
        radius: mc.radius
        source: Player.art
        thumb: 120
        blur: 1
        bright: Theme.dark ? -0.35 : 0.25
        opacity: Player.art ? (Theme.dark ? 0.55 : 0.35) : 0
        Behavior on opacity { NumberAnimation { duration: Theme.slow } }
    }

    // pochette : se gonfle quand la musique joue, se tasse en pause
    Item {
        id: cover
        x: 14; y: 14; width: 72; height: 72
        scale: Player.playing ? 1 : 0.9
        Behavior on scale { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 1.8 } }
        Rectangle { anchors.fill: parent; radius: 12; color: Theme.soft
            Icon { anchors.centerIn: parent; size: 26; color: Theme.accent; d: "M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM21 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z" } }
        RoundImg { id: art; anchors.fill: parent; radius: 12; source: Player.art; thumb: 160 }
    }

    Column {
        anchors.left: cover.right; anchors.leftMargin: 14
        anchors.right: parent.right; anchors.rightMargin: 14
        y: 18
        spacing: 2
        Text {
            id: ttl
            width: parent.width; elide: Text.ElideRight
            text: Player.title || Tr.s("Rien en lecture")
            color: Theme.fg
            font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold
            // nouveau morceau : le titre glisse
            onTextChanged: if (Theme.anim) swap.restart()
            ParallelAnimation {
                id: swap
                NumberAnimation { target: ttl; property: "opacity"; from: 0; to: 1; duration: Theme.ms(260) }
                NumberAnimation { target: ttl; property: "x"; from: 14; to: 0; duration: Theme.ms(420); easing.type: Easing.OutCubic }
            }
        }
        Text {
            width: parent.width; elide: Text.ElideRight
            text: Player.artist
            color: Theme.dim
            font.family: Theme.font; font.pixelSize: 12
        }
        Item { width: 1; height: 10 }
        // commandes
        Row {
            spacing: 6
            Repeater {
                model: [
                    { d: "M19 20L9 12l10-8zM5 19V5", act: 0, big: false },
                    { d: "", act: 1, big: true },
                    { d: "M5 4l10 8-10 8zM19 5v14", act: 2, big: false }
                ]
                Rectangle {
                    required property var modelData
                    width: modelData.big ? 36 : 30; height: width; radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: modelData.big ? Theme.accent : (cm.containsMouse ? Theme.hover : "transparent")
                    scale: cm.pressed ? 0.86 : (cm.containsMouse ? 1.08 : 1)
                    Behavior on scale { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Icon {
                        anchors.centerIn: parent
                        size: parent.modelData.big ? 16 : 15
                        filled: true
                        color: parent.modelData.big ? "#ffffff" : Theme.fg
                        d: parent.modelData.act !== 1 ? parent.modelData.d
                           : (Player.playing ? "M7 5h3.5v14H7zM13.5 5H17v14h-3.5z" : "M8 5l11 7-11 7z")
                    }
                    MouseArea {
                        id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: parent.modelData.act === 0 ? Player.prev() : parent.modelData.act === 1 ? Player.toggle() : Player.next()
                    }
                }
            }
        }
    }

    // progression
    Item {
        x: 14; width: parent.width - 28; height: 22
        anchors.bottom: parent.bottom; anchors.bottomMargin: 6
        visible: Player.length > 0
        Text { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: Player.fmt(Player.position)
            color: Theme.dim; font.family: Theme.font; font.pixelSize: 11; font.features: { "tnum": 1 } }
        Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: Player.fmt(Player.length)
            color: Theme.dim; font.family: Theme.font; font.pixelSize: 11; font.features: { "tnum": 1 } }
        Rectangle {
            id: track
            x: 40; width: parent.width - 80; height: pm.containsMouse ? 6 : 4; radius: 3
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
            Behavior on height { NumberAnimation { duration: Theme.fast } }
            Rectangle {
                height: parent.height; radius: 3; color: Theme.accent
                property real f: Player.length > 0 ? Math.min(1, Player.position / Player.length) : 0
                width: parent.width * f
                Behavior on width { NumberAnimation { duration: 1000; easing.type: Easing.Linear } }
            }
            MouseArea { id: pm; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: m => Player.seek(Math.max(0, Math.min(1, (m.x - 6) / track.width))) }
        }
    }
}
