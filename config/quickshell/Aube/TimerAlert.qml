// Fin du minuteur : une carte descend du haut de l'écran et reste jusqu'à ce qu'on réponde
//   (même en « Ne pas déranger »). Boutons : +1 min, relancer, OK.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: w
    property bool shown: false
    visible: shown || card.opacity > 0.01
    anchors.top: true
    margins.top: 8
    implicitWidth: 460
    implicitHeight: 110
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    mask: Region { item: card }
    WlrLayershell.namespace: "aube-timer-alert"
    WlrLayershell.layer: WlrLayer.Overlay

    Connections {
        target: Countdown
        function onRang() { w.shown = true; pop.restart(); }
        function onActiveChanged() { if (Countdown.active) w.shown = false; }
    }
    // sans réponse, elle s'efface après 3 minutes
    Timer { running: w.shown; interval: 180000; onTriggered: w.shown = false }

    Rectangle {
        id: card
        x: 10; width: 440; height: 76
        radius: 18
        color: Theme.win
        border.width: 1; border.color: Theme.line
        opacity: w.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: w.shown ? Theme.ms(160) : Theme.ms(300) } }
        transform: Translate { id: tr; y: 0 }
        ParallelAnimation {
            id: pop
            NumberAnimation { target: tr; property: "y"; from: -30; to: 0; duration: Theme.ms(520); easing.type: Easing.OutBack; easing.overshoot: 1.3 }
            NumberAnimation { target: card; property: "scale"; from: 0.9; to: 1; duration: Theme.ms(520); easing.type: Easing.OutBack }
        }

        Rectangle {
            id: dot
            x: 16; anchors.verticalCenter: parent.verticalCenter
            width: 44; height: 44; radius: 22
            color: Theme.warn
            Icon { anchors.centerIn: parent; size: 20; color: "#ffffff"
                d: "M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM12 9v4l2 2M5 3L2 6M22 6l-3-3" }
            // onde qui revient tant que la carte est là
            Rectangle {
                anchors.centerIn: parent; width: parent.width; height: width; radius: width / 2
                color: "transparent"; border.width: 2; border.color: dot.color
                opacity: 0
                SequentialAnimation on opacity { running: w.shown && Theme.anim; loops: Animation.Infinite
                    NumberAnimation { from: 0.7; to: 0; duration: 1100 } PauseAnimation { duration: 600 } }
                SequentialAnimation on scale { running: w.shown && Theme.anim; loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 1.8; duration: 1100; easing.type: Easing.OutCubic } PauseAnimation { duration: 600 } }
            }
        }
        Column {
            x: 74; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { text: Tr.s("Temps écoulé"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
            Text { text: Tr.s("Minuteur de ") + Countdown.label(Countdown.lastTotal); color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            SButton { text: "+1 min"; onClicked: Countdown.start(60) }
            SButton { text: Tr.s("Relancer"); onClicked: Countdown.start(Countdown.lastTotal) }
            SButton { primary: true; text: "OK"; onClicked: w.shown = false }
        }
    }
}
