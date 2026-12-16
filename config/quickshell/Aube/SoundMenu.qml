// Menu Son (clic sur l'icône de son de la barre), comme sur Mac :
//   avec des AirPods : les écouteurs dessinés et animés, leur batterie et le contrôle du bruit ;
//   toujours : le volume, le choix de la sortie et un lien vers les réglages Son.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Column {
    id: m
    spacing: 10
    readonly property bool shown: visible && Ui.popup === "sound"
    readonly property var p: Output.pods
    readonly property bool pro: Output.kind !== "airpods"
    readonly property bool max: Output.kind === "airpodsMax"
    function lvl(v) { return v === null || v === undefined ? -1 : v; }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var outs: Pipewire.nodes.values.filter(function (n) { return n.audio && !n.isStream && n.isSink; })
    PwObjectTracker { objects: m.outs }
    function devName(n) {
        var t = n.nickname || n.description || n.name || "";
        // carte son du PC : « ALC257 Analog », « … HD Audio Controller » → « Haut-parleurs intégrés »
        if (/^alsa_output/.test(n.name || "") && !/hdmi|displayport/i.test(t + (n.name || ""))
            && /analog|speaker|HD Audio|^ALC\d+/i.test(t)) return Tr.s("Haut-parleurs intégrés");
        return t.replace(/ Analog Stereo| Stéréo analogique| Digital Stereo.*$/g, "")
                .replace(/\s+(de|d')\s*\S.*$/i, "");
    }
    // icône d'une sortie : AirPods (par modèle), casque ou haut-parleur
    function outIcon(n) {
        var d = n.nickname || n.description || "";
        if (/airpods\s*max/i.test(d)) return Output.icons.airpodsMax;
        if (/airpods\s*pro/i.test(d)) return Output.icons.airpodsPro;
        if (/airpods/i.test(d)) return Output.icons.airpods;
        if (/bluez/i.test(n.name || "") || /casque|headphone|headset|buds/i.test(d)) return Output.icons.headphones;
        return "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6";
    }

    // ── titre ──
    Item {
        width: parent.width; height: Output.isPods ? 34 : 22
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Text { text: Output.isPods ? (Output.desc.replace(/\s+(de|d')\s*\S.*$/i, "") || "AirPods") : Tr.s("Son")
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
            Text { visible: Output.isPods; text: Tr.s("Connecté"); color: Theme.accent; font.family: Theme.font; font.pixelSize: 11 }
        }
    }

    // ── les écouteurs, qui flottent doucement ──
    Item {
        id: stage
        visible: Output.isPods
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
        visible: Output.isPods && Output.caseText !== ""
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

    Rectangle { width: parent.width; height: 1; color: Theme.line; visible: Output.isPods }

    // ── volume ──
    Row {
        width: parent.width; spacing: 10
        readonly property bool muted: m.sink && m.sink.audio ? m.sink.audio.muted : false
        Icon {
            anchors.verticalCenter: parent.verticalCenter; size: 16
            color: parent.muted ? Theme.dim : Theme.fg
            d: parent.muted ? "M4 9h4l5-4v14l-5-4H4zM17 9l4 6M21 9l-4 6" : "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11"
            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor
                onClicked: if (m.sink && m.sink.audio) m.sink.audio.muted = !m.sink.audio.muted }
        }
        SSlider {
            width: parent.width - 26
            from: 0; to: 100; step: 1; suffix: " %"
            value: m.sink && m.sink.audio ? (Math.round(m.sink.audio.volume * 100) || 0) : 0
            muted: parent.muted
            onMoved: v => { if (m.sink && m.sink.audio) { m.sink.audio.muted = false; m.sink.audio.volume = v / 100; } }
        }
    }

    // ── niveau sonore dans le casque, avec la zone dangereuse (comme l'iPhone) ──
    //   aube-level mesure le son envoyé au casque ; le volume est souvent appliqué dans le casque lui-même,
    //   donc niveau estimé ≈ 108 dB (maximum typique d'écouteurs) + niveau du son (dBFS) + volume (dB).
    //   Repères de l'OMS : moins de 80 dB sans risque, 80 à 90 dB à limiter, plus de 90 dB dangereux.
    Item {
        id: lvl
        readonly property bool head: !!m.sink && (/^bluez_output/.test(m.sink.name || "")
                                      || /headphone|headset|casque|écouteur/i.test(m.sink.description || ""))
        visible: head
        width: parent.width; height: 48
        property real pow: 0                  // puissance moyenne lissée (~3 s)
        readonly property real vol: m.sink && m.sink.audio && !m.sink.audio.muted ? m.sink.audio.volume : 0
        readonly property real spl: pow < 1e-9 || vol < 0.001 ? 0 : 108 + 10 * Math.log10(pow) + 60 * Math.log10(vol)
        readonly property color zone: spl >= 90 ? Theme.red : spl >= 80 ? Theme.warn : Theme.ok
        readonly property string word: spl <= 0 ? Tr.s("Silence") : spl >= 90 ? Tr.s("Dangereux") : spl >= 80 ? Tr.s("Élevé") : Tr.s("OK")
        Process {
            running: m.shown && lvl.head && !!m.sink
            command: [Quickshell.env("HOME") + "/.local/bin/aube-level", m.sink ? m.sink.name : ""]
            onRunningChanged: if (!running) lvl.pow = 0
            stdout: SplitParser {
                onRead: line => {
                    var db = parseFloat(line); if (isNaN(db)) return;
                    var p = db <= -90 ? 0 : Math.pow(10, db / 10);
                    lvl.pow = lvl.pow === 0 ? p : lvl.pow * 0.92 + p * 0.08;
                }
            }
        }
        Text {
            text: Tr.s("Niveau sonore"); color: Theme.dim
            font.family: Theme.font; font.pixelSize: 12
        }
        Row {
            anchors.right: parent.right; spacing: 6
            Text { text: lvl.spl > 0 ? "≈ " + Math.round(lvl.spl) + " dB" : "—"; color: Theme.fg
                font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
            Text { text: lvl.word; color: lvl.spl > 0 ? lvl.zone : Theme.dim
                font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
                Behavior on color { ColorAnimation { duration: Theme.med } } }
        }
        // jauge 50 → 110 dB : zones verte, orange (80) et rouge (90)
        Item {
            id: gauge
            y: 24; width: parent.width; height: 8
            function at(db) { return width * Math.max(0, Math.min(1, (db - 50) / 60)); }
            Rectangle { width: gauge.at(80); height: parent.height; radius: 4; color: Theme.ok; opacity: 0.22 }
            Rectangle { x: gauge.at(80); width: gauge.at(90) - gauge.at(80); height: parent.height; color: Theme.warn; opacity: 0.22 }
            Rectangle { x: gauge.at(90); width: gauge.width - gauge.at(90); height: parent.height; radius: 4; color: Theme.red; opacity: 0.22 }
            Rectangle {
                width: Math.max(lvl.spl > 0 ? 8 : 0, gauge.at(lvl.spl)); height: parent.height; radius: 4
                color: lvl.zone
                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: Theme.med } }
            }
        }
        Row {
            y: 36; width: parent.width
            Text { width: gauge.at(80) - 10; text: "50"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 9 }
            Text { width: gauge.at(90) - gauge.at(80); text: "80"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 9 }
            Text { text: "90"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 9 }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.line }

    // ── sortie ──
    Text {
        text: Tr.s("Sortie").toUpperCase()
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.6
    }
    Repeater {
        model: m.outs
        Rectangle {
            id: orow
            required property var modelData
            readonly property bool sel: m.sink === modelData
            width: m.width; height: 40; radius: 10
            color: oma.containsMouse ? Theme.win2 : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Rectangle {
                x: 6; width: 28; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: orow.sel ? Theme.accent : Theme.win2
                Behavior on color { ColorAnimation { duration: Theme.fast } }
                readonly property string logo: Output.isVirtual(orow.modelData) ? Output.appIcon(orow.modelData) : ""
                Icon { anchors.centerIn: parent; size: 15; d: m.outIcon(orow.modelData); visible: parent.logo === ""
                    color: orow.sel ? (Theme.dark ? "#141824" : "#ffffff") : Theme.fg }
                // sortie d'une appli (Spotifast…) : son logo
                Image { anchors.centerIn: parent; width: 18; height: 18; visible: parent.logo !== ""
                    source: parent.logo; sourceSize: Qt.size(36, 36); smooth: true }
            }
            Text {
                x: 44; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter
                text: m.devName(orow.modelData); elide: Text.ElideRight
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 13
                font.weight: orow.sel ? Font.DemiBold : Font.Medium
            }
            MouseArea { id: oma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: Pipewire.preferredDefaultAudioSink = orow.modelData }
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.line }

    // ── bas : réglages Son ──
    Rectangle {
        width: parent.width; height: 34; radius: 10
        color: sma.containsMouse ? Theme.win2 : "transparent"
        Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Réglages Son…")
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 13 }
        MouseArea { id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: Ui.openSettings("son") }
    }
}
