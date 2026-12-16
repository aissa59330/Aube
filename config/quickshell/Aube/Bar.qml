// Barre flottante fine : logo, bureaux en points, appli active | date et heure | wifi, son, batterie.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Bluetooth

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool full: Config.s.barStyle === "pleine"
        anchors { top: true; left: true; right: true }
        margins { top: full ? 0 : 6; left: full ? 0 : 14; right: full ? 0 : 14 }
        implicitHeight: Config.s.barHeight
        exclusiveZone: Config.s.barHeight
        color: "transparent"
        WlrLayershell.namespace: "aube-bar"

        readonly property var mon: Hyprland.monitorFor(win.screen)
        readonly property int activeWs: mon && mon.activeWorkspace ? mon.activeWorkspace.id : 1

        function busy(id) {
            var v = Hyprland.workspaces.values;
            for (var i = 0; i < v.length; i++)
                if (v[i].id === id) return (v[i].toplevels ? v[i].toplevels.values.length : 0) > 0;
            return false;
        }
        function goWs(id) {
            Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = \"" + id + "\" })"]);
        }
        readonly property int wsCount: {
            var n = Config.s.barWorkspaces, v = Hyprland.workspaces.values;
            for (var i = 0; i < v.length; i++) if (v[i].id > n && v[i].id <= 10) n = v[i].id;
            return Math.max(n, activeWs > 0 && activeWs <= 10 ? activeWs : 0);
        }
        readonly property string appName: {
            var t = ToplevelManager.activeToplevel;
            if (!t || !t.appId) return "";
            var e = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(t.appId) : DesktopEntries.byId(t.appId);
            return e && e.name ? e.name : t.appId;
        }

        Rectangle {
            id: barBg
            width: parent.width; height: parent.height
            radius: win.full ? 0 : Math.round(height * 0.35)
            color: Theme.bar
            border.width: win.full ? 0 : 1
            border.color: Theme.barLine
            Behavior on color { ColorAnimation { duration: 600 } }
            Behavior on radius { NumberAnimation { duration: Theme.ms(250) } }
            Rectangle { visible: win.full; anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.barLine }

            // ── partage de la place entre l'heure et les icônes de droite ──
            //   sinon cours, concentration et musique débordent sur l'heure et se chevauchent.
            //   fit 0 : tout tient · 1 : titre du cours raccourci à la place libre · 2 : cours = heure seule + titre de la musique raccourci · 3 : cours caché
            readonly property real roomR: rightRow.x - 14 - (clockHit.x + clockHit.width) - 10
            readonly property real needF: Focus.active ? frow.implicitWidth + 16 + 6 : 0
            readonly property real needM: media.show ? media.fullW : 0
            readonly property real needE: edt.show ? edt.fullW + 6 : 0
            readonly property real needEc: edt.show ? edt.shortW + 6 : 0
            readonly property int fit: roomR >= needF + needM + needE ? 0
                : roomR >= needF + needM + needEc ? 1
                : roomR >= needF + needEc + (media.show ? 35 + 80 : 0) ? 2 : 3

            // entrée au démarrage : la barre descend en fondu
            opacity: 0
            Component.onCompleted: enter.start()
            ParallelAnimation {
                id: enter
                NumberAnimation { target: barBg; property: "opacity"; from: 0; to: 1; duration: Theme.ms(450); easing.type: Easing.OutCubic }
                NumberAnimation { target: barBg; property: "y"; from: -barBg.height - 8; to: 0; duration: Theme.ms(650); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }

            // ── gauche ──
            Row {
                id: leftRow
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                BarIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    filled: true
                    color: Theme.accent
                    active: Ui.settings
                    onClicked: Ui.toggleSettings()
                    d: "M12 2c-.9 2.2-1.5 3.6-2.4 5.6.6.6 1.3 1.3 2.4 2.1-1.2-.5-2-1-2.6-1.5C8.2 10.9 6.4 14.4 3 20.5c2.6-1.5 4.6-2.4 6.5-2.8-.1-.4-.1-.8-.1-1.2 0-2.1 1.2-3.8 2.6-3.7 1.4.1 2.5 2 2.5 4.1 0 .4-.1.7-.1 1 1.8.5 3.8 1.3 6.4 2.6-.5-1-1-1.8-1.4-2.6-.8-.6-1.6-1.4-3.2-2.2 1.1.3 1.9.6 2.5 1C16.6 11.5 15.5 8 12 2z"
                }

                // bureaux : une pastille « liquide » qui s'étire vers le bureau choisi puis se resserre
                Item {
                    id: ws
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property int slot: 16
                    width: win.wsCount * slot - 10; height: 6
                    readonly property real target: (Math.max(1, Math.min(win.activeWs, win.wsCount)) - 1) * slot
                    property real lastT: target
                    property bool goRight: true
                    property real l: target - 6
                    property real r: target + 12
                    onTargetChanged: { goRight = target > lastT; lastT = target; l = target - 6; r = target + 12; }
                    Behavior on l { NumberAnimation { duration: ws.goRight ? Theme.ms(460) : Theme.ms(230); easing.type: Easing.OutCubic } }
                    Behavior on r { NumberAnimation { duration: ws.goRight ? Theme.ms(230) : Theme.ms(460); easing.type: Easing.OutCubic } }

                    Repeater {
                        model: win.wsCount
                        Rectangle {
                            required property int index
                            readonly property int wid: index + 1
                            readonly property bool used: win.busy(wid)
                            x: index * ws.slot
                            width: 6; height: 6; radius: 3
                            color: Theme.barDim
                            opacity: dm.containsMouse ? 1 : (used ? 0.9 : 0.4)
                            scale: dm.containsMouse ? 1.35 : (used ? 1 : 0.85)
                            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                            Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                            // zone cliquable : toute la hauteur de la barre et tout l'espace jusqu'au point voisin
                            MouseArea { id: dm; anchors.centerIn: parent; width: ws.slot; height: win.height; hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor; onClicked: win.goWs(parent.wid) }
                        }
                    }
                    Rectangle {
                        x: ws.l; width: Math.max(6, ws.r - ws.l); height: 6; radius: 3
                        color: Theme.accent
                        // reflet qui suit le mouvement
                        Rectangle { anchors.fill: parent; radius: 3; color: "white"; opacity: Math.min(0.35, Math.abs(ws.r - ws.l - 18) / 60) }
                    }
                }

                Text {
                    id: appTxt
                    visible: Config.s.barApp
                    anchors.verticalCenter: parent.verticalCenter
                    text: win.appName
                    color: Theme.barDim
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, Countdown.shown ? 160 : 260)
                    onTextChanged: appIn.restart()
                    ParallelAnimation {
                        id: appIn
                        NumberAnimation { target: appTxt; property: "opacity"; from: 0; to: 1; duration: Theme.ms(260) }
                        NumberAnimation { target: appTxt; property: "anchors.verticalCenterOffset"; from: 5; to: 0; duration: Theme.ms(320); easing.type: Easing.OutCubic }
                    }
                }
            }
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: e => Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = \"" + (e.angleDelta.y > 0 ? "e-1" : "e+1") + "\" })"])
            }

            // ── centre : date et heure ──
            SystemClock { id: clock; precision: Config.s.barSeconds ? SystemClock.Seconds : SystemClock.Minutes }
            // clic sur l'heure : centre de contrôle
            Rectangle {
                id: clockHit
                anchors.centerIn: clockRow
                width: clockRow.width + 20; height: win.height - 6; radius: height / 2
                color: Ui.popup === "cc" ? Theme.accent : Theme.barFg
                opacity: Ui.popup === "cc" ? 0.18 : (cma.containsMouse ? 0.08 : 0)
                scale: Ui.popup === "cc" || cma.containsMouse ? 1 : 0.85
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                Behavior on scale { NumberAnimation { duration: Theme.ms(240); easing.type: Easing.OutCubic } }
                // clic : centre de contrôle ; clic droit : minuteur
                MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: m => {
                        if (m.button === Qt.RightButton) { Ui.originX = clockHit.mapToItem(null, clockHit.width / 2, 0).x + (win.full ? 0 : 14); Ui.toggle("timer"); }
                        else { Ui.originX = -1; Ui.toggle("cc"); }
                    } }
            }

            // ── minuteur : anneau + temps restant, à gauche juste après le nom de l'appli ──
            //   clic : menu ; clic milieu : pause ; molette : ± 1 min
            Item {
                id: cdPill
                anchors.left: leftRow.right; anchors.leftMargin: Countdown.shown ? 10 : 0
                anchors.verticalCenter: parent.verticalCenter
                height: win.height - 6
                width: Countdown.shown ? cdRow.implicitWidth + 16 : 0
                opacity: Countdown.shown ? 1 : 0
                visible: width > 1
                clip: true
                Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.med } }
                readonly property bool course: Countdown.courseMode
                readonly property int secs: course ? Countdown.courseLeft : Countdown.left
                readonly property color tint: course ? (secs <= 300 ? Theme.ok : Theme.accent)
                    : Countdown.paused ? Theme.barDim : (Countdown.left <= 10 ? Theme.warn : Theme.accent)
                Rectangle {
                    anchors.fill: parent; radius: height / 2
                    color: cdPill.tint
                    opacity: Ui.popup === "timer" ? 0.24 : (cdma.containsMouse ? 0.22 : 0.14)
                    Behavior on color { ColorAnimation { duration: Theme.med } }
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                }
                Row {
                    id: cdRow
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Canvas {
                        id: cdRing
                        width: 14; height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        property real p: cdPill.course ? Countdown.courseProgress : Countdown.progress
                        property color c: cdPill.tint
                        onPChanged: requestPaint()
                        onCChanged: requestPaint()
                        onPaint: {
                            var g = getContext("2d");
                            g.reset();
                            g.lineWidth = 2.2; g.lineCap = "round";
                            g.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.25);
                            g.beginPath(); g.arc(7, 7, 5.5, 0, 2 * Math.PI); g.stroke();
                            // ce qui reste : l'arc se vide au fil du temps
                            g.strokeStyle = c;
                            g.beginPath(); g.arc(7, 7, 5.5, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * Math.max(0.02, 1 - p)); g.stroke();
                        }
                    }
                    // en cours : « fin dans » discret devant le temps
                    Text {
                        visible: cdPill.course
                        anchors.verticalCenter: parent.verticalCenter
                        text: Tr.s("Fin du cours")
                        color: Theme.barFg; opacity: 0.6
                        font.family: Theme.font; font.pixelSize: 12
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Countdown.fmt(cdPill.secs)
                        color: Theme.barFg; opacity: Countdown.paused ? 0.6 : 1
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                    }
                }
                MouseArea {
                    id: cdma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: m => {
                        if (m.button === Qt.MiddleButton) { if (!cdPill.course) Countdown.pause(); return; }
                        // mode cours : la journée ; minuteur : son menu
                        Ui.originX = cdPill.mapToItem(null, cdPill.width / 2, 0).x + (win.full ? 0 : 14);
                        Ui.toggle(cdPill.course ? "edt" : "timer");
                    }
                    onWheel: w => { if (!cdPill.course) Countdown.add(w.angleDelta.y > 0 ? 60 : -60); }
                }
            }
            Row {
                id: clockRow
                anchors.centerIn: parent
                spacing: 6
                scale: cma.pressed ? 0.94 : 1
                Behavior on scale { NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                Text {
                    visible: Config.s.barDate
                    anchors.verticalCenter: parent.verticalCenter
                    text: clock.date.toLocaleDateString(Tr.locale, "ddd d MMM")
                    color: Theme.barDim
                    font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                }
                Roll {
                    id: time
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatTime(clock.date, Config.s.barSeconds ? "hh:mm:ss" : "hh:mm")
                    color: Theme.barFg
                }
                // pastille : notifications non lues (ou « ne pas déranger »)
                // « ne pas déranger » : une petite lune (avant : un point gris qu'on confondait avec les notifications)
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Config.s.dnd ? 13 : 0; height: 13
                    clip: width < 13
                    Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                    Icon {
                        anchors.centerIn: parent; size: 13; color: Theme.barDim
                        d: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
                        scale: Config.s.dnd ? 1 : 0
                        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                    }
                }
                // notifications non lues : un compteur
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Ui.unread > 0 ? badge.width : 0; height: 16
                    Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                    Rectangle {
                        id: badge
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(16, cnt.implicitWidth + 9); height: 16; radius: 8
                        color: Config.s.dnd ? Theme.barDim : Theme.accent
                        scale: Ui.unread > 0 ? 1 : 0
                        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                        Text { id: cnt; anchors.centerIn: parent; text: Ui.unread > 9 ? "9+" : Ui.unread
                            color: "#ffffff"; font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold }
                    }
                }
            }

            // ── emploi du temps : cours en cours ou prochain cours de la journée ; clic = la journée ──
            Item {
                id: edt
                anchors.right: focusPill.visible ? focusPill.left : focusPill.right
                anchors.rightMargin: focusPill.visible ? 6 : 0
                anchors.verticalCenter: parent.verticalCenter
                height: win.height - 6
                readonly property var ev: Schedule.current || Schedule.next
                readonly property bool show: ev !== null && Config.s.barEdt !== false
                readonly property bool shown: show && barBg.fit < 3
                // heure (début du prochain cours, ou « → fin » du cours en cours), puis titre, puis salle
                readonly property string tTime: !ev ? "" : Schedule.current ? "→ " + Schedule.hm(ev.end) : Schedule.hm(ev.start)
                readonly property string tTitle: ev ? Schedule.short(ev.title) : ""
                readonly property string tRoom: ev && ev.room ? ev.room.split(",")[0] : ""
                TextMetrics { id: emC; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; text: edt.tTime }
                TextMetrics { id: emT; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium; text: edt.tTitle }
                TextMetrics { id: emR; font.family: Theme.font; font.pixelSize: 12; text: edt.tRoom }
                // adaptatif : le titre prend toute la place libre (jusqu'à 240 px), la salle part en premier,
                // et sous 70 px de titre il ne reste que l'heure
                readonly property real baseW: 16 + 13 + 6 + emC.advanceWidth
                readonly property real titleMax: Math.min(Math.ceil(emT.advanceWidth) + 2, 240)
                readonly property real roomW: tRoom ? 6 + emR.advanceWidth : 0
                readonly property real fullW: baseW + (tTitle ? 6 + titleMax : 0) + roomW
                readonly property real shortW: baseW
                readonly property real avail: barBg.fit === 0 ? fullW
                    : barBg.fit === 1 ? barBg.roomR - barBg.needF - barBg.needM - 6 : shortW
                readonly property bool withRoom: avail >= fullW
                readonly property real titleW: !tTitle ? 0 : Math.min(titleMax, avail - baseW - 6 - (withRoom ? roomW : 0))
                readonly property bool compact: titleW < Math.min(titleMax, 70)
                width: shown ? Math.ceil(compact ? shortW : baseW + 6 + titleW + (withRoom ? roomW : 0)) : 0
                opacity: shown ? 1 : 0
                visible: width > 1
                clip: true
                Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.med } }
                Rectangle {
                    anchors.fill: parent; radius: height / 2
                    color: Ui.popup === "edt" ? Theme.accent : Theme.barFg
                    opacity: Ui.popup === "edt" ? 0.18 : (ema.containsMouse ? 0.08 : 0)
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                }
                Row {
                    id: erow
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Icon { anchors.verticalCenter: parent.verticalCenter; size: 13
                        color: Schedule.current ? Theme.accent : Theme.barFg
                        d: "M4 6h16v14H4zM4 10h16M8 3v5M16 3v5" }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: edt.tTime
                        color: Theme.barFg; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !edt.compact
                        width: Math.max(0, Math.ceil(edt.titleW)); elide: Text.ElideRight
                        text: edt.tTitle
                        color: Theme.barFg; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !edt.compact && edt.withRoom && text !== ""
                        text: edt.tRoom
                        color: Theme.barFg; opacity: 0.6; font.family: Theme.font; font.pixelSize: 12
                    }
                }
                MouseArea {
                    id: ema; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { Ui.originX = edt.mapToItem(null, edt.width / 2, 0).x + (win.full ? 0 : 14); Ui.toggle("edt"); }
                }
            }

            // ── concentration : anneau de progression + temps restant ──
            Item {
                id: focusPill
                anchors.right: media.left; anchors.rightMargin: media.visible ? 6 : 14
                anchors.verticalCenter: parent.verticalCenter
                height: win.height - 6
                width: Focus.active ? frow.implicitWidth + 16 : 0
                opacity: Focus.active ? 1 : 0
                visible: width > 1
                clip: true
                Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.med } }
                Rectangle {
                    anchors.fill: parent; radius: height / 2
                    color: Focus.pause ? Theme.ok : Theme.accent
                    opacity: fma.containsMouse ? 0.22 : 0.14
                    Behavior on color { ColorAnimation { duration: Theme.med } }
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                }
                Row {
                    id: frow
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Canvas {
                        id: focusRing
                        width: 14; height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        property real p: Focus.progress
                        property color c: Focus.pause ? Theme.ok : Theme.accent
                        onPChanged: requestPaint()
                        onCChanged: requestPaint()
                        onPaint: {
                            var g = getContext("2d");
                            g.reset();
                            g.lineWidth = 2.2; g.lineCap = "round";
                            g.strokeStyle = Qt.rgba(c.r, c.g, c.b, 0.25);
                            g.beginPath(); g.arc(7, 7, 5.5, 0, 2 * Math.PI); g.stroke();
                            g.strokeStyle = c;
                            g.beginPath(); g.arc(7, 7, 5.5, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * Math.max(0.02, p)); g.stroke();
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (Focus.pause ? Tr.s("Pause ") : "") + Focus.fmt(Focus.left)
                        color: Theme.barFg
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                    }
                }
                MouseArea {
                    id: fma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    // clic : centre de contrôle ; clic milieu : passer à la phase suivante
                    onClicked: m => { if (m.button === Qt.MiddleButton) Focus.skip(); else { Ui.originX = -1; Ui.toggle("cc"); } }
                }
            }

            // ── musique : pochette + titre, à gauche des icônes ──
            Item {
                id: media
                anchors.right: rightRow.left; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: win.height - 6
                readonly property bool show: Player.has && Config.s.barMedia !== false
                // mini-jaquette : carrée aux coins légèrement arrondis, au début de la pastille
                readonly property bool hasArt: Player.art !== "" && coverImg.ready
                readonly property real artW: hasArt ? artSize + 7 - 4 : 0
                readonly property real artSize: height - 4
                // 35 = marges + égaliseur ; le titre se raccourcit quand la place manque (barBg.fit)
                // avec les paroles (double-clic) : largeur fixe de 170 px, pour que la pastille ne bouge pas à chaque mot
                readonly property real capTxt: Lyrics.active ? 170 : 200
                readonly property real fullW: (Lyrics.active ? capTxt : Math.min(mtxt.implicitWidth, capTxt)) + 35 + artW
                readonly property real maxTxt: barBg.fit < 2 ? capTxt
                    : Math.max(40, Math.min(capTxt, barBg.roomR - barBg.needF - (barBg.fit === 2 ? barBg.needEc : 0) - 35 - artW))
                width: show ? mrow.implicitWidth + 16 : 0
                opacity: show ? 1 : 0
                visible: width > 1
                clip: true
                Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }
                Behavior on opacity { NumberAnimation { duration: Theme.med } }
                Rectangle {
                    anchors.fill: parent; radius: height / 2
                    color: Ui.popup === "media" ? Theme.accent : Theme.barFg
                    opacity: Ui.popup === "media" ? 0.18 : (mma.containsMouse ? 0.08 : 0)
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                }
                Row {
                    id: mrow
                    x: media.hasArt ? 4 : 8; anchors.verticalCenter: parent.verticalCenter
                    spacing: 7
                    Item {
                        visible: media.hasArt
                        width: media.artSize; height: media.artSize
                        anchors.verticalCenter: parent.verticalCenter
                        RoundImg {
                            id: coverImg
                            anchors.fill: parent; radius: 4; thumb: 64
                            source: Player.art
                        }
                        // contour très léger pour détacher la jaquette du fond de la barre
                        Rectangle { anchors.fill: parent; radius: 4; color: "transparent"; border.width: 1; border.color: Theme.barLine }
                    }
                    // en pause : une note de musique (les trois barres au repos ressemblaient à « … »)
                    Icon {
                        visible: !Player.playing
                        anchors.verticalCenter: parent.verticalCenter
                        size: 12; color: Theme.barDim
                        d: "M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM21 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z"
                    }
                    // égaliseur : trois barres qui dansent pendant la lecture
                    Row {
                        visible: Player.playing
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Repeater {
                            model: 3
                            Rectangle {
                                required property int index
                                width: 2.5; radius: 1.25
                                anchors.verticalCenter: parent.verticalCenter
                                color: Theme.accent
                                property real h: 4
                                height: h
                                SequentialAnimation on h {
                                    running: Player.playing && Theme.anim; loops: Animation.Infinite
                                    onRunningChanged: if (!running) h = 4
                                    NumberAnimation { to: 11 - index * 2; duration: 260 + index * 90; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 3 + index; duration: 300 + index * 70; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 9; duration: 240 + index * 50; easing.type: Easing.InOutSine }
                                    NumberAnimation { to: 4; duration: 280; easing.type: Easing.InOutSine }
                                }
                            }
                        }
                    }
                    Text {
                        id: mtxt
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !Lyrics.active
                        text: Player.title + (Player.artist ? "  ·  " + Player.artist : "")
                        width: Math.min(implicitWidth, media.maxTxt); elide: Text.ElideRight
                        color: Player.playing ? Theme.barFg : Theme.barDim
                        Behavior on color { ColorAnimation { duration: Theme.med } }
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                        onTextChanged: if (Theme.anim) mIn.restart()
                        ParallelAnimation {
                            id: mIn
                            NumberAnimation { target: mtxt; property: "opacity"; from: 0; to: 1; duration: Theme.ms(260) }
                            NumberAnimation { target: mtxt; property: "anchors.verticalCenterOffset"; from: 6; to: 0; duration: Theme.ms(340); easing.type: Easing.OutCubic }
                        }
                    }
                    // paroles mot par mot : les mots déjà chantés, puis le nouveau mot qui glisse vers le haut
                    Item {
                        visible: Lyrics.active
                        width: media.maxTxt; height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        Text {
                            id: lPre
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, Math.max(0, parent.width - lLast.implicitWidth - 4)); elide: Text.ElideLeft
                            text: Lyrics.pre
                            color: Player.playing ? Theme.barFg : Theme.barDim
                            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                        }
                        Text {
                            id: lLast
                            x: lPre.text ? lPre.width + 4 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: Lyrics.last
                            color: Player.playing ? Theme.barFg : Theme.barDim
                            font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium
                        }
                        Connections {
                            target: Lyrics
                            function onWordKeyChanged() { if (Theme.anim && Lyrics.active) wordIn.restart(); }
                        }
                        ParallelAnimation {
                            id: wordIn
                            NumberAnimation { target: lLast; property: "opacity"; from: 0; to: 1; duration: Theme.ms(220) }
                            NumberAnimation { target: lLast; property: "anchors.verticalCenterOffset"; from: 8; to: 0; duration: Theme.ms(320); easing.type: Easing.OutCubic }
                        }
                    }
                }
                MouseArea {
                    id: mma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    // clic : le lecteur · double-clic : titre ↔ paroles · clic molette : lecture / pause
                    onClicked: m => {
                        if (m.button === Qt.MiddleButton) { Player.toggle(); return; }
                        if (oneClick.running) { oneClick.stop(); Lyrics.toggle(); } else oneClick.restart();
                    }
                    Timer {
                        id: oneClick; interval: 260
                        onTriggered: { Ui.originX = media.mapToItem(null, media.width / 2, 0).x + (win.full ? 0 : 14); Ui.toggle("media"); }
                    }
                    onWheel: w => w.angleDelta.y > 0 ? Player.prev() : Player.next()
                }
            }

            // ── droite : wifi, son, batterie ──
            Row {
                id: rightRow
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12

                BarIcon {
                    id: wifi
                    active: Ui.popup === "wifi"
                    onClicked: Ui.toggle("wifi")
                    property bool online: true
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.barFg
                    opacity: online ? 1 : 0.4
                    d: "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01"
                    Process {
                        id: netProc
                        command: ["nmcli", "-t", "-f", "STATE", "general"]
                        stdout: StdioCollector { onStreamFinished: wifi.online = text.trim().indexOf("connected") === 0 }
                    }
                    Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: netProc.running = true }
                }

                BarIcon {
                    id: bt
                    active: Ui.popup === "bt"
                    onClicked: Ui.toggle("bt")
                    readonly property var adapter: Bluetooth.defaultAdapter
                    readonly property bool on: adapter ? adapter.enabled : false
                    readonly property bool linked: on && adapter.devices.values.some(function (d) { return d.connected; })
                    anchors.verticalCenter: parent.verticalCenter
                    color: linked ? Theme.accent : Theme.barFg
                    opacity: on ? 1 : 0.4
                    d: "M7 7l10 10-5 5V2l5 5L7 17"
                }

                BarIcon {
                    id: vol
                    wheelable: true
                    // menu Son : volume, sorties, et pour les AirPods leur batterie et le contrôle du bruit
                    onClicked: Ui.toggle("sound")
                    onWheel: w => { if (vol.sink && vol.sink.audio)
                        vol.sink.audio.volume = Math.max(0, Math.min(1, vol.sink.audio.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05))) }
                    readonly property var sink: Pipewire.defaultAudioSink
                    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
                    PwObjectTracker { objects: [vol.sink] }
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.barFg
                    readonly property real level: sink && sink.audio ? sink.audio.volume : 0
                    d: Output.icon(level, muted)      // AirPods, casque ou haut-parleur

                }

                // batterie des AirPods, collée à leur icône (4 px au lieu de l'espacement de la rangée)
                Item {
                    visible: Output.isPods && Output.battery >= 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: podTxt.implicitWidth - 8; height: podTxt.implicitHeight
                    Text {
                        id: podTxt
                        x: -8
                        text: Output.battery + "%"
                        color: Output.battery <= 20 ? Theme.red : Theme.barFg
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                    }
                }

                Row {
                    id: batt
                    readonly property var dev: UPower.displayDevice
                    readonly property bool has: dev !== null && dev !== undefined && dev.isPresent
                    readonly property real pct: has ? (dev.percentage <= 1 ? dev.percentage : dev.percentage / 100) : 0
                    readonly property bool charging: has && dev.state === UPowerDeviceState.Charging
                    readonly property bool ac: has && !UPower.onBattery     // branché (en charge ou batterie pleine)
                    visible: has
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter
                    Canvas {
                        id: ring
                        width: 14; height: 14
                        anchors.verticalCenter: parent.verticalCenter
                        property real p: batt.pct
                        Behavior on p { NumberAnimation { duration: Theme.slow * 2; easing.type: Easing.OutCubic } }
                        property color c: batt.pct < 0.15 && !batt.charging ? Theme.red : Theme.ok
                        property color bg: Theme.barDim
                        // branché : un petit éclair (pas d'animation en boucle, la barre reste au repos)
                        Icon {
                            anchors.centerIn: parent
                            size: 8; filled: true; color: Theme.ok
                            d: "M13 2L3 14h9l-1 8 10-12h-9z"
                            scale: batt.ac ? 1 : 0
                            Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                        }
                        onPChanged: requestPaint()
                        onCChanged: requestPaint()
                        onBgChanged: requestPaint()
                        onPaint: {
                            var g = getContext("2d");
                            g.reset();
                            g.lineWidth = 2.6;
                            g.strokeStyle = Qt.rgba(bg.r, bg.g, bg.b, 0.35);
                            g.beginPath(); g.arc(7, 7, 5.4, 0, Math.PI * 2); g.stroke();
                            g.strokeStyle = c;
                            g.beginPath(); g.arc(7, 7, 5.4, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * p); g.stroke();
                        }
                    }
                    Text {
                        visible: Config.s.barPercent
                        anchors.verticalCenter: parent.verticalCenter
                        text: Math.round(batt.pct * 100) + "%"
                        color: Theme.barFg
                        font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }
    }
}
