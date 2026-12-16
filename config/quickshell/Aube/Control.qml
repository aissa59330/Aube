// Centre de contrôle : s'ouvre en cliquant sur l'heure (ou SUPER + N).
//   tuiles rapides, volume et luminosité, lecteur, notifications, énergie.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Scope {
    id: root
    readonly property bool open: Ui.popup === "cc"
    signal opened()

    IpcHandler {
        target: "cc"
        function toggle(): void { Ui.originX = -1; Ui.toggle("cc"); }
        // qs -c Aube ipc call cc page wifi | bt | focus | ""
        function page(name: string): void { Ui.ccPage = name; }
    }

    // ── état système ──
    property bool wifiOn: true
    property string ssid: ""
    property string profile: "balanced"
    property int bright: 100
    property real now: Date.now()

    Process {
        id: stat
        command: ["sh", "-c",
            "echo \"R:$(LC_ALL=C nmcli radio wifi)\"; " +
            "echo \"S:$(LC_ALL=C nmcli -t -f TYPE,STATE,CONNECTION dev 2>/dev/null | sed -n 's/^wifi:connected://p' | head -1)\"; " +
            "echo \"P:$(powerprofilesctl get 2>/dev/null)\"; " +
            "echo \"B:$(brightnessctl -m | cut -d, -f4 | tr -d %)\""]
        stdout: StdioCollector {
            onStreamFinished: {
                var l = text.split("\n");
                for (var i = 0; i < l.length; i++) {
                    var v = l[i].slice(2);
                    if (l[i].indexOf("R:") === 0) root.wifiOn = v.trim() === "enabled";
                    else if (l[i].indexOf("S:") === 0) root.ssid = v.trim();
                    else if (l[i].indexOf("P:") === 0 && v.trim()) root.profile = v.trim();
                    else if (l[i].indexOf("B:") === 0 && v.trim()) root.bright = parseInt(v) || 100;
                }
            }
        }
    }
    Timer { interval: 4000; repeat: true; running: root.open; onTriggered: { stat.running = true; root.now = Date.now(); } }
    Connections {
        target: Ui
        function onPopupChanged() {
            if (Ui.popup === "cc") { Ui.unread = 0; root.now = Date.now(); stat.running = true; power.ask = false; root.audioOpen = false; Ui.ccPage = ""; root.kIdx = -1; root.opened(); }
        }
    }

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: adapter ? adapter.enabled : false
    readonly property string btDev: {
        if (!adapter) return "";
        var v = adapter.devices.values;
        for (var i = 0; i < v.length; i++) if (v[i].connected) {
            var n = (v[i].name || v[i].deviceName || "").replace(/\s+(de|d')\s*\S.*$/i, "");
            // batterie de l'appareil, quand il la donne (beaucoup de casques et souris le font)
            return n + (v[i].batteryAvailable ? " · " + Math.round(v[i].battery * 100) + " %" : "");
        }
        return "";
    }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink, root.source] }
    // périphériques audio (pas les flux des applis)
    readonly property var outs: Pipewire.nodes.values.filter(function (n) { return n.audio && !n.isStream && n.isSink; })
    readonly property var ins: Pipewire.nodes.values.filter(function (n) { return n.audio && !n.isStream && !n.isSink && (n.name || "").indexOf(".monitor") < 0; })
    property bool audioOpen: false
    function devName(n) {
        var t = n.nickname || n.description || n.name || "";
        return t.replace(/ Analog Stereo| Stéréo analogique| Digital Stereo.*$/g, "").replace(/^Family 17h.*HD Audio Controller/, Tr.s("Haut-parleurs intégrés"));
    }
    readonly property var batt: UPower.displayDevice

    readonly property var profiles: ({
        "power-saver": { name: Tr.s("Économie"), next: "balanced", d: "M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.5 19 2c1 2 2 4.2 2 8 0 5.5-4.8 10-10 10zM2 21c0-3 1.9-5.4 5.1-6" },
        "balanced": { name: Tr.s("Équilibré"), next: "performance", d: "M12 3v18M5 8l7-5 7 5M5 16l7 5 7-5" },
        "performance": { name: Tr.s("Performance"), next: "power-saver", d: "M13 2L3 14h9l-1 8 10-12h-9z" }
    })
    // tuile choisie au clavier (-1 = aucune : pas de cadre tant qu'on n'a pas appuyé sur une flèche)
    property int kIdx: -1
    function tileAt(i) {
        for (var c = 0; c < tiles.children.length; c++) { var t = tiles.children[c]; if (t.chevron !== undefined && t.index === i) return t; }
        return null;
    }
    // groupes de notifications : la première (la plus récente) d'une appli est la « tête » du groupe
    property var openApps: ({})
    function groupOf(app, idx) {
        var first = -1, n = 0;
        for (var i = 0; i < Ui.history.count; i++)
            if (Ui.history.get(i).app === app) { if (first < 0) first = i; n++; }
        return { head: first === idx, count: n };
    }
    function toggleGroup(app) { var o = Object.assign({}, openApps); o[app] = !o[app]; openApps = o; }
    function ago(t) {
        var s = Math.max(0, (root.now - t) / 1000);
        if (s < 60) return Tr.s("à l'instant");
        var v = s < 3600 ? Math.floor(s / 60) + " min" : s < 86400 ? Math.floor(s / 3600) + " h" : Math.floor(s / 86400) + (Tr.en ? " d" : " j");
        return Tr.en ? v + " ago" : "il y a " + v;
    }

    // ── fenêtre ──
    PanelWindow {
        exclusionMode: ExclusionMode.Normal   // passe au-dessus des fenêtres sans les pousser
        id: win
        visible: root.open || leave.running
        anchors.top: true
        margins.top: 8
        implicitWidth: 384
        implicitHeight: (screen ? screen.height : 1080) - 60   // fixe : pas de redimensionnement pendant les animations
        mask: Region { item: card }
        color: "transparent"
        WlrLayershell.namespace: "aube-cc"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        onVisibleChanged: if (visible) appear.restart()
        Connections { target: root; function onOpenChanged() { if (!root.open) leave.restart(); } }

        Rectangle {
            id: card
            x: 6; width: 372
            height: (Ui.ccPage === "" ? col.implicitHeight : detail.implicitHeight) + 24
            radius: 20
            color: Theme.win
            border.width: 1; border.color: Theme.line
            clip: true
            focus: true
            Keys.onEscapePressed: { if (Ui.ccPage !== "") Ui.ccPage = ""; else Ui.popup = ""; }
            // clavier : flèches pour parcourir les tuiles, Entrée pour activer, Maj+Entrée (ou →, sur une tuile à flèche) pour le détail
            Keys.onPressed: e => {
                if (Ui.ccPage !== "") return;
                var k = root.kIdx;
                if (e.key === Qt.Key_Right || e.key === Qt.Key_Left || e.key === Qt.Key_Up || e.key === Qt.Key_Down || e.key === Qt.Key_Tab) {
                    if (k < 0) k = 0;
                    else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) k = Math.min(7, k + 1);
                    else if (e.key === Qt.Key_Left) k = Math.max(0, k - 1);
                    else if (e.key === Qt.Key_Down) k = Math.min(7, k + 2);
                    else k = Math.max(0, k - 2);
                    root.kIdx = k; e.accepted = true;
                } else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) && k >= 0) {
                    var t = root.tileAt(k);
                    if (t) { if ((e.modifiers & Qt.ShiftModifier) && t.chevron) t.more(); else t.clicked(); }
                    e.accepted = true;
                }
            }
            Behavior on height { NumberAnimation { duration: Theme.ms(300); easing.type: Easing.OutCubic } }

            // le panneau tombe de l'horloge
            property real sc: 1
            transform: Scale { origin.x: card.width / 2; origin.y: 0; xScale: card.sc; yScale: card.sc }
            ParallelAnimation {
                id: appear
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(220) }
                NumberAnimation { target: card; property: "y"; from: -10; to: 0; duration: Theme.ms(420); easing.type: Easing.OutCubic }
                NumberAnimation { target: card; property: "sc"; from: 0.2; to: 1; duration: Theme.ms(520); easing.type: Easing.OutBack; easing.overshoot: 1.0 }
            }
            ParallelAnimation {
                id: leave
                NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(180) }
                NumberAnimation { target: card; property: "sc"; to: 0.4; duration: Theme.ms(200); easing.type: Easing.InCubic }
            }

            Column {
                id: col
                // glisse à gauche quand une page Wi-Fi / Bluetooth s'ouvre
                x: Ui.ccPage === "" ? 12 : -width * 0.35
                opacity: Ui.ccPage === "" ? 1 : 0
                visible: opacity > 0.01
                Behavior on x { NumberAnimation { duration: Theme.ms(340); easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.ms(220) } }
                y: 12; width: parent.width - 24
                spacing: 12

                // ── en-tête : date ──
                Item {
                    width: parent.width; height: 40
                    SystemClock { id: clk; precision: SystemClock.Minutes }
                    Column {
                        x: 4; anchors.verticalCenter: parent.verticalCenter
                        Text { text: Qt.formatTime(clk.date, "hh:mm"); color: Theme.fg
                            font.family: Theme.font; font.pixelSize: 22; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                        Text { text: clk.date.toLocaleDateString(Tr.locale, "dddd d MMMM"); color: Theme.dim
                            font.family: Theme.font; font.pixelSize: 12 }
                    }
                    // batterie
                    Row {
                        visible: root.batt && root.batt.isPresent
                        anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        readonly property real pct: root.batt ? (root.batt.percentage <= 1 ? root.batt.percentage : root.batt.percentage / 100) : 0
                        readonly property bool chg: root.batt && !UPower.onBattery
                        Icon { anchors.verticalCenter: parent.verticalCenter; size: 14; visible: parent.chg; color: Theme.ok; filled: true; d: "M13 2L3 14h9l-1 8 10-12h-9z" }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Math.round(parent.pct * 100) + " %" + (parent.chg ? Tr.s(" · secteur") : "")
                            color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                    }
                }

                // ── tuiles ──
                Grid {
                    id: tiles
                    columns: 2; spacing: 8
                    function enter() { for (var i = 0; i < children.length; i++) if (children[i].enter) children[i].enter(); }
                    Connections { target: root; function onOpened() { tiles.enter(); } }

                    CcTile {
                        kbd: root.kIdx === index
                        index: 0; title: "Wi-Fi"; chevron: true
                        on: root.wifiOn && root.ssid !== ""
                        sub: !root.wifiOn ? Tr.s("Désactivé") : (root.ssid || Tr.s("Non connecté"))
                        icon: "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01"
                        onClicked: { root.wifiOn = !root.wifiOn; Quickshell.execDetached(["nmcli", "radio", "wifi", root.wifiOn ? "on" : "off"]); if (!root.wifiOn) root.ssid = ""; }
                        onMore: Ui.ccPage = "wifi"
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 1; title: Tr.s("Bluetooth"); chevron: true
                        on: root.btOn
                        // « AirPods Pro de Aïssa » → « AirPods Pro » : le propriétaire n'apporte rien ici
                        sub: !root.btOn ? Tr.s("Désactivé") : (root.btDev ? root.btDev.replace(/\s+(de|d')\s*\S.*$/i, "") : Tr.s("Activé"))
                        icon: "M7 7l10 10-5 5V2l5 5L7 17"
                        onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                        onMore: Ui.ccPage = "bt"
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 2; title: Tr.s("Ne pas déranger")
                        on: Config.s.dnd
                        sub: Config.s.dnd ? Tr.s("Activé") : Tr.s("Désactivé")
                        icon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
                        onClicked: Config.set("dnd", !Config.s.dnd)
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 3; title: Tr.s("Lumière nuit")
                        on: Config.s.nightLight
                        sub: Config.s.nightLight ? Config.s.nightTemp + " K" : Tr.s("Désactivée")
                        // soleil couchant : filtre chaud (différent du thème jour/nuit)
                        icon: "M17 18a5 5 0 0 0-10 0M12 9V3M4.2 10.2l1.4 1.4M1 18h2M21 18h2M18.4 11.6l1.4-1.4M23 22H1M15 6l-3-3-3 3"
                        onClicked: Config.set("nightLight", !Config.s.nightLight)
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 4; title: Tr.s("Thème")
                        on: Theme.dark
                        sub: (Theme.dark ? Tr.s("Nuit") : Tr.s("Jour")) + (Config.s.themeMode === "auto" ? " · auto" : Tr.s(" · manuel"))
                        // cercle mi-plein : bascule jour / nuit
                        icon: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 3v18M12 7h4.5M12 11h6.8M12 15h6.3M12 19h3.5"
                        onClicked: Quickshell.execDetached(["sh", Quickshell.env("HOME") + "/.local/bin/aube-theme", "toggle"])
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 5; title: Tr.s("Énergie")
                        readonly property var p: root.profiles[root.profile] || root.profiles["balanced"]
                        on: root.profile === "performance"
                        // on dit pourquoi on est en économie quand c'est le mode éco automatique
                        sub: Eco.active ? (Eco.forced ? Tr.s("Éco · forcé") : Tr.s("Éco auto · batterie basse")) : p.name
                        icon: p.d
                        // en mode éco auto, un clic en sort (jusqu'au prochain débranchement)
                        onClicked: { if (Eco.active) { Eco.dismiss(); return; }
                                     root.profile = p.next; Quickshell.execDetached(["powerprofilesctl", "set", p.next]); }
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 6; title: Focus.active && Focus.pause ? Tr.s("Pause") : Tr.s("Concentration"); chevron: true
                        on: Focus.active
                        sub: Focus.active ? Focus.fmt(Focus.left) + (Focus.until && !Focus.pause ? " · " + Focus.until : "")
                           : (Focus.until ? Tr.s("Jusqu'à ") + Focus.until : Focus.workMin + " min")
                        onMore: Ui.ccPage = "focus"
                        icon: Focus.active && Focus.pause ? "M17 8h1a4 4 0 0 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4zM6 2v3M10 2v3M14 2v3"
                            : "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 18a6 6 0 1 0 0-12 6 6 0 0 0 0 12zM12 14a2 2 0 1 0 0-4 2 2 0 0 0 0 4z"
                        onClicked: Focus.toggle()
                    }
                    CcTile {
                        kbd: root.kIdx === index
                        index: 7; title: Tr.s("Ancrer"); chevron: false
                        sub: Tr.s("Placer la fenêtre")
                        icon: "M3 4h8v16H3zM13 4h8v7h-8zM13 13h8v7h-8z"
                        onClicked: { Ui.popup = ""; Quickshell.execDetached(["qs", "-c", Tr.s("Aube"), "ipc", "call", "snap", "toggle"]); }
                    }
                }

                // ── contrôle du bruit des AirPods (seulement s'ils sont la sortie et le gèrent) ──
                Row {
                    id: noise
                    visible: Output.modes.length > 0
                    width: parent.width; spacing: 6
                    readonly property var info: ({
                        anc: { name: Tr.s("Réduction"), icon: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z" },
                        adaptive: { name: Tr.s("Adaptatif"), icon: "M12 3l1.8 4.6L18 9l-4.2 1.4L12 15l-1.8-4.6L6 9l4.2-1.4zM18 15l.9 2.1L21 18l-2.1.9L18 21l-.9-2.1L15 18l2.1-.9z" },
                        transparency: { name: Tr.s("Transparence"), icon: "M2 12h3M19 12h3M7 8v8M12 5v14M17 8v8" },
                        off: { name: Tr.s("Désactivé"), icon: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM5.6 5.6l12.8 12.8" }
                    })
                    Repeater {
                        model: Output.modes
                        Rectangle {
                            id: nz
                            required property string modelData
                            readonly property bool on: Output.mode === modelData
                            width: (noise.width - noise.spacing * (Output.modes.length - 1)) / Output.modes.length; height: 52; radius: 14
                            color: on ? Theme.soft : (nzma.containsMouse ? Qt.darker(Theme.card, Theme.dark ? 0.85 : 1.03) : Theme.card)
                            border.width: 1; border.color: on ? Theme.accent : Theme.line
                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                            Behavior on border.color { ColorAnimation { duration: Theme.fast } }
                            scale: nzma.pressed ? 0.95 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutBack; easing.overshoot: 2.6 } }
                            Column {
                                anchors.centerIn: parent; spacing: 4
                                Icon { anchors.horizontalCenter: parent.horizontalCenter; size: 16
                                    color: nz.on ? Theme.accent : Theme.fg; d: noise.info[nz.modelData].icon }
                                Text { anchors.horizontalCenter: parent.horizontalCenter
                                    text: noise.info[nz.modelData].name; color: nz.on ? Theme.accent : Theme.fg
                                    font.family: Theme.font; font.pixelSize: 11; font.weight: nz.on ? Font.DemiBold : Font.Medium }
                            }
                            MouseArea { id: nzma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: Output.setMode(nz.modelData) }
                        }
                    }
                }

                // ── scènes : un clic règle plusieurs choses, un second clic remet comme avant ──
                Row {
                    width: parent.width; spacing: 8
                    Repeater {
                        model: Scenes.list
                        Rectangle {
                            id: scn
                            required property var modelData
                            readonly property bool on: Scenes.active === modelData.id
                            width: (parent.width - 16) / 3; height: 46; radius: 14
                            color: on ? Theme.soft : (scma.containsMouse ? Qt.darker(Theme.card, Theme.dark ? 0.85 : 1.03) : Theme.card)
                            border.width: 1; border.color: on ? Theme.accent : Theme.line
                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                            Behavior on border.color { ColorAnimation { duration: Theme.fast } }
                            scale: scma.pressed ? 0.95 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutBack; easing.overshoot: 2.6 } }
                            Row {
                                x: 10; anchors.verticalCenter: parent.verticalCenter
                                spacing: 8
                                Icon { anchors.verticalCenter: parent.verticalCenter; size: 15
                                    color: scn.on ? Theme.accent : Theme.fg; d: scn.modelData.icon }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: scn.width - 43
                                    Text { text: scn.modelData.name; color: scn.on ? Theme.accent : Theme.fg
                                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold }
                                    // au survol : ce que la scène change ; active : comment l'annuler
                                    Text { width: parent.width; elide: Text.ElideRight
                                        text: scn.on ? (scma.containsMouse ? Tr.s("Annuler") : Tr.s("Active")) : (scma.containsMouse ? scn.modelData.sub : Tr.s("Scène"))
                                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 10 }
                                }
                            }
                            MouseArea { id: scma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: Scenes.toggle(scn.modelData.id) }
                        }
                    }
                }

                // ── curseurs ──
                Rectangle {
                    width: parent.width; height: sliders.implicitHeight + 28; radius: 16
                    color: Theme.card; border.width: 1; border.color: Theme.line
                    clip: true
                    Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                    Column {
                        id: sliders
                        x: 14; y: 14; width: parent.width - 28; spacing: 10
                        Row {
                            spacing: 12
                            readonly property bool muted: root.sink && root.sink.audio ? root.sink.audio.muted : false
                            Icon {
                                anchors.verticalCenter: parent.verticalCenter; size: 16
                                color: parent.muted ? Theme.dim : Theme.fg
                                d: parent.muted ? "M4 9h4l5-4v14l-5-4H4zM17 9l4 6M21 9l-4 6" : "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11"
                                MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor
                                    onClicked: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted }
                            }
                            SSlider {
                                width: col.width - 28 - 28 - 28
                                from: 0; to: 100; step: 1; suffix: " %"
                                value: root.sink && root.sink.audio ? (Math.round(root.sink.audio.volume * 100) || 0) : 0
                                muted: parent.muted
                                onMoved: v => { if (root.sink && root.sink.audio) { root.sink.audio.muted = false; root.sink.audio.volume = v / 100; } }
                            }
                            // choix de la sortie / de l'entrée
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24; height: 24; radius: 12
                                color: root.audioOpen ? Theme.accent : (cma.containsMouse ? Theme.win2 : "transparent")
                                Behavior on color { ColorAnimation { duration: Theme.fast } }
                                Icon { anchors.centerIn: parent; size: 14; color: root.audioOpen ? "#ffffff" : Theme.dim
                                    d: "M6 9l6 6 6-6"
                                    rotation: root.audioOpen ? 180 : 0
                                    Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } } }
                                MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: root.audioOpen = !root.audioOpen }
                            }
                        }
                        // ── liste des périphériques audio ──
                        Column {
                            id: audioList
                            width: parent.width
                            visible: root.audioOpen || opacity > 0.01
                            height: root.audioOpen ? implicitHeight : 0
                            opacity: root.audioOpen ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: Theme.med } }
                            spacing: 2
                            Repeater {
                                model: [{ t: "SORTIE", list: root.outs, cur: root.sink, sink: true },
                                        { t: Tr.s("ENTRÉE"), list: root.ins, cur: root.source, sink: false }]
                                Column {
                                    required property var modelData
                                    readonly property var grp: modelData
                                    width: audioList.width
                                    spacing: 2
                                    Text { text: grp.t; leftPadding: 2; topPadding: 4; bottomPadding: 2; color: Theme.dim
                                        font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.8 }
                                    Text { visible: grp.list.length === 0; text: Tr.s("Aucun périphérique"); leftPadding: 2; color: Theme.dim
                                        font.family: Theme.font; font.pixelSize: 12 }
                                    Repeater {
                                        model: grp.list
                                        Rectangle {
                                            required property var modelData
                                            readonly property bool sel: grp.cur === modelData
                                            width: audioList.width; height: 32; radius: 9
                                            color: sel ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14) : (dma.containsMouse ? Theme.win2 : "transparent")
                                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                                            Icon { x: 8; anchors.verticalCenter: parent.verticalCenter; size: 15
                                                color: parent.sel ? Theme.accent : Theme.dim
                                                d: grp.sink ? (/bluez/i.test(parent.modelData.name || "") || /airpods|casque|headphone|headset|buds/i.test(root.devName(parent.modelData))
                                                        ? "M3 14v-2a9 9 0 0 1 18 0v2M3 14h3v6H3zM18 14h3v6h-3z"
                                                        : "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6")
                                                    : "M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3zM19 10v2a7 7 0 0 1-14 0v-2M12 19v3" }
                                            Text { x: 32; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter
                                                text: root.devName(parent.modelData); elide: Text.ElideRight
                                                color: parent.sel ? Theme.accent : Theme.fg
                                                font.family: Theme.font; font.pixelSize: 12; font.weight: parent.sel ? Font.DemiBold : Font.Normal }
                                            Icon { visible: parent.sel; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                                size: 13; color: Theme.accent; d: "M5 12l5 5L20 7" }
                                            MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                                onClicked: { if (grp.sink) Pipewire.preferredDefaultAudioSink = parent.modelData;
                                                             else Pipewire.preferredDefaultAudioSource = parent.modelData; } }
                                        }
                                    }
                                }
                            }
                        }
                        Row {
                            spacing: 12
                            Icon { anchors.verticalCenter: parent.verticalCenter; size: 16; color: Theme.fg
                                d: "M12 3v2M12 19v2M5 5l1.5 1.5M17.5 17.5L19 19M3 12h2M19 12h2M5 19l1.5-1.5M17.5 6.5L19 5M16 12a4 4 0 1 1-8 0 4 4 0 0 1 8 0z" }
                            SSlider {
                                width: col.width - 28 - 28 - 28
                                from: 5; to: 100; step: 1; suffix: " %"
                                value: root.bright
                                onMoved: v => { root.bright = v; Quickshell.execDetached(["brightnessctl", "-q", "set", v + "%"]); }
                            }
                        }
                    }
                }

                // ── lecteur ──
                MediaCard {
                    width: parent.width
                    visible: Player.has
                }

                // ── notifications ──
                Item {
                    width: parent.width; height: 22
                    Text { x: 4; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Notifications")
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold }
                    Text {
                        visible: Ui.history.count > 0
                        anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter
                        text: Tr.s("Tout effacer")
                        color: clr.containsMouse ? Theme.accent : Theme.dim
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                        MouseArea { id: clr; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Ui.history.clear() }
                    }
                }
                Item {
                    width: parent.width
                    height: Ui.history.count === 0 ? 56 : Math.min(hist.contentHeight, 280)
                    Behavior on height { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } }
                    Column {
                        anchors.centerIn: parent
                        visible: Ui.history.count === 0
                        spacing: 4
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; size: 18; color: Theme.dim
                            d: "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.9 1.9 0 0 0 3.4 0" }
                        Text { text: Tr.s("Aucune notification"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
                    }
                    ListView {
                        id: hist
                        anchors.fill: parent
                        clip: true
                        spacing: 0                     // l'écart est dans chaque carte (les cartes repliées ne prennent aucune place)
                        model: Ui.history
                        boundsBehavior: Flickable.StopAtBounds
                        add: Transition {
                            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.ms(240) }
                            NumberAnimation { property: "x"; from: 40; to: 0; duration: Theme.ms(420); easing.type: Easing.OutBack }
                        }
                        remove: Transition {
                            NumberAnimation { property: "opacity"; to: 0; duration: Theme.ms(200) }
                            NumberAnimation { property: "x"; to: 120; duration: Theme.ms(260); easing.type: Easing.InCubic }
                        }
                        displaced: Transition {
                            SpringAnimation { property: "y"; spring: Theme.springK; damping: Theme.springSoft; epsilon: 0.3 }
                        }
                        // notifications groupées par appli : on voit la plus récente, avec « +N » pour déplier les autres
                        delegate: Item {
                            id: hn
                            required property int index
                            required property int nid
                            required property string app
                            required property string summary
                            required property string body
                            required property string img
                            required property real when
                            readonly property var grp: { Ui.history.count; return root.groupOf(hn.app, hn.index); }
                            readonly property bool head: grp.head
                            readonly property bool open: !!root.openApps[hn.app]
                            readonly property bool shown: head || open
                            width: hist.width
                            height: shown ? card.height + (head && grp.count > 1 && !open ? 11 : 6) : 0
                            visible: height > 0
                            clip: true
                            Behavior on height { NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutCubic } }
                            // carte « derrière » : montre qu'il y en a d'autres de la même appli
                            Rectangle {
                                visible: hn.head && hn.grp.count > 1 && !hn.open
                                x: 8; y: card.height - 6; width: card.width - 16; height: 11; radius: 10
                                color: Theme.card; border.width: 1; border.color: Theme.line
                            }
                        Rectangle {
                            id: card
                            width: hist.width; height: hb.implicitHeight + 20
                            radius: 12
                            color: hm.containsMouse ? Qt.darker(Theme.card, Theme.dark ? 0.85 : 1.03) : Theme.card
                            border.width: 1; border.color: Theme.line
                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                            MouseArea { id: hm; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: Ui.history.remove(hn.index) }
                            Row {
                                id: hb
                                x: 10; y: 10; width: parent.width - 20; spacing: 10
                                Image {
                                    id: hi
                                    visible: status === Image.Ready
                                    width: 28; height: 28
                                    source: hn.img
                                    sourceSize: Qt.size(56, 56)
                                    fillMode: Image.PreserveAspectCrop
                                }
                                Column {
                                    width: parent.width - (hi.visible ? 38 : 0) - 20
                                    spacing: 1
                                    Text {
                                        width: parent.width; elide: Text.ElideRight
                                        text: hn.app + "  ·  " + root.ago(hn.when)
                                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
                                    }
                                    Text {
                                        width: parent.width; elide: Text.ElideRight
                                        text: hn.summary
                                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold
                                    }
                                    Text {
                                        visible: text !== ""
                                        width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
                                        text: hn.body; textFormat: Text.StyledText
                                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                                    }
                                }
                            }
                            // croix au survol
                            Icon {
                                anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
                                size: 12; color: Theme.dim
                                opacity: hm.containsMouse && !(hn.head && hn.grp.count > 1) ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                                d: "M6 6l12 12M18 6L6 18"
                            }
                            // « +N » : déplier / replier les autres notifications de cette appli
                            Rectangle {
                                visible: hn.head && hn.grp.count > 1
                                anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8
                                height: 20; width: gT.implicitWidth + 14; radius: 10
                                color: gma.containsMouse ? Theme.accent : Theme.soft
                                Behavior on color { ColorAnimation { duration: Theme.fast } }
                                Text { id: gT; anchors.centerIn: parent
                                    text: hn.open ? Tr.s("Replier") : "+" + (hn.grp.count - 1)
                                    color: gma.containsMouse ? "#ffffff" : Theme.accent
                                    font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Bold }
                                MouseArea { id: gma; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: root.toggleGroup(hn.app) }
                            }
                        }
                        }
                    }
                }

                // ── pied : réglages, verrouiller, éteindre ──
                Item {
                    id: power
                    width: parent.width; height: ask ? 76 : 34
                    property bool ask: false
                    Behavior on height { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutCubic } }
                    clip: true
                    Row {
                        anchors.right: parent.right
                        spacing: 6
                        Repeater {
                            model: [
                                { d: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z", tip: Tr.s("Réglages"), a: 0 },
                                { d: "M6 11h12v10H6zM8 11V7a4 4 0 1 1 8 0v4", tip: Tr.s("Verrouiller"), a: 1 },
                                { d: "M12 2v10M18.4 6.6a9 9 0 1 1-12.8 0", tip: Tr.s("Éteindre…"), a: 2 }
                            ]
                            Rectangle {
                                required property var modelData
                                width: 34; height: 34; radius: 17
                                color: modelData.a === 2 && power.ask ? Theme.soft : (fm.containsMouse ? Theme.hover : "transparent")
                                Behavior on color { ColorAnimation { duration: Theme.fast } }
                                scale: fm.pressed ? 0.85 : 1
                                Behavior on scale { NumberAnimation { duration: Theme.ms(220); easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
                                Icon { anchors.centerIn: parent; size: 15; color: parent.modelData.a === 2 && power.ask ? Theme.accent : Theme.fg; d: parent.modelData.d
                                    rotation: fm.containsMouse && parent.modelData.a === 0 ? 60 : 0
                                    Behavior on rotation { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } } }
                                MouseArea {
                                    id: fm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        var a = parent.modelData.a;
                                        if (a === 0) Ui.openSettings("");
                                        else if (a === 1) { Ui.popup = ""; Quickshell.execDetached(["loginctl", "lock-session"]); }
                                        else power.ask = !power.ask;
                                    }
                                }
                            }
                        }
                    }
                    Row {
                        y: 42; anchors.right: parent.right
                        spacing: 6
                        opacity: power.ask ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Theme.ms(200) } }
                        SButton { text: Tr.s("Veille"); icon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
                            onClicked: { Ui.popup = ""; Quickshell.execDetached(["systemctl", "suspend"]); } }
                        SButton { text: Tr.s("Redémarrer"); icon: "M20 11a8 8 0 1 0-2.3 5.7M20 5v6h-6"
                            onClicked: Quickshell.execDetached(["systemctl", "reboot"]) }
                        SButton { text: Tr.s("Éteindre"); danger: true; primary: true; icon: "M12 2v10M18.4 6.6a9 9 0 1 1-12.8 0"
                            onClicked: Quickshell.execDetached(["systemctl", "poweroff"]) }
                    }
                    Text {
                        x: 4; y: 9
                        text: power.ask ? Tr.s("Que voulez-vous faire ?") : Config.userName
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                    }
                }
            }
            // ── page Wi-Fi / Bluetooth : arrive de la droite, « ‹ » pour revenir ──
            Column {
                id: detail
                property string page: "wifi"
                Connections { target: Ui; function onCcPageChanged() { if (Ui.ccPage !== "") detail.page = Ui.ccPage; } }
                x: Ui.ccPage !== "" ? 12 : card.width * 0.6
                opacity: Ui.ccPage !== "" ? 1 : 0
                visible: opacity > 0.01
                Behavior on x { NumberAnimation { duration: Theme.ms(340); easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.ms(220) } }
                y: 12; width: parent.width - 24
                spacing: 6
                Rectangle {
                    width: back.implicitWidth + 24; height: 28; radius: 14
                    color: bma.containsMouse ? Theme.win2 : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Row {
                        id: back
                        anchors.centerIn: parent; spacing: 6
                        Icon { anchors.verticalCenter: parent.verticalCenter; size: 14; color: Theme.dim; d: "M15 18l-6-6 6-6" }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Centre de contrôle"); color: Theme.dim
                            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium }
                    }
                    MouseArea { id: bma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.ccPage = "" }
                }
                WifiList { width: parent.width; visible: detail.page === "wifi" }
                BtList { width: parent.width; visible: detail.page === "bt" }
                FocusPanel { width: parent.width; visible: detail.page === "focus" }
            }
        }
    }
}
