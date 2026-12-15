// Indicateur de bureau : quand on change de bureau, une pastille apparaît au centre de l'écran
// avec le numéro et les points ; le point actif glisse comme une goutte vers le nouveau bureau.
// Ne bloque jamais les clics. Désactivable dans Réglages › Animations.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: w
        required property var modelData
        screen: modelData

        readonly property var mon: Hyprland.monitorFor(w.screen)
        readonly property int ws: mon && mon.activeWorkspace ? mon.activeWorkspace.id : 1
        readonly property int count: {
            var n = Config.s.barWorkspaces, v = Hyprland.workspaces.values;
            for (var i = 0; i < v.length; i++) if (v[i].id > n && v[i].id <= 10) n = v[i].id;
            return Math.max(n, ws > 0 && ws <= 10 ? ws : 0);
        }
        function busy(id) {
            var v = Hyprland.workspaces.values;
            for (var i = 0; i < v.length; i++)
                if (v[i].id === id) return (v[i].toplevels ? v[i].toplevels.values.length : 0) > 0;
            return false;
        }

        property bool ready: false
        Timer { running: true; interval: 1500; onTriggered: w.ready = true }
        property bool shown: false
        onWsChanged: {
            if (!ready || Config.s.wsOsd === false || !Theme.anim || ws < 1 || ws > 10) return;
            shown = true;
            hide.restart();
            if (pill.opacity < 0.5) pop.restart(); else bump.restart();
        }
        Timer { id: hide; interval: 750; onTriggered: w.shown = false }

        visible: shown || pill.opacity > 0.01
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "aube-wsosd"
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle {
            id: pill
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.72)
            width: Math.max(150, dots.width + 48); height: 74
            radius: 22
            color: Qt.rgba(Theme.win.r, Theme.win.g, Theme.win.b, 0.86)
            border.width: 1; border.color: Theme.line
            opacity: w.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: w.shown ? Theme.ms(160) : Theme.ms(380); easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
            transform: Translate { id: tr; y: 0 }

            // entrée : monte avec un rebond ; nouveau changement pendant l'affichage : petit sursaut
            ParallelAnimation {
                id: pop
                NumberAnimation { target: pill; property: "scale"; from: 0.82; to: 1; duration: Theme.ms(460); easing.type: Easing.OutBack; easing.overshoot: 1.6 }
                NumberAnimation { target: tr; property: "y"; from: 24; to: 0; duration: Theme.ms(460); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }
            SequentialAnimation {
                id: bump
                NumberAnimation { target: pill; property: "scale"; to: 1.05; duration: Theme.ms(90); easing.type: Easing.OutQuad }
                NumberAnimation { target: pill; property: "scale"; to: 1; duration: Theme.ms(320); easing.type: Easing.OutBack; easing.overshoot: 2 }
            }

            // numéro : l'ancien sort, le nouveau entre dans le sens du déplacement
            Item {
                id: num
                anchors.horizontalCenter: parent.horizontalCenter
                y: 12; width: 120; height: 26
                clip: true
                property int last: w.ws
                property bool fwd: true
                property string a: Tr.s("Bureau ") + w.ws
                property string b: ""
                Connections {
                    target: w
                    function onWsChanged() {
                        num.fwd = w.ws > num.last;
                        num.b = Tr.s("Bureau ") + num.last;
                        num.last = w.ws;
                        num.a = Tr.s("Bureau ") + w.ws;
                        roll.restart();
                    }
                }
                Text {
                    id: tIn
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: num.a
                    color: Theme.fg
                    font.family: Theme.font; font.pixelSize: 17; font.weight: Font.DemiBold
                }
                Text {
                    id: tOut
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: num.b
                    color: Theme.fg
                    opacity: 0
                    font.family: Theme.font; font.pixelSize: 17; font.weight: Font.DemiBold
                }
                ParallelAnimation {
                    id: roll
                    NumberAnimation { target: tIn; property: "x"; from: (num.width - tIn.width) / 2 + (num.fwd ? 40 : -40); to: (num.width - tIn.width) / 2; duration: Theme.ms(380); easing.type: Easing.OutCubic }
                    NumberAnimation { target: tIn; property: "opacity"; from: 0; to: 1; duration: Theme.ms(260) }
                    NumberAnimation { target: tOut; property: "x"; from: (num.width - tOut.width) / 2; to: (num.width - tOut.width) / 2 + (num.fwd ? -40 : 40); duration: Theme.ms(380); easing.type: Easing.OutCubic }
                    NumberAnimation { target: tOut; property: "opacity"; from: 1; to: 0; duration: Theme.ms(220) }
                }
            }

            // points + goutte qui s'étire
            Item {
                id: dots
                anchors.horizontalCenter: parent.horizontalCenter
                y: 48
                readonly property int slot: 18
                width: w.count * slot - 10; height: 8
                readonly property real target: (Math.max(1, Math.min(w.ws, w.count)) - 1) * slot
                property real lastT: target
                property bool goRight: true
                property real l: target - 6
                property real r: target + 14
                onTargetChanged: { goRight = target > lastT; lastT = target; l = target - 6; r = target + 14; }
                Behavior on l { NumberAnimation { duration: dots.goRight ? Theme.ms(520) : Theme.ms(260); easing.type: Easing.OutCubic } }
                Behavior on r { NumberAnimation { duration: dots.goRight ? Theme.ms(260) : Theme.ms(520); easing.type: Easing.OutCubic } }
                Repeater {
                    model: w.count
                    Rectangle {
                        required property int index
                        x: index * dots.slot
                        width: 8; height: 8; radius: 4
                        color: Theme.dim
                        opacity: w.busy(index + 1) ? 0.8 : 0.3
                    }
                }
                Rectangle {
                    x: dots.l; width: Math.max(8, dots.r - dots.l); height: 8; radius: 4
                    color: Theme.accent
                }
            }
        }
    }
}
