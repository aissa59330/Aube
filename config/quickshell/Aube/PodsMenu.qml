// Menu des AirPods (clic sur leur icône dans la barre), comme sur Mac :
//   les écouteurs dessinés et animés avec leur batterie, puis le contrôle du bruit.
import QtQuick
import Quickshell

Column {
    id: m
    spacing: 10
    readonly property bool shown: visible && Ui.popup === "pods"
    readonly property var p: Output.pods
    readonly property bool pro: Output.kind !== "airpods"
    readonly property bool max: Output.kind === "airpodsMax"
    function lvl(v) { return v === null || v === undefined ? -1 : v; }

    // ── titre ──
    Item {
        width: parent.width; height: 34
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Text { text: Output.desc.replace(/\s+(de|d')\s*\S.*$/i, "") || "AirPods"
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
            Text { text: Tr.s("Connecté"); color: Theme.accent; font.family: Theme.font; font.pixelSize: 11 }
        }
    }

    // ── les écouteurs, qui flottent doucement ──
    Item {
        id: stage
        width: parent.width; height: m.max ? 120 : 150

        // AirPods Max : le casque en grand
        Icon {
            visible: m.max
            anchors.horizontalCenter: parent.horizontalCenter; y: 8
            size: 80; color: Theme.fg; d: Output.icons.airpodsMax
        }

        Repeater {
            model: m.max ? [] : [{ side: "left", x: -46 }, { side: "right", x: 46 }]
            Item {
                id: pod
                required property var modelData
                required property int index
                readonly property int pct: m.lvl(m.p ? m.p[modelData.side] : null)
                readonly property bool charging: m.p ? !!m.p["charging" + (modelData.side === "left" ? "Left" : "Right")] : false
                width: 54; height: 140
                x: stage.width / 2 + modelData.x - width / 2

                // arrivée : glisse depuis le centre en tournant un peu, puis flottement
                property real enter: 0
                property real bob: 0
                Connections {
                    target: m
                    function onShownChanged() { if (m.shown) { pod.enter = 0; arrive.restart(); } }
                }
                NumberAnimation { id: arrive; target: pod; property: "enter"; from: 0; to: 1
                    duration: Theme.ms(700 + pod.index * 120); easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                SequentialAnimation on bob {
                    running: m.shown && Theme.anim; loops: Animation.Infinite
                    NumberAnimation { to: -4; duration: 1500 + pod.index * 260; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0; duration: 1500 + pod.index * 260; easing.type: Easing.InOutSine }
                }

                PodArt {
                    id: art
                    pro: m.pro
                    mirror: pod.modelData.side === "right"
                    dim: pod.pct < 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 4 + pod.bob + (1 - pod.enter) * -18
                    opacity: pod.enter * (dim ? 0.35 : 1)
                    rotation: (1 - pod.enter) * (pod.modelData.side === "left" ? -25 : 25) + (pod.modelData.side === "left" ? -8 : 8)
                }

                // batterie sous l'écouteur
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 96; spacing: 4
                    opacity: pod.enter
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: pod.modelData.side === "left" ? Tr.s("Gauche") : Tr.s("Droite")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 10
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 3
                        Icon { visible: pod.charging; anchors.verticalCenter: parent.verticalCenter; size: 11; filled: true
                            color: Theme.ok; d: "M13 2L3 14h9l-1 8 10-12h-9z" }
                        Text { text: pod.pct < 0 ? "—" : pod.pct + " %"
                            color: pod.pct >= 0 && pod.pct <= 20 ? Theme.red : Theme.fg
                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 46; height: 4; radius: 2; color: Theme.line
                        Rectangle { height: parent.height; radius: 2
                            width: parent.width * Math.max(0, pod.pct) / 100
                            color: pod.pct <= 20 ? Theme.red : Theme.ok
                            Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } } }
                    }
                }
            }
        }
    }

    // ── boîtier ──
    Text {
        visible: Output.caseText !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        text: Output.caseText
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
    }

    Rectangle { width: parent.width; height: 1; color: Theme.line; visible: Output.modes.length > 0 }

    // ── contrôle du bruit ──
    Text {
        visible: Output.modes.length > 0
        text: Tr.s("Contrôle du bruit").toUpperCase()
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.6
    }
    Repeater {
        model: Output.modes
        Rectangle {
            id: row
            required property string modelData
            readonly property bool on: Output.mode === modelData
            readonly property var info: ({
                anc: { name: Tr.s("Réduction du bruit"), icon: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z" },
                adaptive: { name: Tr.s("Adaptatif"), icon: "M12 3l1.8 4.6L18 9l-4.2 1.4L12 15l-1.8-4.6L6 9l4.2-1.4zM18 15l.9 2.1L21 18l-2.1.9L18 21l-.9-2.1L15 18l2.1-.9z" },
                transparency: { name: Tr.s("Transparence"), icon: "M2 12h3M19 12h3M7 8v8M12 5v14M17 8v8" },
                off: { name: Tr.s("Désactivé"), icon: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM5.6 5.6l12.8 12.8" }
            })[modelData]
            width: m.width; height: 40; radius: 10
            color: rma.containsMouse ? Theme.win2 : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Rectangle {
                x: 6; width: 28; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: row.on ? Theme.accent : Theme.win2
                Behavior on color { ColorAnimation { duration: Theme.fast } }
                scale: rma.pressed ? 0.9 : 1
                Behavior on scale { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                Icon { anchors.centerIn: parent; size: 15; d: row.info.icon
                    color: row.on ? (Theme.dark ? "#141824" : "#ffffff") : Theme.fg }
            }
            Text {
                x: 44; anchors.verticalCenter: parent.verticalCenter
                text: row.info.name
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 13
                font.weight: row.on ? Font.DemiBold : Font.Medium
            }
            MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: Output.setMode(row.modelData) }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.line }

    // ── bas : réglages Bluetooth ──
    Rectangle {
        width: parent.width; height: 34; radius: 10
        color: sma.containsMouse ? Theme.win2 : "transparent"
        Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Réglages Bluetooth…")
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 13 }
        MouseArea { id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: Ui.openSettings("reseau") }
    }
}
