// Menus de la barre : Wi-Fi, Bluetooth et Son (la logique est dans Net.qml, les listes dans WifiList / BtList).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root
    readonly property bool open: Ui.popup === "wifi" || Ui.popup === "bt" || Ui.popup === "sound"

    // qs -c Aube ipc call popup toggle wifi | bt
    IpcHandler {
        target: "popup"
        function toggle(name: string): void { Ui.toggle(name); }
    }

    // ───────────── fenêtres ─────────────
    // zone transparente sous la barre : un clic à côté ferme le menu
    PanelWindow {
        exclusionMode: ExclusionMode.Normal   // passe au-dessus des fenêtres sans les pousser
        visible: Ui.popup !== ""
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        WlrLayershell.namespace: "aube-popup-catcher"
        WlrLayershell.layer: WlrLayer.Top
        MouseArea { anchors.fill: parent; onClicked: Ui.popup = "" }
    }

    PanelWindow {

        exclusionMode: ExclusionMode.Normal   // passe au-dessus des fenêtres sans les pousser
        id: pop
        // « alive » ne dépend pas directement de l'ouverture : sinon la fenêtre disparaît une image
        // à la fermeture puis revient pour l'animation de sortie, qui relance celle d'ouverture (clignotement)
        property bool alive: false
        visible: alive
        anchors { top: true; right: true }
        margins { top: 8; right: 14 }
        implicitWidth: 340
        // taille fixe : la fenêtre ne se redimensionne plus quand la liste change (évite les saccades)
        implicitHeight: Math.min(760, (screen ? screen.height : 1080) - 40)
        mask: Region { item: card }
        color: "transparent"
        WlrLayershell.namespace: "aube-popup"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        onVisibleChanged: if (visible) appear.restart()
        Connections { target: root; function onOpenChanged() { if (root.open) { leave.stop(); if (pop.alive) appear.restart(); pop.alive = true; } else leave.restart(); } }

        Rectangle {
            id: card
            width: 340
            height: (Ui.popup === "bt" ? btCol.implicitHeight : Ui.popup === "sound" ? soundCol.implicitHeight : wifiCol.implicitHeight) + 24
            radius: 16
            color: Theme.win
            border.width: 1
            border.color: Theme.line
            focus: true
            Keys.onEscapePressed: Ui.popup = ""
            // le menu sort de l'icône cliquée
            property real sc: 1
            readonly property real ox: Ui.originX < 0 ? width : Math.max(0, Math.min(width, Ui.originX - ((pop.screen ? pop.screen.width : 1920) - 14 - width)))
            transform: Scale { origin.x: card.ox; origin.y: 0; xScale: card.sc; yScale: card.sc }
            Behavior on height { enabled: !appear.running; NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutCubic } }
            ParallelAnimation {
                id: appear
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200) }
                NumberAnimation { target: card; property: "y"; from: -6; to: 0; duration: Theme.ms(380); easing.type: Easing.OutCubic }
                NumberAnimation { target: card; property: "sc"; from: 0.12; to: 1; duration: Theme.ms(460); easing.type: Easing.OutBack; easing.overshoot: 1.05 }
            }
            ParallelAnimation {
                id: leave
                onFinished: if (!root.open) pop.alive = false
                NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(170) }
                NumberAnimation { target: card; property: "sc"; to: 0.3; duration: Theme.ms(180); easing.type: Easing.InCubic }
            }
            WifiList { id: wifiCol; visible: Ui.popup === "wifi"; x: 12; y: 12; width: parent.width - 24 }
            BtList { id: btCol; visible: Ui.popup === "bt"; x: 12; y: 12; width: parent.width - 24 }
            SoundMenu { id: soundCol; visible: Ui.popup === "sound"; x: 12; y: 12; width: parent.width - 24 }
        }
    }
}
