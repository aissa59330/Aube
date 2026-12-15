// Vue d'ensemble des bureaux (SUPER + Tab).
//   Le bureau courant rétrécit depuis le plein écran jusqu'à sa miniature, les autres arrivent autour.
//   Fenêtres en direct ; clic sur un bureau = y aller, clic sur une fenêtre = la mettre au premier plan,
//   glisser une fenêtre sur un autre bureau = l'y déplacer. Flèches / 1-9 / Entrée / Échap au clavier.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root
    property bool open: false
    property bool closing: false

    IpcHandler {
        target: "overview"
        function toggle(): void { if (root.open) root.leave(win.activeWs); else root.show(); }
    }

    function show() {
        Ui.popup = "";
        Hyprland.refreshToplevels();
        Hyprland.refreshWorkspaces();
        win.sel = win.activeWs;
        closing = false;
        open = true;
    }
    // ferme en zoomant dans le bureau choisi
    function leave(ws) {
        if (!open || closing) return;
        closing = true;
        if (ws !== win.activeWs) hypr("hl.dsp.focus({ workspace = \"" + ws + "\" })");
        win.zoomTo(ws, false);
    }
    function hypr(cmd) { Quickshell.execDetached(["hyprctl", "dispatch", cmd]); }

    PanelWindow {
        id: win
        visible: root.open
        screen: {
            var s = Quickshell.screens;
            for (var i = 0; i < s.length; i++) if (Hyprland.monitorFor(s[i]) === Hyprland.focusedMonitor) return s[i];
            return s[0];
        }
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "aube-overview"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        readonly property real sw: screen ? screen.width : 1920
        readonly property real sh: screen ? screen.height : 1080
        readonly property real sx: screen ? screen.x : 0
        readonly property real sy: screen ? screen.y : 0
        readonly property var mon: Hyprland.monitorFor(win.screen)
        readonly property int activeWs: mon && mon.activeWorkspace ? mon.activeWorkspace.id : 1
        property int sel: 1

        readonly property int count: {
            var n = Math.max(5, Config.s.barWorkspaces), v = Hyprland.workspaces.values;
            for (var i = 0; i < v.length; i++) if (v[i].id > n && v[i].id <= 10) n = v[i].id;
            return Math.min(10, Math.max(n, activeWs <= 10 ? activeWs : 0));
        }
        readonly property int cols: count <= 5 ? count : Math.ceil(count / 2)
        readonly property real gap: 26
        readonly property real cw: Math.min(380, (sw - 140 - (cols - 1) * gap) / cols)
        readonly property real ch: cw * sh / sw
        readonly property real k: cw / sw   // échelle écran → miniature

        function wallpaper() {
            var f = Config.s.wallpaper;
            return "file://" + (f ? f : Quickshell.env("HOME") + "/Pictures/Wallpapers/mountains-" + Theme.mode + ".png");
        }
        function windowsOf(ws) {
            var v = Hyprland.toplevels.values, out = [];
            for (var i = 0; i < v.length; i++) {
                var o = v[i].lastIpcObject;
                if (v[i].workspace && v[i].workspace.id === ws && o && o.at) out.push(v[i]);
            }
            return out;
        }
        function cardPos(ws) {   // coin haut-gauche de la miniature dans la fenêtre
            var i = ws - 1, row = Math.floor(i / cols), col = i % cols;
            var inRow = row === 0 ? Math.min(cols, count) : count - cols;
            var rowW = inRow * cw + (inRow - 1) * gap;
            var rows = count > cols ? 2 : 1;
            var top = (sh - (rows * (ch + 40) + (rows - 1) * gap)) / 2;
            return Qt.point((sw - rowW) / 2 + col * (cw + gap), top + row * (ch + 40 + gap));
        }

        // ── zoom : la grille entière est agrandie pour que la miniature du bureau remplisse l'écran ──
        property real z: 0          // 0 = vue d'ensemble, 1 = plein écran sur zoomWs
        property int zoomWs: 1
        function zoomTo(ws, opening) {
            zoomWs = ws;
            if (opening) { z = 1; zoomIn.restart(); }
            else zoomOut.restart();
        }
        onVisibleChanged: if (visible) { zoomTo(activeWs, true); bg.opacity = 0; bgIn.restart(); }
        NumberAnimation { id: zoomIn; target: win; property: "z"; from: 1; to: 0; duration: Theme.ms(520); easing.type: Easing.OutQuint }
        SequentialAnimation {
            id: zoomOut
            ParallelAnimation {
                NumberAnimation { target: win; property: "z"; to: 1; duration: Theme.ms(420); easing.type: Easing.InOutQuint }
                NumberAnimation { target: bg; property: "opacity"; to: 0; duration: Theme.ms(380) }
            }
            ScriptAction { script: { root.open = false; root.closing = false; win.z = 0; } }
        }

        // fond assombri (le flou est fourni par Hyprland, règle de calque « aube-overview »)
        Rectangle {
            id: bg
            anchors.fill: parent
            color: Theme.dark ? Qt.rgba(0.03, 0.04, 0.07, 0.62) : Qt.rgba(0.08, 0.09, 0.13, 0.42)
            NumberAnimation { id: bgIn; target: bg; property: "opacity"; to: 1; duration: Theme.ms(380); easing.type: Easing.OutCubic }
            MouseArea { anchors.fill: parent; onClicked: root.leave(win.activeWs) }
        }

        Item {
            id: stage
            anchors.fill: parent
            focus: root.open
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape || e.key === Qt.Key_Tab) root.leave(win.activeWs);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) root.leave(win.sel);
                else if (e.key === Qt.Key_Right) win.sel = Math.min(win.count, win.sel + 1);
                else if (e.key === Qt.Key_Left) win.sel = Math.max(1, win.sel - 1);
                else if (e.key === Qt.Key_Down) win.sel = Math.min(win.count, win.sel + win.cols);
                else if (e.key === Qt.Key_Up) win.sel = Math.max(1, win.sel - win.cols);
                else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9 && e.key - Qt.Key_0 <= win.count) root.leave(e.key - Qt.Key_0);
                else return;
                e.accepted = true;
            }

            // échelle et décalage du zoom (interpolés par z)
            readonly property point zp: win.cardPos(win.zoomWs)
            readonly property real zs: 1 + (1 / win.k - 1) * win.z
            transform: [
                Translate { x: -stage.zp.x * win.z; y: -stage.zp.y * win.z },
                Scale { origin.x: stage.zp.x * (1 - win.z); origin.y: stage.zp.y * (1 - win.z); xScale: stage.zs; yScale: stage.zs }
            ]

            Repeater {
                id: cards
                model: win.count
                Item {
                    id: card
                    required property int index
                    readonly property int ws: index + 1
                    readonly property point p: win.cardPos(ws)
                    readonly property var wins: root.open ? win.windowsOf(ws) : []
                    readonly property bool cur: ws === win.activeWs
                    readonly property bool dropHere: drag.active && drag.over === ws && drag.from !== ws
                    x: p.x; y: p.y
                    width: win.cw; height: win.ch + 40

                    // apparition en cascade pour les bureaux voisins
                    opacity: 0
                    Connections {
                        target: win
                        function onVisibleChanged() { if (win.visible) { card.opacity = card.ws === win.activeWs ? 1 : 0; cardIn.restart(); } }
                    }
                    SequentialAnimation {
                        id: cardIn
                        PauseAnimation { duration: Theme.ms(120 + Math.abs(card.ws - win.activeWs) * 40) }
                        NumberAnimation { target: card; property: "opacity"; to: 1; duration: Theme.ms(260) }
                    }

                    Item {
                        id: thumb
                        width: win.cw; height: win.ch
                        scale: (hov.containsMouse || win.sel === card.ws) && win.z === 0 ? 1.035 : 1
                        Behavior on scale { NumberAnimation { duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 2 } }

                        RoundImg { anchors.fill: parent; radius: 12 * (1 - win.z); source: win.wallpaper(); thumb: 640 }
                        MouseArea {
                            id: hov
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.sel = card.ws
                            onClicked: root.leave(card.ws)
                        }
                        // fenêtres
                        Repeater {
                            model: card.wins
                            Item {
                                id: tw
                                required property var modelData
                                readonly property var o: modelData.lastIpcObject
                                readonly property bool lifted: drag.active && drag.addr === o.address
                                x: (o.at[0] - win.sx) * win.k
                                y: (o.at[1] - win.sy) * win.k
                                width: Math.max(8, o.size[0] * win.k)
                                height: Math.max(8, o.size[1] * win.k)
                                z: o.floating ? 2 : 1
                                opacity: lifted ? 0.25 : 1
                                Behavior on opacity { NumberAnimation { duration: Theme.fast } }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 5
                                    color: Theme.win
                                    border.width: wm.containsMouse ? 2 : 1
                                    border.color: wm.containsMouse ? Theme.accent : Qt.rgba(0, 0, 0, 0.25)
                                    Image {
                                        anchors.centerIn: parent
                                        visible: !live.hasContent
                                        width: Math.min(32, parent.width * 0.4); height: width
                                        source: { var e = DesktopEntries.heuristicLookup(tw.o["class"] || ""); return e && e.icon ? Quickshell.iconPath(e.icon, true) : ""; }
                                        sourceSize: Qt.size(64, 64)
                                    }
                                }
                                ScreencopyView {
                                    id: live
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    captureSource: root.open ? tw.modelData.wayland : null
                                    live: root.open && !root.closing
                                }
                                MouseArea {
                                    id: wm
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                    preventStealing: true
                                    property point start
                                    onEntered: win.sel = card.ws
                                    onPressed: m => { start = Qt.point(m.x, m.y); }
                                    onPositionChanged: m => {
                                        if (!pressed) return;
                                        if (!drag.active && Math.abs(m.x - start.x) + Math.abs(m.y - start.y) > 6) drag.begin(tw, card.ws);
                                        if (drag.active) drag.moveTo(tw.mapToItem(stage, m.x, m.y));
                                    }
                                    onReleased: m => {
                                        if (drag.active) { drag.drop(); return; }
                                    }
                                    onClicked: {
                                        if (drag.active) return;
                                        root.hypr("hl.dsp.focus({ window = \"address:" + tw.o.address + "\" })");
                                        root.closing = true;
                                        win.zoomTo(card.ws, false);
                                    }
                                }
                            }
                        }

                        // cadre : bureau actif, sélection au clavier, cible d'un glisser
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: 14
                            color: card.dropHere ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18) : "transparent"
                            border.width: card.cur || card.dropHere ? 3 : (win.sel === card.ws ? 2 : 0)
                            border.color: card.dropHere || card.cur ? Theme.accent : Qt.rgba(1, 1, 1, 0.7)
                            opacity: 1 - win.z
                            Behavior on border.width { NumberAnimation { duration: Theme.fast } }
                            Behavior on color { ColorAnimation { duration: Theme.fast } }
                        }
                    }

                    // légende
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: win.ch + 12
                        spacing: 8
                        opacity: 1 - win.z
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20; height: 20; radius: 10
                            color: card.cur ? Theme.accent : Qt.rgba(1, 1, 1, 0.16)
                            Text { anchors.centerIn: parent; text: card.ws; color: "white"
                                font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Bold }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: card.wins.length === 0 ? Tr.s("Vide") : card.wins.length + (card.wins.length > 1 ? Tr.s(" fenêtres") : Tr.s(" fenêtre"))
                            color: Qt.rgba(1, 1, 1, 0.85)
                            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                        }
                    }
                }
            }

            // fenêtre en cours de déplacement : suit le pointeur
            Item {
                id: drag
                property bool active: false
                property string addr: ""
                property int from: 0
                property int over: 0
                property var src: null
                visible: active
                z: 100
                width: ghost.width; height: ghost.height
                function begin(item, ws) {
                    src = item; addr = item.o.address; from = ws; over = ws;
                    ghost.width = Math.min(item.width, win.cw * 0.6);
                    ghost.height = ghost.width * item.height / Math.max(1, item.width);
                    gl.captureSource = item.modelData.wayland;
                    active = true;
                    lift.restart();
                }
                function moveTo(pt) {
                    x = pt.x - width / 2; y = pt.y - height / 2;
                    over = 0;
                    for (var i = 0; i < cards.count; i++) {
                        var c = cards.itemAt(i), q = c.mapFromItem(stage, pt.x, pt.y);
                        if (q.x >= 0 && q.y >= 0 && q.x <= c.width && q.y <= c.height) { over = c.ws; break; }
                    }
                }
                function drop() {
                    if (over > 0 && over !== from) {
                        root.hypr("hl.dsp.window.move({ workspace = \"" + over + "\", window = \"address:" + addr + "\", follow = false })");
                        refresh.restart();
                    }
                    active = false; addr = ""; gl.captureSource = null;
                }
                Rectangle {
                    id: ghost
                    radius: 6
                    color: Theme.win
                    border.width: 2; border.color: Theme.accent
                    ScreencopyView { id: gl; anchors.fill: parent; anchors.margins: 2; live: drag.active }
                    // petite ombre portée
                    Rectangle { z: -1; anchors.fill: parent; anchors.margins: -6; radius: 12; color: Qt.rgba(0, 0, 0, 0.25) }
                    scale: 1
                    SequentialAnimation {
                        id: lift
                        NumberAnimation { target: ghost; property: "scale"; from: 0.85; to: 1.08; duration: Theme.ms(200); easing.type: Easing.OutCubic }
                        NumberAnimation { target: ghost; property: "scale"; to: 1; duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 2 }
                    }
                }
            }
            Timer { id: refresh; interval: 120; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); } }
        }

        // aide en bas
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 34
            text: Tr.s("Clic : aller au bureau  ·  Glisser une fenêtre : la déplacer  ·  Échap : fermer")
            color: Qt.rgba(1, 1, 1, 0.55)
            opacity: 1 - win.z
            font.family: Theme.font; font.pixelSize: 12
        }
    }
}
