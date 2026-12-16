// Retour visuel des captures d'écran : un éclair blanc, puis une vignette qui glisse en bas à droite.
//   qs -c Aube ipc call shot taken <chemin>
//   clic = ouvrir l'image, clic droit = fermer, glisser vers la droite = fermer.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root
    property string path: ""
    property bool shown: false

    IpcHandler {
        target: "shot"
        function taken(p: string): void {
            root.path = "";
            root.path = p;
            flash.restart();
            root.shown = true;
            card.dx = 0;
            life.restart();
        }
    }

    Process { id: opener }

    // ── éclair ──
    PanelWindow {
        visible: flashA.opacity > 0.001
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "aube-flash"
        WlrLayershell.layer: WlrLayer.Overlay
        Rectangle { id: flashA; anchors.fill: parent; color: "white"; opacity: 0 }
        SequentialAnimation {
            id: flash
            NumberAnimation { target: flashA; property: "opacity"; to: 0.55; duration: Theme.anim ? 70 : 0; easing.type: Easing.OutQuad }
            NumberAnimation { target: flashA; property: "opacity"; to: 0; duration: Theme.ms(420); easing.type: Easing.OutCubic }
        }
    }

    // ── vignette ──
    PanelWindow {
        id: mapWin
        // la fenêtre reste affichée jusqu'à la fin de l'animation de sortie. Avant : « visible: … || anim.running »
        // la cachait une image (l'animation ne tournait pas encore) puis la remontrait : clignotement
        readonly property bool wantShown: root.shown
        property bool stayMapped: false
        onWantShownChanged: if (wantShown) stayMapped = true; else unmapLater.restart()
        visible: wantShown || stayMapped
        Timer { id: unmapLater; interval: 40; onTriggered: if (!mapWin.wantShown && !out.running) mapWin.stayMapped = false }
        Connections { target: out; function onRunningChanged() { if (!out.running && !mapWin.wantShown) mapWin.stayMapped = false; } }
        anchors { bottom: true; right: true }
        margins { bottom: 18; right: 18 }
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 300
        implicitHeight: 210
        color: "transparent"
        WlrLayershell.namespace: "aube-shot"
        WlrLayershell.layer: WlrLayer.Overlay

        Timer { id: life; interval: 4500; onTriggered: if (!hover.containsMouse) root.shown = false; else restart() }

        Rectangle {
            id: card
            property real dx: 0
            width: 260; height: 180
            x: 20 + dx; y: 10
            radius: 16
            color: Theme.win
            border.width: 1
            border.color: hover.containsMouse ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55) : Theme.line
            Behavior on border.color { ColorAnimation { duration: Theme.fast } }
            Behavior on dx { enabled: !drag.active; SpringAnimation { spring: Theme.springK * 1.2; damping: Theme.springSoft; epsilon: 0.5 } }
            transformOrigin: Item.BottomRight
            opacity: 0

            states: State {
                name: "on"; when: root.shown
                PropertyChanges { card.opacity: 1; card.scale: 1; card.y: 10 }
            }
            transitions: [
                Transition {
                    to: "on"
                    SequentialAnimation {
                        PropertyAction { target: card; property: "y"; value: 70 }
                        PropertyAction { target: card; property: "scale"; value: 0.7 }
                        PauseAnimation { duration: Theme.ms(140) }
                        ParallelAnimation {
                            NumberAnimation { target: card; property: "opacity"; to: 1; duration: Theme.ms(200) }
                            NumberAnimation { target: card; property: "y"; to: 10; duration: Theme.ms(520); easing.type: Easing.OutBack; easing.overshoot: 1.3 }
                            NumberAnimation { target: card; property: "scale"; to: 1; duration: Theme.ms(520); easing.type: Easing.OutBack }
                        }
                    }
                },
                Transition {
                    from: "on"
                    ParallelAnimation {
                        id: out
                        NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(260) }
                        NumberAnimation { target: card; property: "dx"; to: card.dx + 120; duration: Theme.ms(300); easing.type: Easing.InCubic }
                    }
                }
            ]

            RoundImg {
                id: thumb
                x: 8; y: 8
                width: parent.width - 16; height: parent.height - 46
                radius: 10
                thumb: 520
                source: root.path ? "file://" + root.path : ""
                scale: hover.containsMouse ? 1.02 : 1
                Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
            }
            Row {
                x: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 11
                spacing: 8
                Rectangle {
                    width: 18; height: 18; radius: 9
                    color: Theme.soft
                    anchors.verticalCenter: parent.verticalCenter
                    Icon { anchors.centerIn: parent; size: 12; color: Theme.accent; d: "M5 12l5 5L20 7" }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tr.s("Capture enregistrée · copiée")
                    color: Theme.fg
                    font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
                }
            }
            // temps restant
            Rectangle {
                anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.leftMargin: 16
                height: 2; radius: 1; color: Theme.accent; opacity: 0.5
                width: (parent.width - 32) * lifeBar.v
                QtObject { id: lifeBar; property real v: 1 }
                NumberAnimation {
                    target: lifeBar; property: "v"; from: 1; to: 0
                    duration: life.interval
                    running: root.shown
                    paused: hover.containsMouse
                }
            }

            DragHandler {
                id: drag
                target: null
                yAxis.enabled: false
                onTranslationChanged: card.dx = Math.max(-16, translation.x)
                onActiveChanged: if (!active) { if (card.dx > 80) root.shown = false; else card.dx = 0; }
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: m => {
                    if (m.button === Qt.LeftButton) { opener.command = ["xdg-open", root.path]; opener.running = true; }
                    root.shown = false;
                }
            }
        }
    }
}
