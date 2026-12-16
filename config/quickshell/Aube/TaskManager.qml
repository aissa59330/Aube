// Gestionnaire des tâches (page des Réglages), comme sur Windows :
//   processeur et mémoire avec leur courbe, puis les applis (processus regroupés) et « Fin de tâche ».
// Les mesures viennent de ~/.local/bin/aube-tasks, lancé seulement quand la page est ouverte.
import QtQuick
import Quickshell
import Quickshell.Io

Column {
    id: tm
    spacing: 24
    width: parent ? parent.width : 600

    property var d: null                 // dernière mesure
    property var cpuHist: []
    property var memHist: []
    property string sortBy: "cpu"        // cpu · mem · name
    property string query: ""
    property string askKey: ""           // appli dont on confirme la fin de tâche
    readonly property int histLen: 60

    function gb(mo) { return (mo / 1024).toLocaleString(Tr.locale, "f", 1) + " Go"; }
    function mo(v) { return v >= 1024 ? gb(v) : v + " Mo"; }
    function pct(v) { return v.toLocaleString(Tr.locale, "f", v < 10 ? 1 : 0) + " %"; }
    // l'entrée de menu de l'appli : par la classe de sa fenêtre, puis par son nom sous plusieurs formes
    //   (« Rider.Backend » → « rider », « clion » → « jetbrains-clion »…)
    property var entryCache: ({})
    function entry(a) {
        var k = a.key + "|" + (a.win || "");
        if (k in entryCache) return entryCache[k];
        var base = a.key.replace(/\.(py|sh|js)$/, "");
        var tries = [a.win, base, a.name, base.split(/[.\-_ ]/)[0], "jetbrains-" + base.toLowerCase(), base.toLowerCase()];
        var e = null;
        for (var i = 0; i < tries.length && !e; i++) if (tries[i]) e = DesktopEntries.heuristicLookup(tries[i]);
        entryCache[k] = e;
        return e;
    }
    function nameOf(a) {
        var e = entry(a);
        if (e && e.name) return e.name;
        var n = a.key.replace(/\.(py|sh|js)$/, "");
        return n.charAt(0).toUpperCase() + n.slice(1);
    }
    // icône : celle de l'appli, sinon une icône du thème portant son nom, sinon une icône générique
    function iconOf(a) {
        var e = entry(a);
        if (e && e.icon) return Quickshell.iconPath(e.icon, true) || Quickshell.iconPath("application-x-executable", true);
        var base = a.key.replace(/\.(py|sh|js)$/, "").toLowerCase();
        return Quickshell.iconPath(base, true) || Quickshell.iconPath(a.essential ? "preferences-system" : "application-x-executable", true);
    }

    readonly property var apps: {
        if (!d) return [];
        var q = query.toLowerCase(), list = d.apps.slice();
        if (q) list = list.filter(function (a) { return (a.key + " " + a.name + " " + tm.nameOf(a)).toLowerCase().indexOf(q) >= 0; });
        if (sortBy === "mem") list.sort(function (a, b) { return b.mem - a.mem; });
        else if (sortBy === "name") list.sort(function (a, b) { return tm.nameOf(a).localeCompare(tm.nameOf(b)); });
        else list.sort(function (a, b) { return b.cpu - a.cpu || b.mem - a.mem; });
        // comme Windows : d'abord les applis qui ont une fenêtre, puis les processus en arrière-plan
        var w = list.filter(function (a) { return a.win; }), b = list.filter(function (a) { return !a.win; });
        return w.concat(b.slice(0, 30));
    }
    readonly property int winCount: apps.filter(function (a) { return a.win; }).length

    function endTask(a) {
        Quickshell.execDetached(["kill", "-TERM"].concat(a.pids.map(String)));
        askKey = "";
    }

    // mesure seulement quand la fenêtre des Réglages est ouverte (la page reste chargée une fois fermée)
    Process {
        running: Ui.settings
        command: [Quickshell.env("HOME") + "/.local/bin/aube-tasks", "2"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    var v = JSON.parse(line);
                    tm.d = v;
                    var c = tm.cpuHist.concat([v.cpu]), m = tm.memHist.concat([100 * v.mem[0] / Math.max(1, v.mem[1])]);
                    tm.cpuHist = c.slice(-tm.histLen); tm.memHist = m.slice(-tm.histLen);
                } catch (e) {}
            }
        }
    }

    // ── vue d'ensemble : processeur, mémoire, processus ──
    Row {
        width: parent.width; spacing: 12
        Repeater {
            model: [
                { t: Tr.s("Processeur"), v: tm.d ? tm.pct(tm.d.cpu) : "…", s: tm.d ? tm.d.ncpu + " " + Tr.s("cœurs") : "", h: "cpu", c: Theme.accent },
                { t: Tr.s("Mémoire"), v: tm.d ? tm.pct(100 * tm.d.mem[0] / tm.d.mem[1]) : "…",
                  s: tm.d ? tm.gb(tm.d.mem[0]) + " / " + tm.gb(tm.d.mem[1]) : "", h: "mem", c: "#c46fb0" },
                { t: Tr.s("Processus"), v: tm.d ? String(tm.d.procs) : "…",
                  s: tm.d && tm.d.swap[1] > 0 ? Tr.s("Échange") + " " + tm.gb(tm.d.swap[0]) : "", h: "", c: Theme.dim }
            ]
            Rectangle {
                id: tile
                required property var modelData
                width: (tm.width - 24) / 3; height: 118; radius: 12
                color: Theme.card; border.width: 1; border.color: Theme.line
                Column {
                    x: 16; y: 14; spacing: 2
                    Text { text: tile.modelData.t; color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
                    Text { text: tile.modelData.v; color: Theme.fg; font.family: Theme.font; font.pixelSize: 24; font.weight: Font.DemiBold
                        font.features: { "tnum": 1 } }
                    Text { text: tile.modelData.s; color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                }
                // courbe des 2 dernières minutes
                Canvas {
                    id: spark
                    visible: tile.modelData.h !== ""
                    anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                    anchors.margins: 1; height: 34
                    readonly property var pts: tile.modelData.h === "cpu" ? tm.cpuHist : tile.modelData.h === "mem" ? tm.memHist : []
                    onPtsChanged: requestPaint()
                    onPaint: {
                        var g = getContext("2d"); g.reset();
                        var p = pts; if (p.length < 2) return;
                        var w = width, h = height, step = w / (tm.histLen - 1), x0 = w - (p.length - 1) * step;
                        g.beginPath();
                        for (var i = 0; i < p.length; i++) {
                            var x = x0 + i * step, y = h - 2 - (h - 4) * Math.min(100, p[i]) / 100;
                            if (i === 0) g.moveTo(x, y); else g.lineTo(x, y);
                        }
                        g.strokeStyle = tile.modelData.c; g.lineWidth = 1.5; g.stroke();
                        g.lineTo(w, h); g.lineTo(x0, h); g.closePath();
                        g.fillStyle = Qt.rgba(tile.modelData.c.r, tile.modelData.c.g, tile.modelData.c.b, 0.12); g.fill();
                    }
                }
            }
        }
    }

    // ── recherche et tri ──
    Item {
        width: parent.width; height: 34
        Rectangle {
            width: 260; height: 34; radius: 9; color: Theme.win2
            border.width: tq.activeFocus ? 1.5 : 0; border.color: Theme.accent
            Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; size: 14; color: Theme.dim
                d: "M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M21 21l-5-5" }
            TextInput {
                id: tq
                x: 33; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter
                color: Theme.fg; selectionColor: Theme.accent; clip: true
                font.family: Theme.font; font.pixelSize: 13
                onTextChanged: tm.query = text
                Text { visible: !tq.text; text: Tr.s("Rechercher une appli"); color: Theme.dim; font: tq.font }
            }
        }
        SSeg {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            itemWidth: 96; current: tm.sortBy; onPicked: v => tm.sortBy = v
            options: [{ label: Tr.s("Processeur"), value: "cpu" }, { label: Tr.s("Mémoire"), value: "mem" }, { label: Tr.s("Nom"), value: "name" }]
        }
    }

    // ── les applis ──
    Column {
        width: parent.width; spacing: 8
        Text {
            visible: false; text: ""
            color: Theme.dim; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 0.6
        }
        Rectangle {
            width: parent.width; height: list.implicitHeight + 8; radius: 12
            color: Theme.card; border.width: 1; border.color: Theme.line
            Column {
                id: list
                y: 4; width: parent.width
                // en-tête des colonnes
                Item {
                    width: parent.width; height: 30
                    Text { x: 50; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Nom")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                    Text { x: parent.width - 300; width: 70; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter
                        text: Tr.s("Processeur"); color: tm.sortBy === "cpu" ? Theme.accent : Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                    Text { x: parent.width - 215; width: 80; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter
                        text: Tr.s("Mémoire"); color: tm.sortBy === "mem" ? Theme.accent : Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                }
                Text {
                    visible: !tm.d
                    x: 16; height: 40; verticalAlignment: Text.AlignVCenter
                    text: Tr.s("Mesure en cours…"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
                }
                Repeater {
                    model: tm.apps
                    Item {
                        id: arow
                        required property var modelData
                        required property int index
                        readonly property bool ask: tm.askKey === modelData.key
                        // titre de section avant la première appli et avant le premier processus en arrière-plan
                        readonly property bool head: index === 0 || index === tm.winCount
                        readonly property real hdr: head ? 34 : 0
                        width: list.width; height: 42 + hdr
                        Text {
                            visible: arow.head; x: 16; y: 12
                            text: (arow.modelData.win ? Tr.s("Applications") + " · " + tm.winCount
                                                      : Tr.s("Processus en arrière-plan") + " · " + (tm.apps.length - tm.winCount)).toUpperCase()
                            color: Theme.dim; font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.6
                        }
                        Rectangle { x: 4; y: arow.hdr; width: parent.width - 8; height: 42; radius: 8
                            color: ama.hovered || arow.ask ? Theme.hover : "transparent" }
                        Rectangle { visible: arow.index > 0; x: 16; width: parent.width - 32; height: 1; color: Theme.line }
                        // icône (ou initiale)
                        Rectangle {
                            x: 16; width: 24; height: 24; radius: 6; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2
                            color: aimg.status === Image.Ready ? "transparent" : Theme.win2
                            Image { id: aimg; anchors.fill: parent; sourceSize: Qt.size(48, 48); smooth: true; asynchronous: true
                                source: tm.iconOf(arow.modelData) }
                            Text { visible: aimg.status !== Image.Ready; anchors.centerIn: parent
                                text: tm.nameOf(arow.modelData).charAt(0); color: Theme.dim
                                font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Bold }
                        }
                        Row {
                            x: 50; width: parent.width - 50 - 310; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2; spacing: 6
                            Text { width: Math.min(implicitWidth, parent.width - 60); elide: Text.ElideRight
                                text: tm.nameOf(arow.modelData); color: Theme.fg
                                font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Medium }
                            Text { visible: arow.modelData.n > 1; text: "(" + arow.modelData.n + ")"; color: Theme.dim
                                font.family: Theme.font; font.pixelSize: 12 }
                        }
                        Text { x: parent.width - 300; width: 70; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2
                            text: tm.pct(arow.modelData.cpu)
                            color: arow.modelData.cpu >= 25 ? Theme.warn : Theme.fg
                            font.family: Theme.font; font.pixelSize: 12; font.features: { "tnum": 1 } }
                        Text { x: parent.width - 215; width: 80; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2
                            text: tm.mo(arow.modelData.mem)
                            color: arow.modelData.mem >= 2048 ? Theme.warn : Theme.fg
                            font.family: Theme.font; font.pixelSize: 12; font.features: { "tnum": 1 } }
                        // survol de toute la ligne, bouton « Fin de tâche » compris (un MouseArea perdait le survol
                        // en passant sur le bouton, qui disparaissait puis revenait : clignotement)
                        HoverHandler { id: ama }
                        // processus de la session : pas de bouton (tout s'arrêterait)
                        Text {
                            visible: arow.modelData.essential && ama.hovered
                            anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2
                            text: Tr.s("Système"); color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
                        }
                        // fin de tâche : un second clic pour confirmer
                        SButton {
                            visible: !arow.modelData.essential && (ama.hovered || arow.ask)
                            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: arow.hdr / 2
                            height: 26; danger: true; primary: arow.ask
                            text: arow.ask ? Tr.s("Confirmer ?") : Tr.s("Fin de tâche")
                            onClicked: { if (arow.ask) tm.endTask(arow.modelData); else { tm.askKey = arow.modelData.key; askTimer.restart(); } }
                        }
                    }
                }
            }
        }
        Text {
            width: parent.width; wrapMode: Text.WordWrap
            text: Tr.s("Les processus d'une même appli sont regroupés. Mémoire réellement utilisée par chaque appli (la mémoire partagée n'est comptée qu'une fois).")
            color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
        }
    }
    Timer { id: askTimer; interval: 4000; onTriggered: tm.askKey = "" }
}
