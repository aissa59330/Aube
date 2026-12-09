// Mini-lecteur qui sort de la pastille « musique » de la barre.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {

    exclusionMode: ExclusionMode.Normal   // passe au-dessus des fenêtres sans les pousser
    id: w
    readonly property bool open: Ui.popup === "media"
    visible: open || leave.running
    anchors { top: true; left: true }
    readonly property real sw: screen ? screen.width : 1920
    margins { top: 8; left: Math.max(14, Math.min(sw - 374, (Ui.originX < 0 ? sw / 2 : Ui.originX) - 180)) }
    implicitWidth: 360
    implicitHeight: 140
    color: "transparent"
    WlrLayershell.namespace: "epure-media"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) appear.restart()
    onOpenChanged: if (!open) leave.restart()

    Item {
        id: holder
        x: 0; width: 360; height: 132
        focus: true
        Keys.onEscapePressed: Ui.popup = ""
        Keys.onSpacePressed: Player.toggle()
        property real sc: 1
        readonly property real ox: Math.max(0, Math.min(width, (Ui.originX < 0 ? w.sw / 2 : Ui.originX) - w.margins.left))
        transform: Scale { origin.x: holder.ox; origin.y: 0; xScale: holder.sc; yScale: holder.sc }
        ParallelAnimation {
            id: appear
            NumberAnimation { target: holder; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200) }
            NumberAnimation { target: holder; property: "y"; from: -6; to: 0; duration: Theme.ms(380); easing.type: Easing.OutCubic }
            NumberAnimation { target: holder; property: "sc"; from: 0.15; to: 1; duration: Theme.ms(480); easing.type: Easing.OutBack; easing.overshoot: 1.05 }
        }
        ParallelAnimation {
            id: leave
            NumberAnimation { target: holder; property: "opacity"; to: 0; duration: Theme.ms(170) }
            NumberAnimation { target: holder; property: "sc"; to: 0.3; duration: Theme.ms(180); easing.type: Easing.InCubic }
        }
        MediaCard { anchors.fill: parent; color: Theme.win; radius: 16 }
    }
}
