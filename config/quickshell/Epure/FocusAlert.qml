// Alerte du mode concentration : au passage travail → pause (et inverse), une carte descend du haut de l'écran.
//   Elle s'affiche même en « Ne pas déranger » et disparaît seule (clic = fermer).
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: w
    property bool shown: false
    property bool done: false              // séance terminée (heure de fin atteinte)
    visible: shown || card.opacity > 0.01
    anchors.top: true
    margins.top: 8
    implicitWidth: 380
    implicitHeight: 110
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    mask: Region { item: card }
    WlrLayershell.namespace: "epure-focus"
    WlrLayershell.layer: WlrLayer.Overlay

    Connections {
        target: Focus
        function onPhaseChanged() { w.done = false; w.shown = true; hide.restart(); pop.restart(); }
        function onEnded() { w.done = true; w.shown = true; hide.restart(); pop.restart(); }
        function onActiveChanged() { if (!Focus.active && !w.done) w.shown = false; }
    }
    Timer { id: hide; interval: 6000; onTriggered: w.shown = false }

    Rectangle {
        id: card
        x: 10; width: 360; height: 76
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
            color: w.done || Focus.pause ? Theme.ok : Theme.accent
            Icon { anchors.centerIn: parent; size: 20; color: "#ffffff"
                d: w.done ? "M5 12l5 5L20 7" : Focus.pause ? "M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4zM6 2v3M10 2v3M14 2v3"
                               : "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 18a6 6 0 1 0 0-12 6 6 0 0 0 0 12zM12 14a2 2 0 1 0 0-4 2 2 0 0 0 0 4z" }
            // petite onde qui s'élargit à l'arrivée
            Rectangle {
                anchors.centerIn: parent; width: parent.width; height: width; radius: width / 2
                color: "transparent"; border.width: 2; border.color: dot.color
                opacity: 0
                SequentialAnimation on opacity { running: w.shown && Theme.anim; loops: 2
                    NumberAnimation { from: 0.7; to: 0; duration: 900 } }
                SequentialAnimation on scale { running: w.shown && Theme.anim; loops: 2
                    NumberAnimation { from: 1; to: 1.8; duration: 900; easing.type: Easing.OutCubic } }
            }
        }
        Column {
            x: 74; width: parent.width - 90
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { text: w.done ? "Séance terminée, bravo !" : Focus.pause ? "C'est l'heure de la pause" : (Focus.rounds === 0 ? "Concentration lancée" : "On s'y remet")
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
            Text { width: parent.width; elide: Text.ElideRight
                text: w.done ? "Heure de fin atteinte · notifications réactivées"
                    : Focus.pause ? Focus.breakMin + " min pour souffler · notifications réactivées"
                    : Focus.until ? "Jusqu'à " + Focus.until + " · notifications masquées"
                    : Focus.workMin + " min de travail · notifications masquées"
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        }
        MouseArea { anchors.fill: parent; onClicked: w.shown = false }
    }
}
