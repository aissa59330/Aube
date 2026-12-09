// Après un changement d'échelle : « Garder cet affichage ? » avec retour automatique au bout de 15 s.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: w
    readonly property bool open: Display.pending !== null
    visible: open || out.running
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "epure-scale"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    onOpenChanged: if (open) { inn.restart(); card.forceActiveFocus(); } else out.restart()

    Rectangle { id: veil; anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.35); opacity: card.opacity }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 400; height: col.implicitHeight + 40
        radius: 18
        color: Theme.win
        border.width: 1; border.color: Theme.line
        focus: true
        Keys.onReturnPressed: Display.keep()
        Keys.onEnterPressed: Display.keep()
        Keys.onEscapePressed: Display.revert()
        ParallelAnimation {
            id: inn
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200) }
            NumberAnimation { target: card; property: "scale"; from: 0.9; to: 1; duration: Theme.ms(380); easing.type: Easing.OutBack; easing.overshoot: 1.4 }
        }
        ParallelAnimation {
            id: out
            NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(180) }
            NumberAnimation { target: card; property: "scale"; to: 0.94; duration: Theme.ms(180) }
        }

        Column {
            id: col
            x: 22; y: 20; width: parent.width - 44
            spacing: 14
            Text {
                text: "Garder cet affichage ?"
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold
            }
            Text {
                width: parent.width; wrapMode: Text.Wrap
                text: Display.pending ? "Échelle passée de " + Display.label(Display.pending.prev) + " à " + Display.label(Display.pending.next)
                                        + ". Sans réponse, l'ancienne échelle revient dans " + Display.left + " s." : ""
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 13
            }
            // compte à rebours
            Rectangle {
                width: parent.width; height: 4; radius: 2
                color: Theme.dark ? "#2c3247" : "#e3e1dc"
                Rectangle {
                    height: parent.height; radius: 2; color: Theme.accent
                    width: parent.width * Display.left / 15
                    Behavior on width { NumberAnimation { duration: 1000; easing.type: Easing.Linear } }
                }
            }
            Row {
                anchors.right: parent.right
                spacing: 8
                SButton { text: "Revenir"; onClicked: Display.revert() }
                SButton { text: "Garder"; primary: true; onClicked: Display.keep() }
            }
        }
    }
}
