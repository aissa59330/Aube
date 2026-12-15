// Ouverture de session : le bureau sort du noir, un « Bonjour » apparaît puis s'efface.
// Ne se joue qu'une fois par session Hyprland (pas aux rechargements de la configuration).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root
    readonly property string marker: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/aube-started-" + (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "x")
    property bool play: false

    // test : qs -c Aube ipc call startup replay
    IpcHandler { target: "startup"; function replay(): void { root.play = false; root.play = true; seq.restart(); } }

    Process {
        running: true
        command: ["sh", "-c", "test -e \"$1\" && echo seen || { touch \"$1\"; echo new; }", "sh", root.marker]
        stdout: StdioCollector { onStreamFinished: if (text.trim() === "new" && Theme.anim) { root.play = true; seq.restart(); } }
    }

    readonly property string greeting: {
        var h = new Date().getHours();
        return h < 5 ? Tr.s("Bonne nuit") : h < 12 ? Tr.s("Bonjour") : h < 18 ? Tr.s("Bon après-midi") : Tr.s("Bonsoir");
    }

    PanelWindow {
        visible: root.play
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "aube-startup"
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle { id: veil; anchors.fill: parent; color: "#07080d"; opacity: 1 }

        Column {
            id: hello
            anchors.centerIn: parent
            spacing: 6
            opacity: 0
            scale: 0.94
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.greeting
                color: "white"
                font.family: Theme.font; font.pixelSize: 46; font.weight: Font.Light
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: new Date().toLocaleDateString(Tr.locale, "dddd d MMMM")
                color: Qt.rgba(1, 1, 1, 0.6)
                font.family: Theme.font; font.pixelSize: 15
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 40 * bar.v; height: 3; radius: 2
                color: Theme.accent
                QtObject { id: bar; property real v: 0 }
            }
        }

        SequentialAnimation {
            id: seq
            PropertyAction { target: veil; property: "opacity"; value: 1 }
            PropertyAction { target: hello; property: "opacity"; value: 0 }
            PropertyAction { target: hello; property: "scale"; value: 0.94 }
            PropertyAction { target: bar; property: "v"; value: 0 }
            PauseAnimation { duration: 250 }
            ParallelAnimation {
                NumberAnimation { target: hello; property: "opacity"; to: 1; duration: Theme.ms(600); easing.type: Easing.OutCubic }
                NumberAnimation { target: hello; property: "scale"; to: 1; duration: Theme.ms(900); easing.type: Easing.OutCubic }
                NumberAnimation { target: bar; property: "v"; to: 1; duration: Theme.ms(1000); easing.type: Easing.InOutCubic }
            }
            PauseAnimation { duration: Theme.ms(350) }
            ParallelAnimation {
                NumberAnimation { target: hello; property: "opacity"; to: 0; duration: Theme.ms(500); easing.type: Easing.InCubic }
                NumberAnimation { target: hello; property: "scale"; to: 1.06; duration: Theme.ms(600); easing.type: Easing.InCubic }
                NumberAnimation { target: veil; property: "opacity"; to: 0; duration: Theme.ms(1100); easing.type: Easing.InOutQuad }
            }
            ScriptAction { script: root.play = false }
        }
    }
}
