// Dispositions d'ancrage (SUPER + Z) : choisir où placer la fenêtre active, comme sous Windows 11.
//   Clic sur une zone, ou chiffres 1-9 / flèches + Entrée. SUPER + CTRL + flèches ancre directement.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root
    readonly property bool open: Ui.popup === "snap"
    property string addr: ""
    property string title: ""
    property int sel: 0

    // chaque disposition : une liste de zones [x, y, l, h] en fractions de l'écran
    readonly property var layouts: [
        { n: Tr.s("Moitiés"), z: [["gauche", 0, 0, .5, 1], ["droite", .5, 0, .5, 1]] },
        { n: Tr.s("Quarts"), z: [["hg", 0, 0, .5, .5], ["hd", .5, 0, .5, .5], ["bg", 0, .5, .5, .5], ["bd", .5, .5, .5, .5]] },
        { n: Tr.s("Tiers"), z: [["tiers-g", 0, 0, 1/3, 1], ["tiers-c", 1/3, 0, 1/3, 1], ["tiers-d", 2/3, 0, 1/3, 1]] },
        { n: Tr.s("Haut / bas"), z: [["haut", 0, 0, 1, .5], ["bas", 0, .5, 1, .5]] },
        { n: Tr.s("Centre"), z: [["centre", .15, .1, .7, .8]] },
        { n: Tr.s("Plein écran"), z: [["plein", 0, 0, 1, 1]] }
    ]
    // toutes les zones à la suite (pour le clavier)
    readonly property var flat: {
        var o = [];
        for (var i = 0; i < layouts.length; i++) for (var j = 0; j < layouts[i].z.length; j++) o.push(layouts[i].z[j][0]);
        return o.concat(["mosaique"]);
    }

    IpcHandler {
        target: "snap"
        function toggle(): void { if (root.open) Ui.popup = ""; else who.running = true; }
    }
    // fenêtre visée : celle qui a le focus au moment de l'ouverture
    Process {
        id: who
        command: ["hyprctl", "-j", "activewindow"]
        stdout: StdioCollector {
            onStreamFinished: {
                var w = {};
                try { w = JSON.parse(text); } catch (e) {}
                if (!w.address) return;
                root.addr = w.address; root.title = w.title || w["class"] || "";
                root.sel = 0;
                Ui.originX = -1;
                Ui.popup = "snap";
            }
        }
    }
    function apply(zone) {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/aube-snap", zone, root.addr]);
        Ui.popup = "";
    }

    PanelWindow {
        id: win
        exclusionMode: ExclusionMode.Normal
        // « alive » ne dépend pas directement de l'ouverture : sinon la fenêtre disparaît une image
        // à la fermeture puis revient pour l'animation de sortie, qui relance celle d'ouverture (clignotement)
        property bool alive: false
        visible: alive
        anchors.top: true
        margins.top: 8
        implicitWidth: 560
        implicitHeight: 300
        color: "transparent"
        mask: Region { item: card }
        WlrLayershell.namespace: "aube-snap"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        onVisibleChanged: if (visible) { appear.restart(); card.forceActiveFocus(); }
        Connections { target: root; function onOpenChanged() { if (root.open) { leave.stop(); if (win.alive) appear.restart(); win.alive = true; } else leave.restart(); } }

        Rectangle {
            id: card
            x: 10; width: 540
            height: body.implicitHeight + 28
            radius: 18
            color: Theme.win
            border.width: 1; border.color: Theme.line
            focus: true
            property real sc: 1
            transform: Scale { origin.x: card.width / 2; origin.y: 0; xScale: card.sc; yScale: card.sc }
            ParallelAnimation {
                id: appear
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(180) }
                NumberAnimation { target: card; property: "sc"; from: 0.85; to: 1; duration: Theme.ms(380); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }
            ParallelAnimation {
                id: leave
                onFinished: if (!root.open) win.alive = false
                NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(150) }
                NumberAnimation { target: card; property: "sc"; to: 0.92; duration: Theme.ms(150) }
            }

            Keys.onEscapePressed: Ui.popup = ""
            Keys.onRightPressed: root.sel = (root.sel + 1) % root.flat.length
            Keys.onLeftPressed: root.sel = (root.sel + root.flat.length - 1) % root.flat.length
            Keys.onDownPressed: root.sel = Math.min(root.flat.length - 1, root.sel + 4)
            Keys.onUpPressed: root.sel = Math.max(0, root.sel - 4)
            Keys.onReturnPressed: root.apply(root.flat[root.sel])
            Keys.onEnterPressed: root.apply(root.flat[root.sel])
            Keys.onPressed: e => {
                if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) { root.apply(root.flat[e.key - Qt.Key_1]); e.accepted = true; }
                else if (e.key === Qt.Key_Z && (e.modifiers & Qt.MetaModifier)) { Ui.popup = ""; e.accepted = true; }
            }

            Column {
                id: body
                x: 14; y: 14; width: parent.width - 28
                spacing: 12

                Item {
                    width: parent.width; height: 20
                    Text { x: 4; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Ancrer la fenêtre")
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.Bold }
                    Text { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 160; horizontalAlignment: Text.AlignRight; elide: Text.ElideRight
                        text: root.title; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
                }

                Grid {
                    id: grid
                    columns: 3; spacing: 10
                    Repeater {
                        model: root.layouts
                        // une miniature d'écran découpée en zones cliquables
                        Rectangle {
                            id: lay
                            required property var modelData
                            required property int index
                            readonly property int first: {
                                var k = 0;
                                for (var i = 0; i < index; i++) k += root.layouts[i].z.length;
                                return k;
                            }
                            width: (body.width - 20) / 3; height: 96; radius: 12
                            color: Theme.card; border.width: 1; border.color: Theme.line
                            opacity: 0
                            transform: Translate { id: lt; y: 0 }
                            Component.onCompleted: enter.start()
                            Connections { target: win; function onVisibleChanged() { if (win.visible) enter.restart(); } }
                            SequentialAnimation {
                                id: enter
                                PropertyAction { target: lay; property: "opacity"; value: 0 }
                                PauseAnimation { duration: Theme.ms(30 * lay.index) }
                                ParallelAnimation {
                                    NumberAnimation { target: lay; property: "opacity"; to: 1; duration: Theme.ms(200) }
                                    NumberAnimation { target: lt; property: "y"; from: 8; to: 0; duration: Theme.ms(300); easing.type: Easing.OutCubic }
                                }
                            }
                            Item {
                                id: scr
                                x: 10; y: 8; width: parent.width - 20; height: 62
                                Repeater {
                                    model: lay.modelData.z
                                    Rectangle {
                                        required property var modelData
                                        required property int index
                                        readonly property bool on: zma.containsMouse || root.sel === lay.first + index
                                        x: modelData[1] * scr.width + 2; y: modelData[2] * scr.height + 2
                                        width: modelData[3] * scr.width - 4; height: modelData[4] * scr.height - 4
                                        radius: 6
                                        color: on ? Theme.accent : (Theme.dark ? "#2c3247" : "#e3e1dc")
                                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                                        scale: zma.pressed ? 0.94 : 1
                                        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
                                        Text { anchors.centerIn: parent; text: lay.first + parent.index + 1
                                            visible: lay.first + parent.index < 9
                                            color: parent.on ? "#ffffff" : Theme.dim; opacity: 0.8
                                            font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold }
                                        MouseArea { id: zma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onEntered: root.sel = lay.first + parent.index
                                            onClicked: root.apply(parent.modelData[0]) }
                                    }
                                }
                            }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                                text: lay.modelData.n; color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                        }
                    }
                }

                // retour en mosaïque + aide
                Item {
                    width: parent.width; height: 30
                    Rectangle {
                        id: tileBtn
                        readonly property bool on: tma.containsMouse || root.sel === root.flat.length - 1
                        height: 30; width: tl.implicitWidth + 28; radius: 15
                        color: on ? Theme.accent : Theme.win2
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                        Text { id: tl; anchors.centerIn: parent; text: Tr.s("Remettre en mosaïque")
                            color: tileBtn.on ? "#ffffff" : Theme.fg; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium }
                        MouseArea { id: tma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: root.apply("mosaique") }
                    }
                    Text { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter
                        text: Tr.s("1-9 · flèches · Entrée · SUPER+CTRL+flèches")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                }
            }
        }
    }
}
