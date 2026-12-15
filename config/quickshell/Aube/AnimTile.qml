// Vignette qui joue en boucle une animation de fenêtre ou de bureau, pour choisir son style.
//   kind : pop | glisse | gnome (fenêtres)   h | v | fondu | hf (bureaux)
import QtQuick

Column {
    id: at
    property string kind: "pop"
    property string label: ""
    property bool cur: false
    signal picked()
    spacing: 8
    readonly property bool isWs: ["h", "v", "fondu", "hf"].indexOf(kind) >= 0
    property real t: 0

    SequentialAnimation {
        running: at.visible && Ui.settings      // seulement quand les Réglages sont ouverts
        loops: Animation.Infinite
        NumberAnimation { target: at; property: "t"; from: 0; to: 1; duration: Math.max(120, Theme.ms(at.isWs ? 520 : 460))
            easing.type: at.kind === "pop" ? Easing.OutBack : Easing.OutCubic; easing.overshoot: 1.4 }
        PauseAnimation { duration: 900 }
        NumberAnimation { target: at; property: "t"; to: 0; duration: Math.max(120, Theme.ms(at.isWs ? 520 : 260)); easing.type: Easing.InOutCubic }
        PauseAnimation { duration: 500 }
    }

    Rectangle {
        id: box
        width: 132; height: 84; radius: 12
        color: Theme.dark ? "#10131d" : "#ecebe7"
        border.width: at.cur ? 2 : 1
        border.color: at.cur ? Theme.accent : Theme.line
        clip: true
        scale: ma.containsMouse ? 1.03 : 1
        Behavior on scale { NumberAnimation { duration: 160 } }

        // ── fenêtre qui s'ouvre ──
        Rectangle {
            visible: !at.isWs
            width: 76; height: 46; radius: 7
            x: (box.width - width) / 2
            y: (box.height - height) / 2 + (at.kind === "glisse" ? (1 - at.t) * 34 : 0)
            color: Theme.win
            border.width: 1; border.color: Theme.accent
            opacity: Math.min(1, at.t * 1.4)
            scale: at.kind === "pop" ? 0.7 + 0.3 * at.t : 1
            transform: Scale { origin.y: 46; origin.x: 38; yScale: at.kind === "gnome" ? Math.max(0.01, at.t) : 1
                                xScale: at.kind === "gnome" ? 0.6 + 0.4 * at.t : 1 }
            Column { x: 8; y: 8; spacing: 4
                Rectangle { width: 30; height: 4; radius: 2; color: Theme.fg; opacity: 0.7 }
                Rectangle { width: 46; height: 4; radius: 2; color: Theme.dim; opacity: 0.5 } }
        }

        // ── deux bureaux qui se succèdent ──
        Repeater {
            model: at.isWs ? 2 : 0
            Rectangle {
                required property int index
                readonly property real p: index === 0 ? -at.t : 1 - at.t     // 0 = à l'écran
                width: box.width - 20; height: box.height - 20; radius: 7
                x: 10 + (at.kind === "h" ? p * box.width : (at.kind === "hf" ? p * box.width * 0.22 : 0))
                y: 10 + (at.kind === "v" ? p * box.height : 0)
                opacity: at.kind === "fondu" || at.kind === "hf" ? 1 - Math.abs(p) : 1
                color: index === 0 ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.30)
                                   : Qt.rgba(Theme.accent2.r, Theme.accent2.g, Theme.accent2.b, 0.30)
                Text { anchors.centerIn: parent; text: parent.index + 1; color: Theme.fg; opacity: 0.6
                    font.family: Theme.font; font.pixelSize: 18; font.weight: Font.Bold }
            }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: at.picked() }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: at.label
        color: at.cur ? Theme.fg : Theme.dim
        font.family: Theme.font; font.pixelSize: 12; font.weight: at.cur ? Font.DemiBold : Font.Normal
    }
}
