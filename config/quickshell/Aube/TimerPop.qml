// Menu du minuteur (clic droit sur l'heure) : durées rapides, durée libre ; pendant qu'il tourne : pause, +1 min, arrêter.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    exclusionMode: ExclusionMode.Normal
    id: w
    readonly property bool open: Ui.popup === "timer"
    // « alive » ne dépend pas directement de l'ouverture : sinon la fenêtre disparaît une image
    // à la fermeture puis revient pour l'animation de sortie, qui relance celle d'ouverture (clignotement)
    property bool alive: false
    visible: alive
    anchors { top: true; left: true }
    readonly property real sw: screen ? screen.width : 1920
    margins { top: 8; left: Math.max(14, Math.min(sw - 314, (Ui.originX < 0 ? sw / 2 : Ui.originX) - 150)) }
    implicitWidth: 300
    implicitHeight: 320
    mask: Region { item: card }
    color: "transparent"
    WlrLayershell.namespace: "aube-timer"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) { mins.text = ""; appear.restart(); if (!Countdown.active) mins.forceActiveFocus(); else card.forceActiveFocus(); }
    onOpenChanged: { if (open) { leave.stop(); if (w.alive) appear.restart(); w.alive = true; } else leave.restart(); }

    readonly property var presets: [1, 3, 5, 10, 15, 20, 30, 45, 60]
    function go(m) { if (m > 0) { Countdown.start(m * 60); Ui.popup = ""; } }

    Rectangle {
        id: card
        width: 300; height: col.implicitHeight + 28
        radius: 16; color: Theme.win
        border.width: 1; border.color: Theme.line
        focus: true
        Keys.onEscapePressed: Ui.popup = ""
        Keys.onSpacePressed: Countdown.pause()
        Behavior on height { enabled: !appear.running; NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutCubic } }
        property real sc: 1
        readonly property real ox: Math.max(0, Math.min(width, (Ui.originX < 0 ? w.sw / 2 : Ui.originX) - w.margins.left))
        transform: Scale { origin.x: card.ox; origin.y: 0; xScale: card.sc; yScale: card.sc }
        ParallelAnimation {
            id: appear
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200) }
            NumberAnimation { target: card; property: "y"; from: -6; to: 0; duration: Theme.ms(380); easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "sc"; from: 0.15; to: 1; duration: Theme.ms(480); easing.type: Easing.OutBack; easing.overshoot: 1.05 }
        }
        ParallelAnimation {
            id: leave
            onFinished: if (!open) w.alive = false
            NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(170) }
            NumberAnimation { target: card; property: "sc"; to: 0.3; duration: Theme.ms(180); easing.type: Easing.InCubic }
        }

        Column {
            id: col
            x: 14; y: 14; width: parent.width - 28
            spacing: 10
            Text { text: Tr.s("Minuteur"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }

            // ── en cours ──
            Column {
                visible: Countdown.active
                width: parent.width; spacing: 10
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Countdown.fmt(Countdown.left)
                    color: Countdown.paused ? Theme.dim : Theme.fg
                    font.family: Theme.font; font.pixelSize: 40; font.weight: Font.Bold; font.features: { "tnum": 1 }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Countdown.paused ? Tr.s("En pause") : Tr.s("Fin à ") + Qt.formatTime(new Date(Countdown.endAt), "hh:mm")
                    color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 6
                    SButton { primary: true; text: Countdown.paused ? Tr.s("Reprendre") : Tr.s("Pause")
                        icon: Countdown.paused ? "M7 4l13 8-13 8z" : "M7 4h3v16H7zM14 4h3v16h-3z"
                        onClicked: Countdown.pause() }
                    SButton { text: "+1 min"; onClicked: Countdown.add(60) }
                    SButton { text: Tr.s("Arrêter"); danger: true; onClicked: { Countdown.stop(); Ui.popup = ""; } }
                }
            }

            // ── à lancer ──
            Grid {
                visible: !Countdown.active
                width: parent.width; columns: 3; spacing: 6
                Repeater {
                    model: w.presets
                    Rectangle {
                        required property var modelData
                        width: (col.width - 12) / 3; height: 38; radius: 10
                        color: pma.containsMouse ? Theme.soft : Theme.card
                        border.width: 1; border.color: pma.containsMouse ? Theme.accent : Theme.line
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                        scale: pma.pressed ? 0.95 : 1
                        Behavior on scale { NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                        Text { anchors.centerIn: parent; text: modelData === 60 ? "1 h" : modelData + " min"
                            color: pma.containsMouse ? Theme.accent : Theme.fg
                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                        MouseArea { id: pma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: w.go(modelData) }
                    }
                }
            }
            // durée libre : on tape le nombre de minutes, Entrée
            Row {
                visible: !Countdown.active
                width: parent.width; spacing: 6
                Rectangle {
                    width: parent.width - goBtn.width - 6; height: 34; radius: 9
                    color: Theme.win2
                    border.width: mins.activeFocus ? 1.5 : 0; border.color: Theme.accent
                    TextInput {
                        id: mins
                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.fg; selectionColor: Theme.accent
                        font.family: Theme.font; font.pixelSize: 13
                        validator: RegularExpressionValidator { regularExpression: /^\d{0,3}([.,]\d)?$/ }
                        Keys.onEscapePressed: Ui.popup = ""
                        onAccepted: w.go(parseFloat(text.replace(",", ".")))
                        Text { visible: !mins.text; anchors.verticalCenter: parent.verticalCenter
                            text: Tr.s("Autre durée, en minutes"); color: Theme.dim; font: mins.font }
                    }
                }
                SButton { id: goBtn; primary: true; text: Tr.s("Lancer"); height: 34
                    onClicked: w.go(parseFloat(mins.text.replace(",", "."))) }
            }
            Text {
                visible: !Countdown.active
                width: parent.width; wrapMode: Text.WordWrap
                text: "Dans la barre : clic milieu = pause, molette = ± 1 min."
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
            }
        }
    }
}
