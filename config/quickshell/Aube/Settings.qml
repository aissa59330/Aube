// Fenêtre Réglages du thème Aube (clic sur le logo Arch, ou SUPER+I).
//   qs -c Aube ipc call settings toggle | open <page>
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import "settings-index.js" as SIdx

Scope {
    id: root
    readonly property var s: Config.s

    readonly property var ic: ({
        apparence: "M12 3a9 9 0 1 0 0 18c1 0 1.6-.7 1.6-1.5 0-.4-.2-.8-.4-1.1-.3-.3-.4-.6-.4-1 0-.8.7-1.5 1.5-1.5H16a5 5 0 0 0 5-5c0-4.4-4-7.9-9-7.9zM7.5 11.5h.01M9.5 7.5h.01M14.5 7.5h.01M17 11h.01",
        fenetres: "M4 4h16a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM3 9h18M12 9v11",
        barre: "M4 4h16a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM7 6.5h.01M3 14h18M3 19h12",
        son: "M4 9h4l5-4v14l-5-4H4zM17 9a4 4 0 0 1 0 6M19.5 6.5a8 8 0 0 1 0 11",
        ecran: "M4 4h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM8 20h8M12 16v4",
        reseau: "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01",
        clavier: "M4 6h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1zM7 10h.01M11 10h.01M15 10h.01M17 10h.01M7 14h10",
        energie: "M13 2L4 14h7l-1 8 9-12h-7z",
        apropos: "M2 12a10 10 0 1 0 20 0a10 10 0 1 0-20 0M12 16v-5M12 8h.01",
        taches: "M3 12h4l3-8 4 16 3-8h4",
        bt: "M7 7l10 10-5 5V2l5 5L7 17",
        animations: "M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 15l.7 1.8 1.8.7-1.8.7L19 20l-.7-1.8-1.8-.7 1.8-.7z",
        verrouillage: "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4M12 15v2",
        font: "M4 20l6-16h1l6 16M6.5 14h8M17 20h4",
        moon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
        sun: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
        mic: "M12 3a3 3 0 0 1 3 3v6a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5 11a7 7 0 0 0 14 0M12 18v3",
        bell: "M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.9 1.9 0 0 0 3.4 0",
        lock: "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4",
        out: "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9",
        restart: "M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5",
        power: "M12 2v10M18.4 6.6a9 9 0 1 1-12.8 0",
        sleep: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
        folder: "M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z",
        check: "M5 12l5 5 9-10",
        chevron: "M9 6l6 6-6 6",
        mouse: "M12 3a6 6 0 0 1 6 6v6a6 6 0 0 1-12 0V9a6 6 0 0 1 6-6zM12 7v4",
        arch: "M12 2c-.9 2.2-1.5 3.6-2.4 5.6.6.6 1.3 1.3 2.4 2.1-1.2-.5-2-1-2.6-1.5C8.2 10.9 6.4 14.4 3 20.5c2.6-1.5 4.6-2.4 6.5-2.8-.1-.4-.1-.8-.1-1.2 0-2.1 1.2-3.8 2.6-3.7 1.4.1 2.5 2 2.5 4.1 0 .4-.1.7-.1 1 1.8.5 3.8 1.3 6.4 2.6-.5-1-1-1.8-1.4-2.6-.8-.6-1.6-1.4-3.2-2.2 1.1.3 1.9.6 2.5 1C16.6 11.5 15.5 8 12 2z"
    })

    readonly property var pages: [
        { id: "apparence", name: Tr.s("Apparence"),          sub: Tr.s("Mode jour / nuit, couleur d'accent et fond d'écran"), tint: "#c46fb0" },
        { id: "fenetres",  name: Tr.s("Fenêtres"),           sub: Tr.s("Espacements, coins, bordure et effets"),                tint: "#5b6ee1" },
        { id: "animations", name: Tr.s("Animations"),        sub: Tr.s("Vitesse et style des transitions"),                     tint: "#7a5be1" },
        { id: "barre",     name: Tr.s("Barre et notifications"), sub: Tr.s("Ce qu'affiche la barre du haut"),                 tint: "#1f8a9e" },
        { id: "son",       name: Tr.s("Son"),                sub: Tr.s("Sorties, entrées et volume"),                           tint: "#d9545b" },
        { id: "ecran",     name: Tr.s("Écran"),              sub: Tr.s("Luminosité, veilleuse et affichage"),                   tint: "#d08a2e" },
        { id: "verrouillage", name: Tr.s("Verrouillage"),    sub: Tr.s("Écran de verrouillage et mise en veille"),              tint: "#c4508a" },
        { id: "reseau",    name: Tr.s("Wi-Fi et Bluetooth"), sub: Tr.s("Connexions sans fil"),                                  tint: "#3b82d6" },
        { id: "clavier",   name: Tr.s("Clavier et souris"),  sub: Tr.s("Disposition, pavé tactile et pointeur"),                tint: "#4b5263" },
        { id: "energie",   name: Tr.s("Batterie et énergie"), sub: Tr.s("Autonomie, profil et extinction"),                     tint: "#2f9e6b" },
        { id: "taches",    name: Tr.s("Gestionnaire des tâches"), sub: Tr.s("Processeur, mémoire et applis en cours"),           tint: "#e07a3f" },
        { id: "apropos",   name: Tr.s("À propos"),           sub: Tr.s("Cet ordinateur"),                                       tint: "#7b8091" }
    ]
    // ── recherche ──
    property string query: ""
    property int sel: 0
    readonly property bool searching: query.trim() !== ""
    readonly property var results: searching ? SIdx.search(query, Tr.s) : []
    function pageName(id) { for (var i = 0; i < pages.length; i++) if (pages[i].id === id) return pages[i].name; return ""; }
    // ouvre la page de l'option, puis la fait clignoter et défiler jusqu'à elle
    function go(i) {
        var r = results[i];
        if (!r) return;
        Ui.page = r.p;
        Ui.flash = Tr.s(r.t);
        sq.text = "";
        keys.forceActiveFocus();
        flashLater.restart();
    }
    Timer { id: flashLater; interval: 120; onTriggered: Ui.flashSeq++ }
    readonly property int pageIdx: { for (var i = 0; i < pages.length; i++) if (pages[i].id === Ui.page) return i; return 0; }
    readonly property var pageInfo: { for (var i = 0; i < pages.length; i++) if (pages[i].id === Ui.page) return pages[i]; return pages[0]; }

    // ── données système ──
    property var info: ({})
    property var walls: []
    property int brightness: 100
    property string profile: "balanced"
    property var monitors: []
    property var net: ({ wifi: false, ssid: "", ip: "", wired: "" })
    readonly property string home: Quickshell.env("HOME")

    function refresh() {
        wallProc.running = true; brightProc.running = true; profProc.running = true;
        monProc.running = true; netProc.running = true; Display.refresh();
        if (!root.info.host) sysProc.running = true;
        upProc.running = true;
    }

    Process {
        id: wallProc
        command: ["sh", "-c", "find \"$HOME/Pictures/Wallpapers\" -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \\) ! -name 'mountains-*' | sort"]
        stdout: StdioCollector { onStreamFinished: root.walls = text.split("\n").filter(function (l) { return l.length > 0; }) }
    }
    Process {
        id: brightProc
        command: ["brightnessctl", "-d", "amdgpu_bl1", "-m"]
        stdout: StdioCollector { onStreamFinished: { var p = text.split(","); if (p.length > 3) root.brightness = parseInt(p[3]); } }
    }
    Process {
        id: profProc
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector { onStreamFinished: root.profile = text.trim() }
    }
    Process {
        id: monProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { onStreamFinished: { try { root.monitors = JSON.parse(text); } catch (e) {} } }
    }
    Process {
        id: netProc
        command: ["sh", "-c", "nmcli radio wifi; nmcli -t -f TYPE,STATE,CONNECTION dev | grep ':connected:' ; echo IP=$(ip -4 -o addr show scope global | awk '{print $4}' | head -1)"]
        stdout: StdioCollector {
            onStreamFinished: {
                var n = { wifi: false, ssid: "", ip: "", wired: "" }, lines = text.split("\n");
                n.wifi = lines[0].trim() === "enabled";
                for (var i = 1; i < lines.length; i++) {
                    var l = lines[i];
                    if (l.indexOf("IP=") === 0) n.ip = l.slice(3).split("/")[0];
                    else if (l.indexOf("wifi:connected:") === 0) n.ssid = l.slice(15).replace(/\\:/g, ":");
                    else if (l.indexOf("ethernet:connected:") === 0) n.wired = l.slice(19);
                }
                root.net = n;
            }
        }
    }
    Process {
        id: upProc
        command: ["sh", "-c", "uptime -p | sed 's/^up //'"]
        stdout: StdioCollector { onStreamFinished: { var i = Object.assign({}, root.info); i.uptime = text.trim()
            .replace(/weeks?/, "sem.").replace(/days?/, "j").replace(/hours?/, "h").replace(/minutes?/, "min"); root.info = i; } }
    }
    Process {
        id: sysProc
        command: ["sh", "-c", [
            "echo host=$(cat /etc/hostname 2>/dev/null || hostname)",
            "echo user=$USER",
            "echo os=$(. /etc/os-release; echo $PRETTY_NAME)",
            "echo kernel=$(uname -r)",
            "echo cpu=$(grep -m1 'model name' /proc/cpuinfo | sed 's/.*: //;s/ with .*//')",
            "echo cores=$(nproc)",
            "echo gpu=$(lspci 2>/dev/null | grep -Ei 'vga|3d|display' | head -1 | sed 's/.*: //;s/ (rev.*//')",
            "echo ram=$(free -b | awk '/Mem:/{printf \"%.1f Go (%.1f utilisés)\", $2/1073741824, $3/1073741824}')",
            "echo disk=$(df -B1 / | awk 'NR==2{printf \"%.0f Go libres sur %.0f Go\", $4/1e9, $2/1e9}')",
            "echo diskpct=$(df / | awk 'NR==2{print $5}' | tr -d %)",
            "echo hypr=$(hyprctl version -j | jq -r .tag)",
            "echo qs=$(qs --version | awk '{print $2}')",
            "echo model=$(cat /sys/class/dmi/id/product_version 2>/dev/null | grep -v -i default; cat /sys/class/dmi/id/sys_vendor 2>/dev/null | head -c 0)",
            "echo vendor=$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null)",
            "echo pkgs=$(pacman -Qq 2>/dev/null | wc -l)"
        ].join("; ")]
        stdout: StdioCollector {
            onStreamFinished: {
                var i = Object.assign({}, root.info);
                text.split("\n").forEach(function (l) { var k = l.indexOf("="); if (k > 0) i[l.slice(0, k)] = l.slice(k + 1).trim(); });
                root.info = i;
            }
        }
    }

    Component.onCompleted: sysProc.running = true

    IpcHandler {
        target: "settings"
        function toggle(): void { Ui.toggleSettings(); }
        function open(page: string): void { Ui.openSettings(page); }
        function close(): void { Ui.settings = false; }
        // qs -c Aube ipc call settings search veille  →  ouvre les Réglages avec cette recherche
        function search(q: string): void { Ui.openSettings(""); sq.text = q; sq.forceActiveFocus(); }
        // qs -c Aube ipc call settings find veille  →  va directement à la première option trouvée
        function find(q: string): void { Ui.openSettings(""); sq.text = q; root.go(0); }
    }

    Connections {
        target: Ui
        function onSettingsChanged() { if (Ui.settings) root.refresh(); }
    }

    PanelWindow {
        id: win
        // la fenêtre reste affichée jusqu'à la fin de l'animation de sortie. Avant : « visible: … || anim.running »
        // la cachait une image (l'animation ne tournait pas encore) puis la remontrait : clignotement
        readonly property bool wantShown: Ui.settings
        property bool stayMapped: false
        onWantShownChanged: if (wantShown) stayMapped = true; else unmapLater.restart()
        visible: wantShown || stayMapped
        Timer { id: unmapLater; interval: 40; onTriggered: if (!win.wantShown && !fadeOut.running) win.stayMapped = false }
        Connections { target: fadeOut; function onRunningChanged() { if (!fadeOut.running && !win.wantShown) win.stayMapped = false; } }
        screen: {
            var fm = Hyprland.focusedMonitor, sc = Quickshell.screens;
            for (var i = 0; i < sc.length; i++) if (fm && sc[i].name === fm.name) return sc[i];
            return sc[0];
        }
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "aube-settings"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: Ui.settings ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            id: dim
            anchors.fill: parent
            color: Theme.dark ? Qt.rgba(0, 0, 0, 0.38) : Qt.rgba(0.1, 0.12, 0.2, 0.18)
            opacity: Ui.settings ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.ms(220) } }
            MouseArea { anchors.fill: parent; onClicked: Ui.settings = false }
        }

        Connections {
            target: Ui
            function onSettingsChanged() { if (Ui.settings) { fadeIn.restart(); keys.forceActiveFocus(); } else { fadeOut.restart(); sq.text = ""; } }
        }

        Rectangle {
            id: card
            width: Math.min(980, win.width - 80)
            height: Math.min(660, win.height - 100)
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 12
            radius: 18
            color: Theme.win
            border.width: 1
            border.color: Theme.line
            clip: true
            MouseArea { anchors.fill: parent }

            ParallelAnimation {
                id: fadeIn
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200); easing.type: Easing.OutCubic }
                NumberAnimation { target: card; property: "scale"; from: 0.94; to: 1; duration: Theme.ms(380); easing.type: Easing.OutBack; easing.overshoot: 1.1 }
            }
            ParallelAnimation {
                id: fadeOut
                NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(150) }
                NumberAnimation { target: card; property: "scale"; to: 0.96; duration: Theme.ms(150); easing.type: Easing.InCubic }
            }

            Item {
                id: keys
                focus: true
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) { Ui.settings = false; e.accepted = true; }
                    // Ctrl+F, ou simplement taper une lettre : on cherche une option
                    else if (e.key === Qt.Key_F && (e.modifiers & Qt.ControlModifier)) { sq.forceActiveFocus(); sq.selectAll(); e.accepted = true; }
                    else if (e.text.length === 1 && e.text.trim() !== "" && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier))) {
                        sq.forceActiveFocus(); sq.text = e.text; sq.cursorPosition = 1; e.accepted = true;
                    }
                    else if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) {
                        var i = 0; for (var k = 0; k < root.pages.length; k++) if (root.pages[k].id === Ui.page) i = k;
                        i = (i + (e.key === Qt.Key_Down ? 1 : root.pages.length - 1)) % root.pages.length;
                        Ui.page = root.pages[i].id; e.accepted = true;
                    }
                }
            }

            // ── barre latérale ──
            Rectangle {
                id: side
                width: 244
                anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
                color: Theme.win2
                Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Theme.line }

                Rectangle {
                    id: hl
                    x: 14; width: parent.width - 28; height: 36; radius: 9
                    y: 18 + 76 + 46 + root.pageIdx * 38     // 46 = champ de recherche
                    visible: !root.searching
                    color: Theme.dark ? "#262c3f" : "#ffffff"
                    border.width: Theme.dark ? 0 : 1
                    border.color: Theme.line
                    Behavior on y { NumberAnimation { duration: Theme.ms(320); easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
                    Rectangle { x: 0; width: 3; height: 16; radius: 1.5; anchors.verticalCenter: parent.verticalCenter; color: Theme.accent }
                }
                Column {
                    x: 14; y: 18
                    width: parent.width - 28
                    spacing: 2

                    // profil
                    Item {
                        width: parent.width; height: 62
                        Rectangle {
                            id: avatar
                            width: 42; height: 42; radius: 21
                            anchors.verticalCenter: parent.verticalCenter
                            x: 4
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: Theme.accent }
                                GradientStop { position: 1; color: Theme.accent2 }
                            }
                            Text {
                                anchors.centerIn: parent
                                text: (Config.userName || "?").charAt(0).toUpperCase()
                                color: "#ffffff"
                                font.family: Theme.font; font.pixelSize: 18; font.weight: Font.Bold
                            }
                        }
                        Column {
                            anchors.left: avatar.right; anchors.leftMargin: 12
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text { width: parent.width; elide: Text.ElideRight; text: Config.userName; color: Theme.fg
                                font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold }
                            Text { width: parent.width; elide: Text.ElideRight; text: (root.info.host || "") + Tr.s(" · Arch Linux"); color: Theme.dim
                                font.family: Theme.font; font.pixelSize: 12 }
                        }
                    }
                    Item { width: 1; height: 10 }

                    // ── recherche ──
                    Rectangle {
                        width: parent.width; height: 36; radius: 10
                        color: Theme.dark ? "#10131d" : "#ffffff"
                        border.width: 1; border.color: sq.activeFocus ? Theme.accent : Theme.line
                        Behavior on border.color { ColorAnimation { duration: Theme.fast } }
                        Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; size: 14; color: Theme.dim
                            d: "M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M21 21l-5-5" }
                        TextInput {
                            id: sq
                            x: 33; width: parent.width - 60
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.fg; selectionColor: Theme.accent
                            font.family: Theme.font; font.pixelSize: 13
                            clip: true
                            onTextChanged: { root.query = text; root.sel = 0; }
                            Text { visible: !sq.text; text: Tr.s("Rechercher un réglage"); color: Theme.dim; font: sq.font }
                            Keys.onPressed: e => {
                                if (e.key === Qt.Key_Escape) { if (sq.text) sq.text = ""; else keys.forceActiveFocus(); e.accepted = true; }
                                else if (e.key === Qt.Key_Down) { root.sel = Math.min(root.results.length - 1, root.sel + 1); e.accepted = true; }
                                else if (e.key === Qt.Key_Up) { root.sel = Math.max(0, root.sel - 1); e.accepted = true; }
                                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { root.go(root.sel); e.accepted = true; }
                            }
                        }
                        Text { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                            visible: !sq.text && !sq.activeFocus; text: Tr.s("Ctrl F"); color: Theme.dim; opacity: 0.7
                            font.family: Theme.font; font.pixelSize: 10; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onPressed: m => { sq.forceActiveFocus(); m.accepted = false; } }
                    }
                    Item { width: 1; height: 6 }

                    // résultats : à la place de la liste des pages pendant la recherche
                    Repeater {
                        model: root.searching ? root.results : []
                        Rectangle {
                            required property var modelData
                            required property int index
                            readonly property bool cur: index === root.sel
                            width: parent.width; height: 44; radius: 9
                            color: cur ? (Theme.dark ? "#262c3f" : "#ffffff") : (rma.containsMouse ? Theme.hover : "transparent")
                            border.width: cur && !Theme.dark ? 1 : 0; border.color: Theme.line
                            Column {
                                x: 12; width: parent.width - 24
                                anchors.verticalCenter: parent.verticalCenter
                                Text { width: parent.width; elide: Text.ElideRight; text: Tr.s(modelData.t); color: Theme.fg
                                    font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Medium }
                                Text { width: parent.width; elide: Text.ElideRight; text: root.pageName(modelData.p); color: Theme.dim
                                    font.family: Theme.font; font.pixelSize: 11 }
                            }
                            MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onEntered: root.sel = index; onClicked: root.go(index) }
                        }
                    }
                    Text {
                        visible: root.searching && root.results.length === 0
                        width: parent.width; topPadding: 10; horizontalAlignment: Text.AlignHCenter
                        text: Tr.s("Aucun réglage ne correspond"); color: Theme.dim
                        font.family: Theme.font; font.pixelSize: 12
                    }

                    Repeater {
                        model: root.searching ? [] : root.pages
                        Rectangle {
                            required property var modelData
                            readonly property bool cur: Ui.page === modelData.id
                            width: parent.width; height: 36; radius: 9
                            color: !cur && sma.containsMouse ? Theme.hover : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }
                            // icônes sobres : seule la page ouverte prend la couleur d'accent
                            Rectangle {
                                id: tile
                                x: 8; width: 24; height: 24; radius: 7
                                anchors.verticalCenter: parent.verticalCenter
                                color: parent.cur ? Theme.accent : (Theme.dark ? "#262c3f" : "#e6e4df")
                                Behavior on color { ColorAnimation { duration: Theme.fast } }
                                scale: parent.cur ? 1.08 : 1
                                Behavior on scale { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 3 } }
                                Icon { anchors.centerIn: parent; size: 13; color: parent.parent.cur ? "#ffffff" : Theme.fg; d: root.ic[parent.parent.modelData.id] }
                            }
                            Text {
                                anchors.left: tile.right; anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: parent.modelData.name
                                color: Theme.fg
                                font.family: Theme.font; font.pixelSize: 13
                                font.weight: parent.cur ? Font.DemiBold : Font.Medium
                            }
                            MouseArea { id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: Ui.page = parent.modelData.id }
                        }
                    }
                }

                Text {
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 16
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Tr.s("Échap pour fermer · ↑ ↓ pour naviguer")
                    color: Theme.dim; opacity: 0.8
                    font.family: Theme.font; font.pixelSize: 11
                }
            }

            // ── contenu ──
            Item {
                anchors { top: parent.top; bottom: parent.bottom; left: side.right; right: parent.right }

                Item {
                    id: head
                    width: parent.width; height: 78
                    Column {
                        x: 32; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 4
                        spacing: 3
                        Text { id: pt; text: root.pageInfo.name; color: Theme.fg
                        onTextChanged: { titleIn.restart(); titleSlide.restart(); }
                        NumberAnimation on opacity { id: titleIn; from: 0; to: 1; duration: Theme.ms(300); running: false }
                        transform: Translate { id: titleTr }
                        NumberAnimation { id: titleSlide; target: titleTr; property: "x"; from: -12; to: 0; duration: Theme.ms(420); easing.type: Easing.OutCubic }
                            font.family: Theme.font; font.pixelSize: 22; font.weight: Font.Bold; font.letterSpacing: -0.3 }
                        Text { text: root.pageInfo.sub; color: Theme.dim; font.family: Theme.font; font.pixelSize: 13 }
                    }
                    Rectangle {
                        anchors.right: parent.right; anchors.rightMargin: 18; y: 18
                        width: 28; height: 28; radius: 14
                        color: xma.containsMouse ? Theme.hover : "transparent"
                        Icon { anchors.centerIn: parent; size: 13; color: Theme.dim; d: "M6 6l12 12M18 6L6 18" }
                        MouseArea { id: xma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.settings = false }
                    }
                }

                Flickable {
                    id: flick
                    anchors { top: head.bottom; bottom: parent.bottom; left: parent.left; right: parent.right }
                    contentHeight: loader.height + 40
                    // une option trouvée par la recherche : on la fait remonter en haut de la vue
                    Connections {
                        target: Ui
                        function onScrollTo(item) {
                            if (!item) return;
                            var p = item.mapToItem(flick.contentItem, 0, 0);
                            flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, p.y - 40));
                        }
                    }
                    Behavior on contentY { NumberAnimation { duration: Theme.ms(380); easing.type: Easing.OutCubic } }
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Loader {
                        id: loader
                        x: 32; y: 6
                        width: flick.width - 64
                        sourceComponent: {
                            switch (Ui.page) {
                            case "fenetres": return pFen;
                            case "animations": return pAnim;
                            case "verrouillage": return pLock;
                            case "barre": return pBarre;
                            case "son": return pSon;
                            case "ecran": return pEcran;
                            case "reseau": return pReseau;
                            case "clavier": return pClavier;
                            case "energie": return pEnergie;
                            case "apropos": return pApropos;
                            case "taches": return pTaches;
                            default: return pApparence;
                            }
                        }
                        // la page arrive du bas ou du haut selon le sens de navigation
                        property int prevIdx: 0
                        property int dir: 1
                        onLoaded: { dir = root.pageIdx >= prevIdx ? 1 : -1; prevIdx = root.pageIdx; flick.contentY = 0; pageIn.restart(); }
                        ParallelAnimation {
                            id: pageIn
                            NumberAnimation { target: loader; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200); easing.type: Easing.OutCubic }
                            NumberAnimation { target: loader; property: "y"; from: 6 + loader.dir * 34; to: 6; duration: Theme.ms(460); easing.type: Easing.OutCubic }
                        }
                    }
                    // barre de défilement discrète
                    Rectangle {
                        visible: flick.contentHeight > flick.height
                        parent: flick
                        anchors.right: parent.right; anchors.rightMargin: 4
                        width: 4; radius: 2
                        y: flick.visibleArea.yPosition * flick.height
                        height: flick.visibleArea.heightRatio * flick.height
                        color: Theme.dim
                        opacity: flick.moving ? 0.5 : 0.15
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                    }
                }
            }
        }
    }

    // ═════════════════════════ PAGES ═════════════════════════

    // ── Apparence ──
    Component {
        id: pApparence
        Column {
            spacing: 24

            SCard {
                title: Tr.s("Mode")
                note: s.themeMode === "auto" ? Tr.s("Le bureau passe en mode nuit à 19 h et revient en mode jour à 8 h.") : Tr.s("Le mode reste fixe. SUPER+MAJ+T bascule aussi entre jour et nuit.")
                Item {
                    width: parent.width; height: 150
                    Row {
                        anchors.centerIn: parent
                        spacing: 18
                        Repeater {
                            model: [{ v: "auto", l: Tr.s("Automatique") }, { v: "jour", l: Tr.s("Jour") }, { v: "nuit", l: Tr.s("Nuit") }]
                            Column {
                                required property var modelData
                                readonly property bool cur: s.themeMode === modelData.v
                                spacing: 8
                                Rectangle {
                                    width: 156; height: 98; radius: 12
                                    color: "transparent"
                                    border.width: parent.cur ? 2 : 1
                                    border.color: parent.cur ? Theme.accent : Theme.line
                                    Item {
                                        anchors.fill: parent; anchors.margins: 4
                                        RoundImg { anchors.fill: parent; radius: 8; thumb: 320
                                            source: "file://" + root.home + "/Pictures/Wallpapers/mountains-" + (modelData.v === "nuit" ? "nuit" : "jour") + ".png" }
                                        Item {
                                            visible: modelData.v === "auto"
                                            anchors.right: parent.right; width: parent.width / 2; height: parent.height
                                            clip: true
                                            RoundImg { anchors.right: parent.right; width: parent.width * 2; height: parent.height; radius: 8; thumb: 320
                                                source: "file://" + root.home + "/Pictures/Wallpapers/mountains-nuit.png" }
                                        }
                                        // mini barre + mini fenêtre
                                        Rectangle { x: 6; y: 5; width: parent.width - 12; height: 7; radius: 3.5
                                            color: modelData.v === "nuit" ? Qt.rgba(0.06, 0.07, 0.12, 0.7) : Qt.rgba(1, 1, 1, 0.7) }
                                        Rectangle { x: 14; y: 20; width: parent.width - 28; height: parent.height - 30; radius: 5
                                            color: modelData.v === "nuit" ? "#141824" : "#fbfaf8"
                                            border.width: 1; border.color: Theme.accent
                                            Column { x: 8; y: 8; spacing: 4
                                                Rectangle { width: 46; height: 4; radius: 2; color: modelData.v === "nuit" ? "#dfe3f0" : "#1f2433"; opacity: 0.8 }
                                                Rectangle { width: 70; height: 4; radius: 2; color: modelData.v === "nuit" ? "#7f86a0" : "#7b8091"; opacity: 0.6 }
                                                Rectangle { width: 56; height: 4; radius: 2; color: modelData.v === "nuit" ? "#7f86a0" : "#7b8091"; opacity: 0.6 } } }
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("themeMode", modelData.v) }
                                }
                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    spacing: 5
                                    Icon { anchors.verticalCenter: parent.verticalCenter; size: 12; color: parent.parent.cur ? Theme.accent : Theme.dim
                                        d: modelData.v === "nuit" ? root.ic.moon : (modelData.v === "jour" ? root.ic.sun : root.ic.restart) }
                                    Text { text: modelData.l; color: parent.parent.cur ? Theme.fg : Theme.dim
                                        font.family: Theme.font; font.pixelSize: 13; font.weight: parent.parent.cur ? Font.DemiBold : Font.Medium }
                                }
                            }
                        }
                    }
                }
            }

            SCard {
                title: Tr.s("Langue")
                SRow { title: Tr.s("Langue de l'interface"); sub: Tr.s("Celle du système par défaut")
                    SSeg { itemWidth: 76; current: s.lang || "auto"; onPicked: v => Config.set("lang", v)
                        options: [{ label: "Auto", value: "auto" }, { label: "Français", value: "fr" }, { label: "English", value: "en" }] } }
            }
            SCard {
                title: Tr.s("Couleur d'accent")
                note: Tr.s("Utilisée par la barre, la bordure de la fenêtre active, les interrupteurs et les menus.")
                Item {
                    width: parent.width; height: 92
                    Row {
                        anchors.centerIn: parent
                        spacing: 22
                        Repeater {
                            model: Config.accents
                            Column {
                                required property var modelData
                                readonly property bool cur: s.accent === modelData.id
                                spacing: 7
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 34; height: 34; radius: 17
                                    color: "transparent"
                                    border.width: parent.cur ? 2 : 0
                                    border.color: Theme.dark ? modelData.night : modelData.day
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 26; height: 26; radius: 13
                                        gradient: Gradient {
                                            GradientStop { position: 0; color: Theme.dark ? modelData.night : modelData.day }
                                            GradientStop { position: 1; color: Theme.dark ? modelData.night2 : modelData.day2 }
                                        }
                                        scale: am.containsMouse ? 1.08 : 1
                                        Behavior on scale { NumberAnimation { duration: 120 } }
                                        Icon { anchors.centerIn: parent; visible: parent.parent.parent.cur; size: 13; color: "#ffffff"; d: root.ic.check }
                                    }
                                    MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: Config.set("accent", modelData.id) }
                                }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: Tr.s(modelData.name)
                                    color: parent.cur ? Theme.fg : Theme.dim
                                    font.family: Theme.font; font.pixelSize: 12; font.weight: parent.cur ? Font.DemiBold : Font.Normal }
                            }
                        }
                    }
                }
            }

            SCard {
                title: Tr.s("Police")
                Item {
                    width: parent.width; height: 104
                    Row {
                        anchors.centerIn: parent; spacing: 14
                        Repeater {
                            model: [{ f: Tr.s("Inter"), l: Tr.s("Inter") }, { f: Tr.s("Noto Sans"), l: Tr.s("Noto Sans") }, { f: Tr.s("JetBrains Mono"), l: Tr.s("JetBrains Mono") }]
                            Rectangle {
                                required property var modelData
                                readonly property bool cur: s.font === modelData.f
                                width: 168; height: 78; radius: 11
                                color: cur ? Theme.soft : (fm.containsMouse ? Theme.hover : "transparent")
                                border.width: cur ? 2 : 1; border.color: cur ? Theme.accent : Theme.line
                                Behavior on color { ColorAnimation { duration: Theme.ms(150) } }
                                Column { anchors.centerIn: parent; spacing: 4
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Aa 09:41"; color: Theme.fg
                                        font.family: modelData.f; font.pixelSize: 22; font.weight: Font.DemiBold }
                                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.l; color: Theme.dim
                                        font.family: modelData.f; font.pixelSize: 11 } }
                                MouseArea { id: fm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: Config.set("font", modelData.f) }
                            }
                        }
                    }
                }
            }

            SCard {
                title: Tr.s("Fond d'écran")
                note: Tr.s("Ajoutez vos images (PNG, JPG, WebP) dans le dossier Images › Wallpapers pour les voir ici.")
                Item {
                    id: wg
                    width: parent.width
                    height: grid.height + 32
                    readonly property int cols: 3
                    readonly property real tw: (width - 32 - (cols - 1) * 14) / cols
                    Flow {
                        id: grid
                        x: 16; y: 16
                        width: parent.width - 32
                        spacing: 14
                        Repeater {
                            model: [""].concat(root.walls)
                            Column {
                                required property var modelData
                                readonly property bool cur: s.wallpaper === modelData
                                spacing: 6
                                Rectangle {
                                    width: wg.tw; height: wg.tw * 9 / 16 + 8; radius: 11
                                    color: "transparent"
                                    border.width: parent.cur ? 2 : (wm.containsMouse ? 1 : 0)
                                    border.color: parent.cur ? Theme.accent : Theme.line
                                    Item {
                                        anchors.fill: parent; anchors.margins: 4
                                        RoundImg { anchors.fill: parent; radius: 8
                                            source: "file://" + (modelData === "" ? root.home + "/Pictures/Wallpapers/mountains-jour.png" : modelData) }
                                        Item {
                                            visible: modelData === ""
                                            anchors.right: parent.right; width: parent.width / 2; height: parent.height; clip: true
                                            RoundImg { anchors.right: parent.right; width: parent.width * 2; height: parent.height; radius: 8
                                                source: "file://" + root.home + "/Pictures/Wallpapers/mountains-nuit.png" }
                                        }
                                        Rectangle {
                                            visible: parent.parent.parent.cur
                                            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 6
                                            width: 20; height: 20; radius: 10; color: Theme.accent
                                            Icon { anchors.centerIn: parent; size: 11; color: "#ffffff"; d: root.ic.check }
                                        }
                                    }
                                    MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: Config.set("wallpaper", modelData) }
                                }
                                Text {
                                    width: wg.tw
                                    elide: Text.ElideMiddle
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData === "" ? Tr.s("Montagnes · jour et nuit") : modelData.split("/").pop().replace(/\.[^.]+$/, "")
                                    color: parent.cur ? Theme.fg : Theme.dim
                                    font.family: Theme.font; font.pixelSize: 12; font.weight: parent.cur ? Font.DemiBold : Font.Normal
                                }
                            }
                        }
                    }
                }
                SRow {
                    title: Tr.s("Ouvrir le dossier des fonds d'écran")
                    icon: root.ic.folder
                    clickable: true
                    onClicked: Quickshell.execDetached(["xdg-open", root.home + "/Pictures/Wallpapers"])
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron }
                }
            }
        }
    }

    // ── Fenêtres ──
    Component {
        id: pFen
        Column {
            spacing: 24

            // aperçu en direct
            Rectangle {
                width: parent.width; height: 190; radius: 14
                color: "transparent"
                border.width: 1; border.color: Theme.line
                RoundImg { anchors.fill: parent; anchors.margins: 1; radius: 13; thumb: 640
                    source: "file://" + (s.wallpaper || root.home + "/Pictures/Wallpapers/mountains-" + Theme.mode + ".png") }
                Item {
                    id: pv
                    anchors.fill: parent
                    readonly property real go: s.gapsOut * 0.9 + 2
                    readonly property real gi: s.gapsIn * 0.9
                    readonly property real topY: 16
                    Rectangle { x: 10; y: 6; width: parent.width - 20; height: 6; radius: 3; color: Theme.bar }
                    Repeater {
                        model: [0, 1, 2]
                        Rectangle {
                            required property int index
                            readonly property real colW: (pv.width - 2 * pv.go - pv.gi) / 2
                            readonly property real colH: pv.height - pv.topY - 2 * pv.go + 4
                            x: index === 0 ? pv.go : pv.go + colW + pv.gi
                            y: pv.topY + pv.go - 4 + (index === 2 ? (colH - pv.gi) / 2 + pv.gi : 0)
                            width: colW
                            height: index === 0 ? colH : (colH - pv.gi) / 2
                            radius: s.rounding * 0.7
                            color: Theme.win
                            opacity: index === 0 ? 1 : s.inactiveOpacity
                            border.width: s.border > 0 ? Math.max(1, s.border * 0.8) : 0
                            border.color: index === 0 ? Theme.accent : (Theme.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.1))
                            Behavior on x { NumberAnimation { duration: 160 } }
                            Behavior on y { NumberAnimation { duration: 160 } }
                            Behavior on width { NumberAnimation { duration: 160 } }
                            Behavior on height { NumberAnimation { duration: 160 } }
                            Behavior on radius { NumberAnimation { duration: 160 } }
                            Column { x: 12; y: 12; spacing: 5
                                Rectangle { width: 60; height: 5; radius: 2.5; color: Theme.fg; opacity: 0.7 }
                                Rectangle { width: 90; height: 5; radius: 2.5; color: Theme.dim; opacity: 0.5 }
                                Rectangle { width: 74; height: 5; radius: 2.5; color: Theme.dim; opacity: 0.5 } }
                        }
                    }
                }
            }

            SCard {
                title: Tr.s("Disposition")
                SRow { title: Tr.s("Espace entre les fenêtres"); sub: Tr.s("Marge intérieure")
                    SSlider { from: 0; to: 24; value: s.gapsIn; suffix: " px"; onMoved: v => Config.set("gapsIn", v) } }
                SRow { title: Tr.s("Marge autour de l'écran"); sub: Tr.s("Espace entre les fenêtres et les bords")
                    SSlider { from: 0; to: 40; value: s.gapsOut; suffix: " px"; onMoved: v => Config.set("gapsOut", v) } }
                SRow { title: Tr.s("Arrondi des coins")
                    SSlider { from: 0; to: 24; value: s.rounding; suffix: " px"; onMoved: v => Config.set("rounding", v) } }
                SRow { title: Tr.s("Bordure de la fenêtre active"); sub: Tr.s("Dans la couleur d'accent")
                    SSlider { from: 0; to: 4; value: s.border; suffix: " px"; onMoved: v => Config.set("border", v) } }
                SRow { title: Tr.s("Opacité des fenêtres inactives")
                    SSlider { from: 60; to: 100; step: 5; value: Math.round(s.inactiveOpacity * 100); suffix: " %"
                        onMoved: v => Config.set("inactiveOpacity", v / 100) } }
            }

            SCard {
                title: Tr.s("Effets")
                SRow { title: Tr.s("Flou derrière la barre et les menus"); sub: Tr.s("Effet verre dépoli")
                    Toggle { on: s.blur; onToggled: Config.set("blur", !s.blur) } }
                SRow { title: Tr.s("Ombres portées")
                    Toggle { on: s.shadow; onToggled: Config.set("shadow", !s.shadow) } }
                SRow { title: Tr.s("Atténuer les fenêtres inactives"); sub: Tr.s("Assombrit doucement celles qui n'ont pas le focus")
                    Toggle { on: s.dimInactive; onToggled: Config.set("dimInactive", !s.dimInactive) } }
                SRow { title: Tr.s("Bordure lumineuse"); sub: Tr.s("Dégradé d'accent qui tourne lentement autour de la fenêtre active")
                    Toggle { on: s.borderGlow; onToggled: Config.set("borderGlow", !s.borderGlow) } }
            }

            Row {
                anchors.right: parent.right
                SButton { text: Tr.s("Valeurs par défaut"); icon: root.ic.restart
                    onClicked: { Config.set("gapsIn", 6); Config.set("gapsOut", 14); Config.set("rounding", 14); Config.set("border", 2);
                                 Config.set("inactiveOpacity", 1); Config.set("blur", true); Config.set("shadow", true); } }
            }
        }
    }

    // ── Barre et notifications ──
    Component {
        id: pBarre
        Column {
            spacing: 24
            SCard {
                title: Tr.s("Style de la barre")
                Item {
                    width: parent.width; height: 118
                    Row {
                        anchors.centerIn: parent; spacing: 18
                        Repeater {
                            model: [{ v: "flottante", l: Tr.s("Flottante") }, { v: "pleine", l: Tr.s("Pleine largeur") }]
                            Column {
                                required property var modelData
                                readonly property bool cur: s.barStyle === modelData.v
                                spacing: 7
                                Rectangle {
                                    width: 200; height: 76; radius: 11; clip: true
                                    color: "transparent"
                                    border.width: parent.cur ? 2 : 1; border.color: parent.cur ? Theme.accent : Theme.line
                                    RoundImg { anchors.fill: parent; anchors.margins: 3; radius: 8; thumb: 320
                                        source: "file://" + root.home + "/Pictures/Wallpapers/mountains-" + Theme.mode + ".png" }
                                    Rectangle {
                                        readonly property bool fl: modelData.v === "flottante"
                                        x: fl ? 10 : 3; y: fl ? 8 : 3; width: parent.width - 2 * x; height: 11
                                        radius: fl ? 4 : 0; color: Theme.bar
                                        Row { x: 6; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                                            Rectangle { width: 4; height: 4; radius: 2; color: Theme.accent }
                                            Rectangle { width: 9; height: 4; radius: 2; color: Theme.accent }
                                            Rectangle { width: 4; height: 4; radius: 2; color: Theme.barDim } }
                                        Rectangle { anchors.centerIn: parent; width: 24; height: 4; radius: 2; color: Theme.barFg; opacity: 0.7 }
                                    }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Config.set("barStyle", modelData.v) }
                                }
                                Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.l
                                    color: parent.cur ? Theme.fg : Theme.dim
                                    font.family: Theme.font; font.pixelSize: 12; font.weight: parent.cur ? Font.DemiBold : Font.Normal }
                            }
                        }
                    }
                }
                SRow { title: Tr.s("Hauteur")
                    SSeg { itemWidth: 84; current: s.barHeight; onPicked: v => Config.set("barHeight", v)
                        options: [{ label: Tr.s("Fine"), value: 26 }, { label: Tr.s("Normale"), value: 30 }, { label: Tr.s("Haute"), value: 36 }] } }
                SRow { title: Tr.s("Opacité du fond"); sub: "Plus bas = plus transparent"
                    SSlider { from: 20; to: 100; step: 5; suffix: " %"; value: Math.round(s.barOpacity * 100)
                        onMoved: v => Config.set("barOpacity", v / 100) } }
            }

            SCard {
                title: Tr.s("Barre du haut")
                SRow { title: Tr.s("Afficher la date"); sub: Tr.s("À côté de l'heure")
                    Toggle { on: s.barDate; onToggled: Config.set("barDate", !s.barDate) } }
                SRow { title: Tr.s("Afficher les secondes")
                    Toggle { on: s.barSeconds; onToggled: Config.set("barSeconds", !s.barSeconds) } }
                SRow { title: Tr.s("Pourcentage de batterie")
                    Toggle { on: s.barPercent; onToggled: Config.set("barPercent", !s.barPercent) } }
                SRow { title: Tr.s("Nom de l'application active")
                    Toggle { on: s.barApp; onToggled: Config.set("barApp", !s.barApp) } }
                SRow { title: Tr.s("Musique en cours"); sub: "Titre et égaliseur ; clic = mini-lecteur, clic milieu = lecture/pause"
                    Toggle { on: s.barMedia; onToggled: Config.set("barMedia", !s.barMedia) } }
                SRow { title: Tr.s("Bureaux toujours affichés"); sub: Tr.s("Les bureaux occupés au-delà s'ajoutent tout seuls")
                    SSlider { from: 1; to: 10; value: s.barWorkspaces; width: 200; onMoved: v => Config.set("barWorkspaces", v) } }
            }
            SCard {
                title: Tr.s("Emploi du temps")
                SRow { title: Tr.s("Prochain cours dans la barre"); sub: "Heure, matière et salle ; clic = la journée"
                    Toggle { on: s.barEdt; onToggled: Config.set("barEdt", !s.barEdt) } }
                SRow { title: Tr.s("Temps restant du cours"); sub: "Pendant un cours, à côté de l'heure ; un minuteur lancé à la main passe avant"
                    Toggle { on: s.edtTimer; onToggled: Config.set("edtTimer", !s.edtTimer) } }
                // ── d'où vient l'emploi du temps ──
                Item {
                    width: parent.width; height: 74
                    Row {
                        x: 12; y: 6; spacing: 8
                        Repeater {
                            model: [{ id: "uphf", name: "UPHF", sub: Tr.s("Connexion à l'ENT") },
                                    { id: "ical", name: Tr.s("Lien iCal"), sub: "Lien ou fichier .ics" }]
                            Rectangle {
                                id: srcCard
                                required property var modelData
                                readonly property bool on: Schedule.source === modelData.id
                                width: (parent.parent.width - 32) / 2; height: 60; radius: 12
                                color: on ? Theme.soft : (srcMa.containsMouse ? Theme.hover : Theme.win2)
                                border.width: on ? 1.5 : 1; border.color: on ? Theme.accent : Theme.line
                                Behavior on color { ColorAnimation { duration: Theme.fast } }
                                Row {
                                    x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                                    // pastille : sigle UPHF, ou icône calendrier
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 40; height: 40; radius: 10
                                        color: srcCard.modelData.id === "uphf" ? "#1d3f78" : Theme.accent
                                        Text { visible: srcCard.modelData.id === "uphf"; anchors.centerIn: parent; text: "UPHF"
                                            color: "#ffffff"; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Black; font.letterSpacing: 0.5 }
                                        Rectangle { visible: srcCard.modelData.id === "uphf"; anchors.bottom: parent.bottom; anchors.bottomMargin: 7
                                            anchors.horizontalCenter: parent.horizontalCenter; width: 22; height: 2; radius: 1; color: "#3fc1c9" }
                                        Icon { visible: srcCard.modelData.id !== "uphf"; anchors.centerIn: parent; size: 18; color: "#ffffff"
                                            d: "M4 6h16v14H4zM4 10h16M8 3v5M16 3v5" }
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        Text { text: srcCard.modelData.name; color: srcCard.on ? Theme.accent : Theme.fg
                                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                                        Text { text: srcCard.modelData.sub; color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                                    }
                                }
                                MouseArea { id: srcMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: Config.set("edtSource", srcCard.modelData.id) }
                            }
                        }
                    }
                }

                // ── UPHF : identifiant, mot de passe (trousseau), mise à jour ──
                Column {
                    visible: Schedule.source === "uphf"
                    width: parent.width
                    Repeater {
                        model: [{ k: "user", label: Tr.s("Identifiant"), hint: "prenom.nom" },
                                { k: "pw", label: Tr.s("Mot de passe"), hint: "" }]
                        Item {
                            id: credRow
                            required property var modelData
                            readonly property bool isPw: modelData.k === "pw"
                            width: parent.width; height: 48
                            Text { x: 16; anchors.verticalCenter: parent.verticalCenter; text: credRow.modelData.label
                                color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Medium }
                            Rectangle {
                                anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                width: 240; height: 34; radius: 9; color: Theme.win2
                                border.width: credIn.activeFocus ? 1.5 : 0; border.color: Theme.accent
                                TextInput {
                                    id: credIn
                                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 30
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Theme.fg; selectionColor: Theme.accent
                                    font.family: Theme.font; font.pixelSize: 12
                                    clip: true
                                    echoMode: credRow.isPw ? TextInput.Password : TextInput.Normal
                                    text: credRow.isPw ? "" : Schedule.uphfUser
                                    Keys.onEscapePressed: Ui.settings = false
                                    function save() {
                                        if (credRow.isPw) { if (text) { Schedule.setPassword(text); text = ""; } }
                                        else if (text.trim() !== Schedule.uphfUser) Schedule.setUser(text);
                                    }
                                    onAccepted: { save(); focus = false; }
                                    onEditingFinished: if (!credRow.isPw) save()
                                    Text { visible: !credIn.text; anchors.verticalCenter: parent.verticalCenter
                                        text: credRow.isPw ? (Schedule.uphfHasPw ? Tr.s("Enregistré · Entrée pour changer") : Tr.s("Puis Entrée")) : credRow.modelData.hint
                                        color: Theme.dim; font: credIn.font }
                                }
                                // mot de passe rangé : une coche
                                Icon { visible: credRow.isPw && Schedule.uphfHasPw && !credIn.text
                                    anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                                    size: 14; color: Theme.ok; d: "M5 12l5 5L20 7" }
                            }
                        }
                    }
                    Text {
                        x: 16; width: parent.width - 32; wrapMode: Text.WordWrap
                        text: Tr.s("Le mot de passe est rangé chiffré dans le trousseau du système : il n'est jamais écrit dans un fichier ni affiché.")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
                    }
                    Item { width: 1; height: 6 }
                    SRow { title: Tr.s("Mettre à jour chaque matin"); sub: Tr.s("À 6 h 30, ou au démarrage si le PC était éteint")
                        Toggle { on: Schedule.uphfDaily; onToggled: Schedule.setDaily(!Schedule.uphfDaily) } }
                    SRow {
                        title: Tr.s("Mettre à jour maintenant")
                        sub: Schedule.syncing ? Tr.s("Connexion à l'ENT…")
                            : Schedule.syncMsg ? Schedule.syncMsg
                            : Schedule.events.length ? Schedule.events.length + Tr.s(" cours chargés") : Tr.s("Aucun emploi du temps pour l'instant")
                        SButton { text: Schedule.syncing ? "…" : Tr.s("Mettre à jour")
                            enabled: !Schedule.syncing && Schedule.uphfUser !== "" && Schedule.uphfHasPw
                            opacity: enabled ? 1 : 0.5
                            onClicked: Schedule.sync() }
                    }
                }

                // ── lien iCal ou fichier .ics ──
                Column {
                    visible: Schedule.source === "ical"
                    width: parent.width
                    SRow { title: Tr.s("Lien iCal")
                        sub: !s.icalUrl ? (Schedule.hasFile ? "Fichier .ics importé de Téléchargements · jusqu'au " + new Date(Schedule.lastEnd).toLocaleDateString(Tr.locale, "d MMMM")
                                                             : "Colle un lien iCal (mise à jour auto), ou télécharge le .ics de l'ENT dans Téléchargements")
                            : Schedule.loading ? Tr.s("Mise à jour…")
                            : Schedule.error ? Schedule.error
                            : Schedule.events.length + Tr.s(" cours chargés")
                        Item { width: 1; height: 1 } }
                    Item {
                        width: parent.width; height: 56
                        Rectangle {
                            anchors.fill: parent; anchors.margins: 10; anchors.topMargin: 2
                            radius: 9; color: Theme.win2
                            border.width: ical.activeFocus ? 1.5 : 0; border.color: Theme.accent
                            TextInput {
                                id: ical
                                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg; selectionColor: Theme.accent
                                font.family: Theme.font; font.pixelSize: 12
                                clip: true
                                text: s.icalUrl
                                Keys.onEscapePressed: Ui.settings = false
                                onAccepted: { Config.set("icalUrl", text.trim()); focus = false; }
                                onEditingFinished: if (text.trim() !== s.icalUrl) Config.set("icalUrl", text.trim())
                                Text { visible: !ical.text; anchors.verticalCenter: parent.verticalCenter
                                    text: "https://…/ical ou …/export.ics"; color: Theme.dim; font: ical.font }
                            }
                        }
                    }
                }
            }
            SCard {
                title: Tr.s("Notifications")
                SRow { title: Tr.s("Ne pas déranger"); sub: s.dnd ? Tr.s("Les notifications sont masquées") : Tr.s("Les notifications s'affichent en haut à droite")
                    icon: root.ic.bell; iconColor: s.dnd ? Theme.warn : Theme.accent
                    Toggle { on: s.dnd; onToggled: Config.set("dnd", !s.dnd) } }
                SRow { title: Tr.s("Envoyer une notification de test"); clickable: true
                    onClicked: Quickshell.execDetached(["notify-send", "-a", Tr.s("Réglages"), Tr.s("Notification de test"), Tr.s("Voici à quoi ressemblent vos notifications.")])
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron } }
            }
        }
    }

    // ── Son ──
    Component {
        id: pSon
        Column {
            id: son
            spacing: 24
            readonly property var nodes: Pipewire.nodes.values.filter(function (n) { return n.audio && !n.isStream; })
            readonly property var sinks: nodes.filter(function (n) { return n.isSink; })
            readonly property var sources: nodes.filter(function (n) { return !n.isSink && (n.name || "").indexOf(".monitor") < 0; })
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property var source: Pipewire.defaultAudioSource
            // flux des applis qui jouent du son (Spotify, Firefox…)
            readonly property var apps: Pipewire.nodes.values.filter(function (n) {
                return n.audio && n.isStream && n.properties && n.properties["media.class"] === "Stream/Output/Audio";
            })
            readonly property var streams: Pipewire.nodes.values.filter(function (n) { return n.isStream; })
            PwObjectTracker { objects: son.nodes.concat(son.streams) }
            function label(n) { return n.description || n.nickname || n.name; }

            SCard {
                title: Tr.s("Concentration")
                SRow { title: Tr.s("Durée de travail"); sub: Tr.s("Notifications masquées pendant ce temps")
                    SSeg { itemWidth: 64; current: s.focusWork; onPicked: v => Config.set("focusWork", v)
                        options: [{ label: "15 min", value: 15 }, { label: "25 min", value: 25 }, { label: "45 min", value: 45 }, { label: "60 min", value: 60 }] } }
                SRow { title: Tr.s("Durée de la pause")
                    SSeg { itemWidth: 64; current: s.focusBreak; onPicked: v => Config.set("focusBreak", v)
                        options: [{ label: "5 min", value: 5 }, { label: "10 min", value: 10 }, { label: "15 min", value: 15 }] } }
                SRow { title: Focus.active ? Tr.s("En cours : ") + Focus.fmt(Focus.left) + (Focus.pause ? Tr.s(" de pause") : Tr.s(" de travail")) : Tr.s("Lancer une séance")
                    sub: Tr.s("Aussi depuis le centre de contrôle ou SUPER + O · heure de fin : flèche de la tuile Concentration")
                    Toggle { on: Focus.active; onToggled: Focus.toggle() } }
            }
            SCard {
                title: Tr.s("Sortie")
                SRow {
                    title: Tr.s("Volume"); icon: son.sink && son.sink.audio && son.sink.audio.muted ? "M4 9h4l5-4v14l-5-4H4zM17 9l4 6M21 9l-4 6" : root.ic.son
                    iconColor: son.sink && son.sink.audio && son.sink.audio.muted ? Theme.dim : Theme.accent
                    Row { spacing: 12
                        SSlider { anchors.verticalCenter: parent.verticalCenter; from: 0; to: 100; width: 240; suffix: " %"
                            value: son.sink && son.sink.audio ? Math.round(son.sink.audio.volume * 100) : 0
                            onMoved: v => { if (son.sink && son.sink.audio) { son.sink.audio.volume = v / 100; son.sink.audio.muted = false; } } }
                        Toggle { anchors.verticalCenter: parent.verticalCenter; on: son.sink && son.sink.audio ? !son.sink.audio.muted : false
                            onToggled: if (son.sink && son.sink.audio) son.sink.audio.muted = !son.sink.audio.muted } }
                }
                Repeater {
                    model: son.sinks
                    SRow {
                        required property var modelData
                        id: srow
                        title: son.label(modelData); clickable: true
                        readonly property string logo: Output.isVirtual(modelData) ? Output.appIcon(modelData) : ""
                        icon: logo ? "M0 0" : ""
                        onClicked: Pipewire.preferredDefaultAudioSink = modelData
                        Image { parent: srow; visible: srow.logo !== ""; x: 19; width: 22; height: 22
                            anchors.verticalCenter: parent.verticalCenter
                            source: srow.logo; sourceSize: Qt.size(44, 44); smooth: true }
                        Rectangle { width: 18; height: 18; radius: 9; color: "transparent"
                            border.width: son.sink === parent.parent.modelData ? 5 : 1.5
                            border.color: son.sink === parent.parent.modelData ? Theme.accent : Theme.dim }
                    }
                }
            }
            SCard {
                title: Tr.s("Entrée")
                SRow {
                    title: Tr.s("Micro"); icon: root.ic.mic
                    iconColor: son.source && son.source.audio && son.source.audio.muted ? Theme.dim : Theme.accent
                    Row { spacing: 12
                        SSlider { anchors.verticalCenter: parent.verticalCenter; from: 0; to: 100; width: 240; suffix: " %"
                            value: son.source && son.source.audio ? Math.round(son.source.audio.volume * 100) : 0
                            onMoved: v => { if (son.source && son.source.audio) son.source.audio.volume = v / 100; } }
                        Toggle { anchors.verticalCenter: parent.verticalCenter; on: son.source && son.source.audio ? !son.source.audio.muted : false
                            onToggled: if (son.source && son.source.audio) son.source.audio.muted = !son.source.audio.muted } }
                }
                Repeater {
                    model: son.sources
                    SRow {
                        required property var modelData
                        title: son.label(modelData); clickable: true
                        onClicked: Pipewire.preferredDefaultAudioSource = modelData
                        Rectangle { width: 18; height: 18; radius: 9; color: "transparent"
                            border.width: son.source === parent.parent.modelData ? 5 : 1.5
                            border.color: son.source === parent.parent.modelData ? Theme.accent : Theme.dim }
                    }
                }
            }
            // mixeur : volume de chaque appli qui joue du son, directement ici (pas besoin de pavucontrol)
            SCard {
                title: Tr.s("Volume par application")
                SRow {
                    visible: son.apps.length === 0
                    title: Tr.s("Aucune application ne joue de son")
                    sub: Tr.s("Lance une musique ou une vidéo : elle apparaîtra ici")
                }
                Repeater {
                    model: son.apps
                    SRow {
                        id: arow
                        required property var modelData
                        readonly property var pr: modelData.properties || ({})
                        readonly property bool muted: modelData.audio ? modelData.audio.muted : false
                        title: Output.appName(modelData)
                        sub: pr["media.name"] && pr["media.name"] !== title ? pr["media.name"] : ""
                        readonly property string appIcon: Output.appIcon(modelData)
                        icon: appIcon ? "M0 0" : root.ic.son
                        Row { spacing: 12
                            SSlider { anchors.verticalCenter: parent.verticalCenter; from: 0; to: 100; width: 240; suffix: " %"
                                muted: arow.muted
                                value: arow.modelData.audio ? Math.round(arow.modelData.audio.volume * 100) : 0
                                onMoved: v => { if (arow.modelData.audio) { arow.modelData.audio.volume = v / 100; arow.modelData.audio.muted = false; } } }
                            Toggle { anchors.verticalCenter: parent.verticalCenter; on: !arow.muted
                                onToggled: if (arow.modelData.audio) arow.modelData.audio.muted = !arow.modelData.audio.muted } }
                        // icône de l'appli par-dessus la pastille
                        Image {
                            parent: arow; visible: arow.appIcon !== ""
                            x: 19; width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
                            sourceSize: Qt.size(44, 44); smooth: true; source: arow.appIcon
                        }
                    }
                }
            }
        }
    }

    // ── Écran ──
    Component {
        id: pEcran
        Column {
            spacing: 24
            SCard {
                title: Tr.s("Luminosité")
                SRow { title: Tr.s("Luminosité de l'écran"); icon: root.ic.sun; iconColor: Theme.warn
                    SSlider { from: 5; to: 100; width: 280; suffix: " %"; value: root.brightness
                        onMoved: v => { root.brightness = v; Quickshell.execDetached(["brightnessctl", "-q", "-d", "amdgpu_bl1", "set", v + "%"]); } } }
            }
            SCard {
                title: Tr.s("Veilleuse")
                note: Tr.s("Réchauffe les couleurs de l'écran pour reposer les yeux le soir.")
                SRow { title: Tr.s("Veilleuse"); sub: s.nightLight ? Tr.s("Activée") : Tr.s("Désactivée"); icon: root.ic.moon; iconColor: Theme.warn
                    Toggle { on: s.nightLight; onToggled: Config.set("nightLight", !s.nightLight) } }
                SRow { title: Tr.s("Chaleur des couleurs"); opacity: s.nightLight ? 1 : 0.45
                    Row { spacing: 10
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Chaud"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                        SSlider { anchors.verticalCenter: parent.verticalCenter; from: 2500; to: 6000; step: 100; width: 200; showValue: false
                            value: s.nightTemp; onMoved: v => Config.set("nightTemp", v) }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Froid"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 } } }
            }
            Repeater {
                model: Display.monitors
                SCard {
                    id: mc
                    required property var modelData
                    readonly property var m: modelData
                    readonly property real rec: Display.recommended(m)
                    title: Display.monitors.length > 1 ? Tr.s("Écran « ") + m.name + " »" : Tr.s("Affichage")
                    note: Tr.s("Agrandit le texte, les applis et les éléments de l'écran. Après un changement, vous avez 15 secondes pour le garder.")
                    SRow {
                        icon: root.ic.ecran
                        title: (m.description || m.name).replace(/\s*\(.*\)$/, "").replace(/ 0x[0-9A-Fa-f]+$/, "")
                        sub: m.width + " × " + m.height + " · " + Math.round(m.refreshRate) + " Hz" + (Display.inches(m) ? " · " + Display.inches(m) : "")
                        Text { text: m.focused ? Tr.s("Principal") : ""; color: Theme.accent; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold }
                    }
                    SRow {
                        title: Tr.s("Mise à l'échelle")
                        sub: Tr.s("Taille d'affichage obtenue : ") + Math.round(m.width / m.scale) + " × " + Math.round(m.height / m.scale)
                        Row {
                            spacing: 6
                            Repeater {
                                model: Display.options(mc.m)
                                Rectangle {
                                    id: chip
                                    required property real modelData
                                    readonly property bool cur: Math.abs(modelData - mc.m.scale) < 0.001
                                    readonly property bool isRec: Math.abs(modelData - mc.rec) < 0.001
                                    width: Math.max(58, lbl.implicitWidth + 22); height: 40; radius: 10
                                    color: cur ? Theme.accent : (cm.containsMouse ? Theme.hover : (Theme.dark ? "#232939" : "#f1efeb"))
                                    border.width: isRec && !cur ? 1 : 0
                                    border.color: Theme.accent
                                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                                    scale: cm.pressed ? 0.94 : 1
                                    Behavior on scale { NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                                    Column {
                                        anchors.centerIn: parent
                                        Text { id: lbl; anchors.horizontalCenter: parent.horizontalCenter; text: Display.label(chip.modelData)
                                            color: chip.cur ? "#ffffff" : Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                                        Text { anchors.horizontalCenter: parent.horizontalCenter; visible: chip.isRec; text: Tr.s("conseillé")
                                            color: chip.cur ? Qt.rgba(1, 1, 1, 0.8) : Theme.accent; font.family: Theme.font; font.pixelSize: 9; font.weight: Font.DemiBold }
                                    }
                                    MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: Display.setScale(mc.m, chip.modelData) }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Wi-Fi et Bluetooth ──
    Component {
        id: pReseau
        Column {
            id: rz
            spacing: 24
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property var btOn: adapter ? adapter.enabled : false
            readonly property var btLinked: adapter ? adapter.devices.values.filter(function (d) { return d.connected; }) : []

            SCard {
                title: "Wi-Fi"
                SRow { title: "Wi-Fi"; icon: root.ic.reseau
                    sub: !root.net.wifi ? Tr.s("Désactivé") : (root.net.ssid ? Tr.s("Connecté à ") + root.net.ssid : Tr.s("Aucun réseau"))
                    Toggle { on: root.net.wifi
                        onToggled: { var n = Object.assign({}, root.net); n.wifi = !n.wifi; root.net = n;
                            Quickshell.execDetached(["sh", "-c", "nmcli radio wifi " + (n.wifi ? "on" : "off")]); refreshNet.restart(); } } }
                SRow { visible: root.net.ip !== ""; title: Tr.s("Adresse IP")
                    Text { text: root.net.ip; color: Theme.dim; font.family: Theme.mono; font.pixelSize: 12 } }
                SRow { visible: root.net.wired !== ""; title: Tr.s("Câble Ethernet"); sub: root.net.wired
                    Text { text: Tr.s("Connecté"); color: Theme.ok; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold } }
                SRow { title: Tr.s("Choisir un réseau…"); clickable: true
                    onClicked: { Ui.settings = false; Ui.popup = "wifi"; }
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron } }
            }
            SCard {
                title: Tr.s("Bluetooth")
                SRow { title: Tr.s("Bluetooth"); icon: root.ic.bt; iconColor: "#3b82d6"
                    sub: !rz.adapter ? Tr.s("Aucun adaptateur") : (!rz.btOn ? Tr.s("Désactivé") : (rz.btLinked.length ? rz.btLinked.length + Tr.s(" appareil(s) connecté(s)") : Tr.s("Activé")))
                    Toggle { on: rz.btOn; onToggled: if (rz.adapter) rz.adapter.enabled = !rz.adapter.enabled } }
                Repeater {
                    model: rz.btLinked
                    SRow {
                        required property var modelData
                        title: modelData.name || modelData.deviceName
                        icon: Output.devIcon(modelData) || root.ic.bt; iconColor: "#3b82d6"
                        sub: Output.devBattery(modelData) ? Tr.s("Batterie ") + Output.devBattery(modelData) : Tr.s("Connecté")
                        SButton { text: Tr.s("Déconnecter"); onClicked: parent.parent.modelData.disconnect() }
                    }
                }
                SRow { title: Tr.s("Appareils et appairage…"); clickable: true
                    onClicked: { Ui.settings = false; Ui.popup = "bt"; }
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron } }
            }
            Timer { id: refreshNet; interval: 2500; onTriggered: netProc.running = true }
        }
    }

    // ── Clavier et souris ──
    Component {
        id: pClavier
        Column {
            spacing: 24
            SCard {
                title: Tr.s("Clavier")
                SRow { title: Tr.s("Disposition"); sub: Tr.s("Appliquée tout de suite")
                    SSeg { itemWidth: 58; current: s.kbLayout; onPicked: v => Config.set("kbLayout", v)
                        options: [{ label: "FR", value: "fr" }, { label: "US", value: "us" }, { label: "BE", value: "be" },
                                  { label: "CH", value: "ch" }, { label: "CA", value: "ca" }] } }
                Item {
                    width: parent.width; height: 64
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 12
                        radius: 9
                        color: Theme.win2
                        border.width: ti.activeFocus ? 1.5 : 0
                        border.color: Theme.accent
                        TextInput {
                            id: ti
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.fg; selectionColor: Theme.accent
                            font.family: Theme.font; font.pixelSize: 13
                            clip: true
                            Keys.onEscapePressed: Ui.settings = false
                            Text { visible: !ti.text; anchors.verticalCenter: parent.verticalCenter
                                text: Tr.s("Essayez la disposition ici…"); color: Theme.dim; font: ti.font }
                        }
                    }
                }
            }
            SCard {
                title: Tr.s("Pavé tactile et souris")
                SRow { title: Tr.s("Défilement naturel"); sub: Tr.s("Le contenu suit le mouvement des doigts"); icon: root.ic.mouse
                    Toggle { on: s.naturalScroll; onToggled: Config.set("naturalScroll", !s.naturalScroll) } }
                SRow { title: Tr.s("Toucher pour cliquer")
                    Toggle { on: s.tapToClick; onToggled: Config.set("tapToClick", !s.tapToClick) } }
                SRow { title: Tr.s("Vitesse du pointeur")
                    Row { spacing: 10
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Lent"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                        SSlider { anchors.verticalCenter: parent.verticalCenter; from: -1; to: 1; step: 0.1; width: 200; showValue: false
                            value: s.sensitivity; onMoved: v => Config.set("sensitivity", v) }
                        Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Rapide"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 } } }
            }
            SCard {
                title: Tr.s("Raccourcis utiles")
                Repeater {
                    model: [["SUPER + Espace", Tr.s("Lanceur d'applications")], ["SUPER + V", Tr.s("Presse-papiers")], [Tr.s("SUPER + Entrée"), Tr.s("Terminal")],
                            ["SUPER + F", Tr.s("Agrandir la fenêtre")], ["SUPER + MAJ + T", Tr.s("Basculer jour / nuit")], ["SUPER + L", Tr.s("Verrouiller")],
                            [Tr.s("Impr. écran"), Tr.s("Capture d'une zone")]]
                    SRow {
                        required property var modelData
                        title: modelData[1]
                        Rectangle {
                            width: kt.implicitWidth + 16; height: 24; radius: 6
                            color: Theme.win2; border.width: 1; border.color: Theme.line
                            Text { id: kt; anchors.centerIn: parent; text: parent.parent.parent.modelData[0]; color: Theme.fg
                                font.family: Theme.mono; font.pixelSize: 11 }
                        }
                    }
                }
            }
        }
    }

    // ── Batterie et énergie ──
    Component {
        id: pEnergie
        Column {
            id: en
            spacing: 24
            readonly property var dev: UPower.displayDevice
            readonly property bool has: dev && dev.isPresent
            readonly property real pct: has ? (dev.percentage <= 1 ? dev.percentage : dev.percentage / 100) : 0
            readonly property bool charging: has && dev.state === UPowerDeviceState.Charging
            readonly property bool full: has && dev.state === UPowerDeviceState.FullyCharged
            property string armed: ""
            Timer { id: disarm; interval: 3000; onTriggered: en.armed = "" }
            function dur(sec) { if (!sec || sec <= 0) return ""; var h = Math.floor(sec / 3600), m = Math.round((sec % 3600) / 60);
                return h > 0 ? h + " h " + (m < 10 ? "0" : "") + m : m + " min"; }
            function act(id, cmd) { if (armed === id) { armed = ""; Ui.settings = false; Quickshell.execDetached(["sh", "-c", cmd]); }
                                    else { armed = id; disarm.restart(); } }

            Rectangle {
                visible: en.has
                width: parent.width; height: 120; radius: 14
                color: Theme.card; border.width: 1; border.color: Theme.line
                Canvas {
                    id: big
                    x: 24; width: 80; height: 80
                    anchors.verticalCenter: parent.verticalCenter
                    property real p: en.pct
                    property color c: en.pct < 0.15 && !en.charging ? Theme.red : Theme.ok
                    property color bg: Theme.line
                    onPChanged: requestPaint(); onCChanged: requestPaint(); onBgChanged: requestPaint()
                    onPaint: { var g = getContext("2d"); g.reset(); g.lineWidth = 8; g.lineCap = "round";
                        g.strokeStyle = bg; g.beginPath(); g.arc(40, 40, 34, 0, Math.PI * 2); g.stroke();
                        g.strokeStyle = c; g.beginPath(); g.arc(40, 40, 34, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * p); g.stroke(); }
                    Text { anchors.centerIn: parent; text: Math.round(en.pct * 100) + "%"; color: Theme.fg
                        font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold; font.features: { "tnum": 1 } }
                }
                Column {
                    anchors.left: big.right; anchors.leftMargin: 22
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text { text: en.full ? Tr.s("Batterie pleine") : (en.charging ? Tr.s("En charge") : Tr.s("Sur batterie")); color: Theme.fg
                        font.family: Theme.font; font.pixelSize: 16; font.weight: Font.DemiBold }
                    Text { color: Theme.dim; font.family: Theme.font; font.pixelSize: 13
                        text: en.charging ? (en.dur(en.dev.timeToFull) ? Tr.s("Pleine dans ") + en.dur(en.dev.timeToFull) : Tr.s("Branché sur secteur"))
                                          : (en.dur(en.dev.timeToEmpty) ? Tr.s("Environ ") + en.dur(en.dev.timeToEmpty) + " restantes" : "") }
                    Text { visible: en.dev && en.dev.changeRate > 0; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                        text: Tr.s("Consommation : ") + (en.dev ? en.dev.changeRate.toFixed(1) : 0) + " W" }
                }
            }

            SCard {
                title: Tr.s("Profil d'énergie")
                Item {
                    width: parent.width; height: 70
                    SSeg {
                        anchors.centerIn: parent
                        itemWidth: (parent.width - 40) / 3
                        current: root.profile
                        onPicked: v => { root.profile = v; Quickshell.execDetached(["powerprofilesctl", "set", v]); }
                        options: [{ label: Tr.s("Économie"), value: "power-saver" }, { label: Tr.s("Équilibré"), value: "balanced" }, { label: Tr.s("Performances"), value: "performance" }]
                    }
                }
                SRow { title: root.profile === "power-saver" ? Tr.s("Prolonge l'autonomie en réduisant la puissance.")
                            : root.profile === "performance" ? Tr.s("Puissance maximale, consomme davantage.") : Tr.s("Bon compromis entre autonomie et réactivité.")
                    sub: "" }
            }

            SCard {
                title: Tr.s("Mode éco automatique")
                note: Tr.s("Sur batterie, sous le seuil : profil Économie, sans flou, ombres ni animations. Tout revient au branchement.")
                SRow { title: Eco.active ? Tr.s("Actif en ce moment") : Tr.s("Activer automatiquement")
                    sub: Eco.active ? Tr.s("Batterie à ") + Math.round(Eco.pct * 100) + " %" : (Eco.onBattery ? Tr.s("Sur batterie") : Tr.s("Sur secteur"))
                    Toggle { on: s.ecoAuto; onToggled: Config.set("ecoAuto", !s.ecoAuto) } }
                SRow { title: Tr.s("Seuil de batterie")
                    SSeg { itemWidth: 58; current: s.ecoAt; onPicked: v => Config.set("ecoAt", v)
                        options: [{ label: "10 %", value: 10 }, { label: "20 %", value: 20 }, { label: "30 %", value: 30 }, { label: "50 %", value: 50 }] } }
            }

            SCard {
                title: Tr.s("Session")
                note: Tr.s("Cliquez deux fois pour confirmer les actions qui ferment votre session.")
                Item {
                    width: parent.width; height: 112
                    Row {
                        anchors.centerIn: parent
                        spacing: 12
                        Repeater {
                            model: [{ id: "lock", l: Tr.s("Verrouiller"), i: root.ic.lock, c: "pidof hyprlock || hyprlock", safe: true },
                                    { id: "sleep", l: Tr.s("Veille"), i: root.ic.sleep, c: "systemctl suspend", safe: true },
                                    { id: "out", l: Tr.s("Déconnexion"), i: root.ic.out, c: "hyprctl dispatch 'hl.dsp.exit()'" },
                                    { id: "reboot", l: Tr.s("Redémarrer"), i: root.ic.restart, c: "systemctl reboot" },
                                    { id: "off", l: Tr.s("Éteindre"), i: root.ic.power, c: "systemctl poweroff" }]
                            Rectangle {
                                required property var modelData
                                readonly property bool armed: en.armed === modelData.id
                                width: 108; height: 84; radius: 12
                                color: armed ? Qt.rgba(Theme.red.r, Theme.red.g, Theme.red.b, 0.14) : (pm.containsMouse ? Theme.hover : Theme.card)
                                border.width: 1; border.color: armed ? Theme.red : Theme.line
                                Behavior on color { ColorAnimation { duration: 120 } }
                                Column {
                                    anchors.centerIn: parent; spacing: 8
                                    Icon { anchors.horizontalCenter: parent.horizontalCenter; size: 20; d: modelData.i
                                        color: parent.parent.armed || modelData.id === "off" ? Theme.red : Theme.fg }
                                    Text { anchors.horizontalCenter: parent.horizontalCenter
                                        text: parent.parent.armed ? Tr.s("Confirmer ?") : modelData.l
                                        color: parent.parent.armed ? Theme.red : Theme.fg
                                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium }
                                }
                                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: { if (modelData.safe) { Ui.settings = false; Quickshell.execDetached(["sh", "-c", "sleep 0.3; " + modelData.c]); }
                                                 else en.act(modelData.id, modelData.c); } }
                            }
                        }
                    }
                }
            }
        }
    }

    // ── À propos ──
    Component {
        id: pApropos
        Column {
            spacing: 24
            Rectangle {
                width: parent.width; height: 150; radius: 14
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, Theme.dark ? 0.28 : 0.16) }
                    GradientStop { position: 1; color: Qt.rgba(Theme.accent2.r, Theme.accent2.g, Theme.accent2.b, Theme.dark ? 0.22 : 0.12) }
                }
                border.width: 1; border.color: Theme.line
                Icon { id: logo; x: 30; anchors.verticalCenter: parent.verticalCenter; size: 72; filled: true; color: Theme.accent; d: root.ic.arch }
                Column {
                    anchors.left: logo.right; anchors.leftMargin: 26
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text { text: root.info.host || "…"; color: Theme.fg; font.family: Theme.font; font.pixelSize: 24; font.weight: Font.Bold }
                    Text { text: (root.info.os || Tr.s("Arch Linux")) + (root.info.vendor ? " · " + root.info.vendor + " " + (root.info.model || "") : "")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 13 }
                    Text { text: Tr.s("Allumé depuis ") + (root.info.uptime || "…"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
                }
            }
            SCard {
                title: Tr.s("Matériel")
                SRow { title: Tr.s("Processeur"); Text { text: (root.info.cpu || "…") + (root.info.cores ? " · " + root.info.cores + Tr.s(" cœurs") : ""); color: Theme.dim
                    font.family: Theme.font; font.pixelSize: 12; width: Math.min(implicitWidth, 420); elide: Text.ElideRight } }
                SRow { title: Tr.s("Carte graphique"); Text { text: root.info.gpu || "…"; color: Theme.dim
                    font.family: Theme.font; font.pixelSize: 12; width: Math.min(implicitWidth, 420); elide: Text.ElideRight } }
                SRow { title: Tr.s("Mémoire"); Text { text: root.info.ram || "…"; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 } }
                SRow { title: Tr.s("Stockage"); sub: root.info.disk || ""
                    Rectangle { width: 180; height: 6; radius: 3; color: Theme.line
                        Rectangle { width: parent.width * (parseInt(root.info.diskpct || "0") / 100); height: 6; radius: 3
                            color: parseInt(root.info.diskpct || "0") > 90 ? Theme.red : Theme.accent } } }
            }
            SCard {
                title: Tr.s("Logiciels")
                SRow { title: Tr.s("Noyau"); Text { text: root.info.kernel || "…"; color: Theme.dim; font.family: Theme.mono; font.pixelSize: 12 } }
                SRow { title: Tr.s("Hyprland"); Text { text: root.info.hypr || "…"; color: Theme.dim; font.family: Theme.mono; font.pixelSize: 12 } }
                SRow { title: Tr.s("Quickshell"); Text { text: root.info.qs || "…"; color: Theme.dim; font.family: Theme.mono; font.pixelSize: 12 } }
                SRow { title: Tr.s("Paquets installés"); Text { text: root.info.pkgs || "…"; color: Theme.dim; font.family: Theme.mono; font.pixelSize: 12 } }
                SRow { title: Tr.s("Thème"); Text { text: "Aube · " + Tr.s(Config.accentInfo.name) + " · " + Tr.s(Theme.dark ? "Nuit" : "Jour"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 } }
            }
        }
    }

    // ── Animations ──
    Component {
        id: pAnim
        Column {
            spacing: 24
            SCard {
                title: Tr.s("Général")
                SRow { title: Tr.s("Animations"); sub: s.animations ? Tr.s("Fenêtres, bureaux, barre et menus") : Tr.s("Tout s'affiche instantanément"); icon: root.ic.animations; iconColor: "#7a5be1"
                    Toggle { on: s.animations; onToggled: Config.set("animations", !s.animations) } }
                SRow { title: Tr.s("Vitesse"); opacity: s.animations ? 1 : 0.45
                    SSeg { itemWidth: 84; current: s.animSpeed; onPicked: v => Config.set("animSpeed", v)
                        options: [{ label: Tr.s("Lente"), value: "lente" }, { label: Tr.s("Normale"), value: "normale" }, { label: Tr.s("Rapide"), value: "rapide" }] } }
            }
            SCard {
                title: Tr.s("Ouverture des fenêtres")
                opacity: s.animations ? 1 : 0.45
                Item {
                    width: parent.width; height: 136
                    Row {
                        anchors.centerIn: parent; spacing: 22
                        AnimTile { kind: "pop"; label: Tr.s("Apparition"); cur: s.animWindows === "pop"; onPicked: Config.set("animWindows", "pop") }
                        AnimTile { kind: "glisse"; label: Tr.s("Glissement"); cur: s.animWindows === "glisse"; onPicked: Config.set("animWindows", "glisse") }
                        AnimTile { kind: "gnome"; label: Tr.s("Déroulé"); cur: s.animWindows === "gnome"; onPicked: Config.set("animWindows", "gnome") }
                    }
                }
            }
            SCard {
                title: Tr.s("Changement de bureau")
                opacity: s.animations ? 1 : 0.45
                Item {
                    width: parent.width; height: 136
                    Row {
                        anchors.centerIn: parent; spacing: 16
                        AnimTile { kind: "h"; label: Tr.s("Glisser"); cur: s.animWorkspaces === "glisse"; onPicked: Config.set("animWorkspaces", "glisse") }
                        AnimTile { kind: "v"; label: Tr.s("Vertical"); cur: s.animWorkspaces === "vertical"; onPicked: Config.set("animWorkspaces", "vertical") }
                        AnimTile { kind: "fondu"; label: Tr.s("Fondu"); cur: s.animWorkspaces === "fondu"; onPicked: Config.set("animWorkspaces", "fondu") }
                        AnimTile { kind: "hf"; label: Tr.s("Glisser + fondu"); cur: s.animWorkspaces === "glissefondu"; onPicked: Config.set("animWorkspaces", "glissefondu") }
                    }
                }
                SRow { title: Tr.s("Indicateur de bureau"); sub: Tr.s("Une pastille avec le numéro apparaît au centre quand on change de bureau")
                    Toggle { on: s.wsOsd; onToggled: Config.set("wsOsd", !s.wsOsd) } }
                SRow { title: Tr.s("Essayer : passer au bureau suivant puis revenir"); clickable: true
                    onClicked: Quickshell.execDetached(["sh", "-c", "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'; sleep 0.9; hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'"])
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron } }
            }
        }
    }

    // ── Verrouillage ──
    // gestionnaire des tâches : TaskManager.qml (chargé seulement quand la page est ouverte)
    Component { id: pTaches; TaskManager {} }

    Component {
        id: pLock
        Column {
            id: lk
            spacing: 24
            readonly property string wall: s.wallpaper || root.home + "/Pictures/Wallpapers/mountains-" + Theme.mode + ".png"
            SystemClock { id: lclock; precision: SystemClock.Minutes }

            // aperçu
            Rectangle {
                width: parent.width; height: 280; radius: 14
                color: "transparent"; border.width: 1; border.color: Theme.line
                RoundImg { anchors.fill: parent; anchors.margins: 1; radius: 13; thumb: 700; source: "file://" + lk.wall
                    blur: s.lockBlur / 4; bright: Theme.dark ? -0.25 : -0.05 }
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: s.lockClock === "empilee" ? 10 : 30
                    spacing: s.lockClock === "empilee" ? -14 : 0
                    Text { visible: s.lockClock === "grande"; anchors.horizontalCenter: parent.horizontalCenter
                        text: lclock.date.toLocaleDateString(Tr.locale, "dddd d MMMM"); color: Theme.dim
                        font.family: Theme.font; font.pixelSize: 11 }
                    Text { visible: s.lockClock !== "empilee"; anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(lclock.date, "hh:mm"); color: Theme.fg
                        font.family: Theme.font; font.pixelSize: s.lockClock === "grande" ? 54 : 30
                        font.weight: s.lockClock === "grande" ? Font.Light : Font.DemiBold }
                    Text { visible: s.lockClock === "empilee"; anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(lclock.date, "hh"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 54; font.weight: Font.DemiBold }
                    Text { visible: s.lockClock === "empilee"; anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatTime(lclock.date, "mm"); color: Theme.accent; font.family: Theme.font; font.pixelSize: 54; font.weight: Font.DemiBold }
                    Text { visible: s.lockClock !== "grande"; anchors.horizontalCenter: parent.horizontalCenter
                        text: lclock.date.toLocaleDateString(Tr.locale, "dddd d MMMM"); color: Theme.dim
                        font.family: Theme.font; font.pixelSize: 11 }
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 34
                    width: 150; height: lcol.height + 22; radius: 14
                    color: s.lockCard ? (Theme.dark ? Qt.rgba(0.06, 0.07, 0.11, 0.55) : Qt.rgba(1, 1, 1, 0.55)) : "transparent"
                    border.width: s.lockCard ? 1 : 0; border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(1, 1, 1, 0.75)
                    Behavior on color { ColorAnimation { duration: Theme.ms(200) } }
                    Column {
                        id: lcol
                        anchors.centerIn: parent; spacing: 5
                        Rectangle { visible: s.lockAvatar; anchors.horizontalCenter: parent.horizontalCenter
                            width: 34; height: 34; radius: 17; border.width: 1.5; border.color: Theme.accent
                            gradient: Gradient { GradientStop { position: 0; color: Theme.accent } GradientStop { position: 1; color: Theme.accent2 } }
                            Text { anchors.centerIn: parent; text: (Config.userName || "?").charAt(0).toUpperCase(); color: "#fff"
                                font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold } }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Config.userName; color: Theme.fg
                            font.family: Theme.font; font.pixelSize: 10; font.weight: Font.DemiBold }
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 110; height: 18; radius: 9
                            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(1, 1, 1, 0.7); border.width: 1; border.color: Theme.accent
                            Row { anchors.centerIn: parent; spacing: 4
                                Repeater { model: 5; Rectangle { width: 4; height: 4; radius: 2; color: Theme.fg; opacity: 0.8 } } } }
                        Text { visible: s.lockMessage !== ""; anchors.horizontalCenter: parent.horizontalCenter; text: s.lockMessage
                            width: Math.min(implicitWidth, 130); elide: Text.ElideRight; color: Theme.dim; font.family: Theme.font; font.pixelSize: 9 }
                    }
                }
                Text { visible: s.lockStatus; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 10
                    text: Tr.s("Batterie · Wi-Fi"); color: "#ffffff"; opacity: 0.85; font.family: Theme.font; font.pixelSize: 9 }
            }

            SCard {
                title: Tr.s("Style")
                SRow { title: Tr.s("Horloge")
                    SSeg { itemWidth: 86; current: s.lockClock; onPicked: v => Config.set("lockClock", v)
                        options: [{ label: Tr.s("Grande"), value: "grande" }, { label: Tr.s("Empilée"), value: "empilee" }, { label: Tr.s("Minimale"), value: "minimale" }] } }
                SRow { title: Tr.s("Arrière-plan")
                    SSeg { itemWidth: 110; current: s.lockBg; onPicked: v => Config.set("lockBg", v)
                        options: [{ label: Tr.s("Fond d'écran"), value: "wall" }, { label: Tr.s("Écran actuel"), value: "screen" }] } }
                SRow { title: Tr.s("Flou de l'arrière-plan")
                    SSlider { from: 0; to: 4; value: s.lockBlur; showValue: false; width: 200; onMoved: v => Config.set("lockBlur", v) } }
            }
            SCard {
                title: Tr.s("Éléments affichés")
                SRow { title: Tr.s("Carte en verre"); sub: Tr.s("Fond translucide derrière le mot de passe")
                    Toggle { on: s.lockCard; onToggled: Config.set("lockCard", !s.lockCard) } }
                SRow { title: Tr.s("Photo de profil"); sub: Tr.s("Utilise ~/.face si elle existe, sinon votre initiale")
                    Toggle { on: s.lockAvatar; onToggled: Config.set("lockAvatar", !s.lockAvatar) } }
                SRow { title: Tr.s("Batterie et réseau")
                    Toggle { on: s.lockStatus; onToggled: Config.set("lockStatus", !s.lockStatus) } }
                SRow { title: Tr.s("Message"); sub: Tr.s("Affiché sous le mot de passe")
                    Rectangle {
                        width: 240; height: 30; radius: 8
                        color: Theme.win2; border.width: msg.activeFocus ? 1.5 : 0; border.color: Theme.accent
                        TextInput {
                            id: msg
                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            text: s.lockMessage; maximumLength: 60
                            color: Theme.fg; selectionColor: Theme.accent; clip: true
                            font.family: Theme.font; font.pixelSize: 12
                            onEditingFinished: Config.set("lockMessage", text)
                            Keys.onEscapePressed: Ui.settings = false
                            Text { visible: !msg.text; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Ex. : Bon retour !"); color: Theme.dim; font: msg.font }
                        }
                    }
                }
            }
            SCard {
                title: Tr.s("Verrouillage automatique")
                note: Tr.s("L'écran s'atténue 30 s avant le verrouillage, puis s'éteint 30 s après. SUPER+L verrouille tout de suite.")
                SRow { title: Tr.s("Verrouiller après")
                    SSeg { itemWidth: 66; current: s.lockAfter; onPicked: v => Config.set("lockAfter", v)
                        options: [{ label: "2 min", value: 2 }, { label: "5 min", value: 5 }, { label: "10 min", value: 10 },
                                  { label: "30 min", value: 30 }, { label: Tr.s("Jamais"), value: 0 }] } }
                SRow { title: Tr.s("Verrouiller maintenant"); sub: Tr.s("Il faudra saisir votre mot de passe"); icon: root.ic.lock; clickable: true
                    onClicked: { Ui.settings = false; Quickshell.execDetached(["sh", "-c", "sleep 0.4; pidof hyprlock || hyprlock"]); }
                    Icon { size: 14; color: Theme.dim; d: root.ic.chevron } }
            }
        }
    }

}
