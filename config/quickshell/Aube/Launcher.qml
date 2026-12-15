// Lanceur d'applis (SUPER+Espace) et historique du presse-papiers (SUPER+V).
//   Calculs et conversions directement dans la recherche (« 12*8 », « 3 km en miles »).
//   « / » cherche dans tes fichiers (« / td droit ») ; « / » seul montre les fichiers récents.
//   qs -c Aube ipc call launcher toggle | clipboard
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "calc.js" as Calc

Scope {
    id: root
    property bool open: false
    property string mode: "apps"       // "apps" ou "clip"
    property string query: ""
    property var clips: []
    property var files: []             // résultats de la recherche de fichiers
    readonly property bool fileMode: mode === "apps" && query.indexOf("/") === 0
    readonly property var calc: mode === "apps" && !fileMode ? Calc.run(query) : null

    // ── recherche de fichiers (find dans le dossier personnel, sans dossiers cachés ni dépendances) ──
    onQueryChanged: if (fileMode) fileTimer.restart(); else files = []
    Timer { id: fileTimer; interval: 160; onTriggered: root.searchFiles() }
    function searchFiles() {
        var words = query.slice(1).trim().toLowerCase().split(/\s+/).filter(function (w) { return w.length > 0; });
        fileProc.words = words;
        if (fileProc.running) fileProc.running = false;
        if (words.length === 0) {
            fileProc.command = ["sh", "-c", "grep -o 'href=\"file://[^\"]*' \"$HOME/.local/share/recently-used.xbel\" 2>/dev/null | sed 's|href=\"file://||' | tail -n 40 | tac"];
        } else {
            fileProc.command = ["sh", "-c",
                "find \"$HOME\" -maxdepth 7 \\( -name '.*' -o -name node_modules -o -name whisper-env -o -name visual-studio-code-bin -o -name spotify"
                + " -o -name target -o -name build -o -name venv -o -name __pycache__ -o -name vendor \\) -prune -o -type f -iname \"*$1*\" -print 2>/dev/null | head -n 300",
                "sh", words[0]];
        }
        fileProc.running = true;
    }
    Process {
        id: fileProc
        property var words: []
        stdout: StdioCollector {
            onStreamFinished: {
                var home = Quickshell.env("HOME"), out = [], seen = {};
                var lines = text.split("\n");
                for (var i = 0; i < lines.length && out.length < 40; i++) {
                    var p = lines[i];
                    if (!p || seen[p]) continue;
                    try { p = decodeURIComponent(p); } catch (e) {}
                    var low = p.toLowerCase(), name = p.slice(p.lastIndexOf("/") + 1), ok = true;
                    // tous les mots doivent apparaître dans le chemin
                    for (var k = 0; k < fileProc.words.length; k++) if (low.indexOf(fileProc.words[k]) < 0) { ok = false; break; }
                    if (!ok) continue;
                    seen[p] = true;
                    var dir = p.slice(0, p.lastIndexOf("/")).replace(home, "~");
                    out.push({ kind: "file", name: name, sub: dir, path: p,
                               rank: name.toLowerCase().indexOf(fileProc.words[0] || "") === 0 ? 0 : 1 });
                }
                if (fileProc.words.length) out.sort(function (a, b) { return a.rank - b.rank || a.name.length - b.name.length; });
                root.files = out;
            }
        }
    }
    function fileIcon(name) {
        var ext = name.indexOf(".") > 0 ? name.slice(name.lastIndexOf(".") + 1).toLowerCase() : "";
        var map = { pdf: "application-pdf", doc: "x-office-document", docx: "x-office-document", odt: "x-office-document", txt: "text-x-generic", md: "text-x-generic",
                    xls: "x-office-spreadsheet", xlsx: "x-office-spreadsheet", ods: "x-office-spreadsheet", csv: "x-office-spreadsheet",
                    ppt: "x-office-presentation", pptx: "x-office-presentation", odp: "x-office-presentation",
                    png: "image-x-generic", jpg: "image-x-generic", jpeg: "image-x-generic", webp: "image-x-generic", svg: "image-x-generic", gif: "image-x-generic",
                    mp3: "audio-x-generic", flac: "audio-x-generic", wav: "audio-x-generic", mp4: "video-x-generic", mkv: "video-x-generic", webm: "video-x-generic",
                    zip: "package-x-generic", tar: "package-x-generic", gz: "package-x-generic", "7z": "package-x-generic", rar: "package-x-generic",
                    tex: "text-x-tex", py: "text-x-script", js: "text-x-script", java: "text-x-java", php: "text-x-script", html: "text-html", sh: "text-x-script" };
        return map[ext] || "text-x-generic";
    }

    function show(m) {
        mode = m; query = ""; open = true;
        if (m === "clip") clipProc.running = true;
    }
    function close() { open = false; }

    readonly property var results: {
        var q = query.toLowerCase().trim(), out = [];
        if (mode === "clip") {
            for (var i = 0; i < clips.length; i++) {
                var txt = clips[i].replace(/^\d+\t/, "");
                if (!q || txt.toLowerCase().indexOf(q) >= 0) out.push({ name: txt, raw: clips[i] });
                if (out.length >= 60) break;
            }
            return out;
        }
        if (fileMode) return files;
        if (calc) out.push({ kind: "calc", name: calc.value, sub: calc.label, copy: calc.copy });
        var apps = DesktopEntries.applications.values;
        for (var j = 0; j < apps.length; j++) {
            var a = apps[j];
            if (a.noDisplay) continue;
            var hay = (a.name + " " + (a.genericName || "") + " " + (a.keywords || []).join(" ")).toLowerCase();
            if (!q || hay.indexOf(q) >= 0) out.push({ name: a.name, sub: a.genericName || a.comment || "", icon: a.icon, entry: a,
                                                     rank: a.name.toLowerCase().indexOf(q) === 0 ? 0 : 1 });
        }
        out.sort(function (x, y) { return (x.kind === "calc" ? -1 : 0) - (y.kind === "calc" ? -1 : 0) || x.rank - y.rank || x.name.localeCompare(y.name); });
        return out;
    }

    function activate(i) {
        var r = results[i];
        if (!r) return;
        if (mode === "clip")
            Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", r.raw]);
        else if (r.kind === "calc")
            Quickshell.execDetached(["wl-copy", r.copy]);
        else if (r.kind === "file")
            Quickshell.execDetached(["xdg-open", r.path]);
        else
            Gpu.launch(r.entry);              // NVIDIA automatiquement pour les applis gourmandes
        close();
    }

    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector { onStreamFinished: root.clips = text.split("\n").filter(function (l) { return l.length > 0; }) }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { if (root.open && root.mode === "apps") root.close(); else root.show("apps"); }
        function clipboard(): void { if (root.open && root.mode === "clip") root.close(); else root.show("clip"); }
        // ouvre le lanceur avec une recherche déjà tapée : qs -c Aube ipc call launcher search "12*8"
        function search(q: string): void { root.show("apps"); input.text = q; input.cursorPosition = q.length; }
    }

    PanelWindow {
        visible: root.open
        anchors { top: true; bottom: true; left: true; right: true }
        color: Theme.dark ? Qt.rgba(0, 0, 0, 0.30) : Qt.rgba(0.1, 0.12, 0.2, 0.12)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "aube-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: if (visible) { input.text = ""; list.currentIndex = 0; list.positionViewAtBeginning(); input.forceActiveFocus(); pop.restart(); }

        MouseArea { anchors.fill: parent; onClicked: root.close() }

        Rectangle {
            id: card
            width: 560
            height: col.implicitHeight + 20
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.2
            radius: 16
            color: Theme.win
            border.width: 1
            border.color: Theme.line
            MouseArea { anchors.fill: parent }

            ParallelAnimation {
                id: pop
                NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(170); easing.type: Easing.OutCubic }
                NumberAnimation { target: card; property: "scale"; from: 0.94; to: 1; duration: Theme.ms(320); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }

            Column {
                id: col
                x: 10; y: 10
                width: parent.width - 20
                spacing: 8

                Rectangle {
                    width: parent.width; height: 44; radius: 11
                    color: Theme.win2
                    Icon {
                        x: 14; anchors.verticalCenter: parent.verticalCenter
                        size: 16; color: Theme.dim
                        d: root.mode === "clip" ? "M9 4h6v3H9zM7 5H5v15h14V5h-2"
                           : root.fileMode ? "M3 6a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"
                           : root.calc ? "M5 3h14v18H5zM8 7h8M8 12h2M14 12h2M8 16h2M14 16h2"
                           : "M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M21 21l-5-5"
                    }
                    TextInput {
                        id: input
                        x: 42; width: parent.width - 56
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.fg
                        selectionColor: Theme.accent
                        font.family: Theme.font; font.pixelSize: 15
                        clip: true
                        onTextChanged: { root.query = text; list.currentIndex = 0; }
                        Text {
                            visible: !input.text
                            text: root.mode === "clip" ? Tr.s("Rechercher dans le presse-papiers") : Tr.s("Appli, calcul (12*8), ou / pour un fichier")
                            color: Theme.dim
                            font: input.font
                        }
                        Keys.onPressed: e => {
                            if (e.key === Qt.Key_Escape) { root.close(); e.accepted = true; }
                            else if (e.key === Qt.Key_Down || (e.key === Qt.Key_Tab)) { list.incrementCurrentIndex(); e.accepted = true; }
                            else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) { list.decrementCurrentIndex(); e.accepted = true; }
                            else if (e.key === Qt.Key_PageDown) { list.currentIndex = Math.min(list.count - 1, list.currentIndex + 8); e.accepted = true; }
                            else if (e.key === Qt.Key_PageUp) { list.currentIndex = Math.max(0, list.currentIndex - 8); e.accepted = true; }
                            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { root.activate(list.currentIndex); e.accepted = true; }
                        }
                    }
                }

                ListView {
                    id: list
                    width: parent.width
                    height: Math.min(count, 8) * 46
                    clip: true
                    model: root.results
                    boundsBehavior: Flickable.StopAtBounds
                    // la liste défile en douceur pour garder la sélection visible (clavier)
                    onCurrentIndexChanged: follow()
                    function follow() {
                        var top = currentIndex * 46, bottom = top + 46, to = contentY;
                        if (top < contentY) to = top;
                        else if (bottom > contentY + height) to = bottom - height;
                        to = Math.max(0, Math.min(to, contentHeight - height));
                        if (to !== contentY) { scrollAnim.to = to; scrollAnim.restart(); }
                    }
                    NumberAnimation { id: scrollAnim; target: list; property: "contentY"; duration: Theme.ms(220); easing.type: Easing.OutCubic }
                    // fine barre de défilement
                    Rectangle {
                        visible: list.contentHeight > list.height
                        parent: list
                        anchors.right: parent.right; anchors.rightMargin: 2
                        width: 3; radius: 1.5
                        color: Theme.dim
                        opacity: list.moving || scrollAnim.running ? 0.6 : 0.25
                        Behavior on opacity { NumberAnimation { duration: Theme.med } }
                        height: Math.max(24, list.height * list.height / Math.max(1, list.contentHeight))
                        y: (list.height - height) * (list.contentY / Math.max(1, list.contentHeight - list.height))
                    }
                    // la surbrillance suit la sélection sur un ressort
                    highlightFollowsCurrentItem: false
                    highlight: Rectangle {
                        width: list.width; height: 46; radius: 10
                        color: Theme.soft
                        y: list.currentItem ? list.currentItem.y : 0
                        Behavior on y { SpringAnimation { spring: Theme.springK * 1.6; damping: 0.36; epsilon: 0.2 } }
                        Rectangle { x: 0; width: 3; height: 18; radius: 1.5; anchors.verticalCenter: parent.verticalCenter; color: Theme.accent }
                    }
                    // les résultats arrivent en cascade à chaque frappe
                    populate: Transition {
                        id: pt
                        SequentialAnimation {
                            PropertyAction { property: "opacity"; value: 0 }
                            PauseAnimation { duration: Math.min(8, pt.ViewTransition.index) * Theme.ms(22) }
                            ParallelAnimation {
                                NumberAnimation { property: "opacity"; to: 1; duration: Theme.ms(180) }
                                NumberAnimation { property: "x"; from: 14; to: 0; duration: Theme.ms(300); easing.type: Easing.OutCubic }
                            }
                        }
                    }
                    Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: list.width; height: 46
                        Image {
                            id: ico
                            visible: root.mode === "apps" && modelData.kind !== "calc"
                            x: 12; width: 28; height: 28
                            anchors.verticalCenter: parent.verticalCenter
                            asynchronous: true
                            source: modelData.kind === "file" ? Quickshell.iconPath(root.fileIcon(modelData.name), "text-x-generic")
                                  : modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                            sourceSize: Qt.size(56, 56)
                            scale: list.currentIndex === index ? 1.12 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                        }
                        // résultat de calcul : pastille accent avec « = »
                        Rectangle {
                            visible: modelData.kind === "calc"
                            x: 12; width: 28; height: 28; radius: 9
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.accent
                            Text { anchors.centerIn: parent; text: "="; color: "#ffffff"; font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold }
                        }
                        Column {
                            x: root.mode === "apps" ? 52 : 14
                            width: parent.width - x - 12
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                width: parent.width; elide: Text.ElideRight; maximumLineCount: 1
                                text: modelData.name
                                color: Theme.fg
                                font.family: root.mode === "clip" ? Theme.mono : Theme.font
                                font.pixelSize: root.mode === "clip" ? 12 : (modelData.kind === "calc" ? 17 : 14)
                                font.weight: modelData.kind === "calc" ? Font.Bold : Font.DemiBold
                                font.features: modelData.kind === "calc" ? { "tnum": 1 } : {}
                            }
                            Text {
                                visible: !!modelData.sub
                                width: parent.width; elide: Text.ElideRight
                                text: modelData.sub || ""
                                color: Theme.dim
                                font.family: Theme.font; font.pixelSize: 11
                            }
                        }
                        // pastille « NVIDIA » : cette appli partira sur la carte dédiée
                        Rectangle {
                            readonly property bool on: !!modelData.entry && Gpu.uses(modelData.entry)
                            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                            height: 20; width: gpuT.implicitWidth + 14; radius: 10
                            color: Qt.rgba(0.46, 0.73, 0, 0.16)
                            opacity: on ? 1 : 0; scale: on ? 1 : 0.6
                            visible: opacity > 0.01
                            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
                            Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                            Text { id: gpuT; anchors.centerIn: parent; text: "NVIDIA"; color: Theme.dark ? "#9fd33a" : "#4f7a00"
                                font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold }
                        }
                        MouseArea {
                            anchors.fill: parent; hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onEntered: list.currentIndex = index
                            // clic droit : mettre / retirer cette appli sur la carte NVIDIA
                            onClicked: m => { if (m.button === Qt.RightButton) { if (modelData.entry) Gpu.toggle(modelData.entry); } else root.activate(index); }
                        }
                    }
                }

                Text {
                    visible: list.count === 0
                    width: parent.width; height: 40
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    text: root.mode === "clip" ? Tr.s("Le presse-papiers est vide")
                        : root.fileMode ? (root.query.length > 1 ? (fileProc.running || fileTimer.running ? Tr.s("Recherche…") : Tr.s("Aucun fichier trouvé")) : Tr.s("Aucun fichier récent"))
                        : Tr.s("Aucune appli ne correspond")
                    color: Theme.dim
                    font.family: Theme.font; font.pixelSize: 13
                }
            }
        }
    }
}
