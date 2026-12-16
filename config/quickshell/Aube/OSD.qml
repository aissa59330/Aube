// Pastille de volume / luminosité qui glisse sous la barre quand on change le niveau au clavier.
//   qs -c Aube ipc call osd brightness   (appelé par les touches de luminosité)
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

Scope {
    id: osd
    property bool ready: false
    property bool shown: false
    property string kind: "vol"
    property real value: 0
    property bool muted: false
    readonly property var sink: Pipewire.defaultAudioSink
    // nom court de la sortie : « AirPods Pro », « Haut-parleurs »…
    readonly property string outName: {
        if (!sink) return "";
        var n = sink.nickname || sink.description || "";
        n = n.replace(/\s+(de|d')\s*\S.*$/i, "").replace(/^.*(Analog|analogique|HD Audio|Speaker).*$/i, Tr.s("Haut-parleurs"));
        return n;
    }
    PwObjectTracker { objects: [osd.sink] }
    Timer { interval: 2500; running: true; onTriggered: osd.ready = true }
    Timer { id: hide; interval: 1400; onTriggered: osd.shown = false }

    function show(k, v, m) {
        if (!ready || Ui.settings) return;
        kind = k; value = Math.max(0, Math.min(1, v)); muted = m;
        if (!shown) { shown = true; pop.restart(); } else bump.restart();
        hide.restart();
    }

    Connections {
        target: osd.sink ? osd.sink.audio : null
        function onVolumeChanged() { osd.show("vol", osd.sink.audio.volume, osd.sink.audio.muted); }
        function onMutedChanged() { osd.show("vol", osd.sink.audio.volume, osd.sink.audio.muted); }
    }
    Process {
        id: bright
        command: ["brightnessctl", "-d", "amdgpu_bl1", "-m"]
        stdout: StdioCollector { onStreamFinished: { var p = text.split(","); if (p.length > 3) osd.show("light", parseInt(p[3]) / 100, false); } }
    }
    IpcHandler {
        target: "osd"
        function brightness(): void { bright.running = true; }
    }

    PanelWindow {
        id: mapWin
        // la fenêtre reste affichée jusqu'à la fin de l'animation de sortie. Avant : « visible: … || anim.running »
        // la cachait une image (l'animation ne tournait pas encore) puis la remontrait : clignotement
        readonly property bool wantShown: osd.shown
        property bool stayMapped: false
        onWantShownChanged: if (wantShown) stayMapped = true; else unmapLater.restart()
        visible: wantShown || stayMapped
        Timer { id: unmapLater; interval: 40; onTriggered: if (!mapWin.wantShown && !out.running) mapWin.stayMapped = false }
        Connections { target: out; function onRunningChanged() { if (!out.running && !mapWin.wantShown) mapWin.stayMapped = false; } }
        anchors { top: true }
        margins { top: 8 }
        implicitWidth: 320; implicitHeight: 56
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.namespace: "aube-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        Rectangle {
            id: pill
            // volume : une ligne de plus avec le nom de la sortie (casque, haut-parleurs…)
            readonly property bool named: osd.kind === "vol" && osd.outName !== ""
            // plus large quand on affiche aussi la batterie des AirPods et du boîtier
            readonly property bool wide: named && Output.caseText !== ""
            x: (parent.width - width) / 2
            Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
            width: wide ? 320 : 240; height: named ? 50 : 40; radius: 20
            color: Theme.win
            border.width: 1; border.color: Theme.line
            transformOrigin: Item.Top
            Connections { target: osd; function onShownChanged() { if (!osd.shown) out.restart(); } }
            ParallelAnimation {
                id: pop
                NumberAnimation { target: pill; property: "opacity"; from: 0; to: 1; duration: Theme.ms(180) }
                NumberAnimation { target: pill; property: "y"; from: -24; to: 0; duration: Theme.ms(440); easing.type: Easing.OutBack; easing.overshoot: 1.4 }
                NumberAnimation { target: pill; property: "scale"; from: 0.7; to: 1; duration: Theme.ms(440); easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            }
            SequentialAnimation {
                id: bump
                NumberAnimation { target: pill; property: "scale"; to: 1.04; duration: Theme.ms(80) }
                NumberAnimation { target: pill; property: "scale"; to: 1; duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 3 }
            }
            ParallelAnimation {
                id: out
                NumberAnimation { target: pill; property: "opacity"; to: 0; duration: Theme.ms(220) }
                NumberAnimation { target: pill; property: "y"; to: -16; duration: Theme.ms(260); easing.type: Easing.InCubic }
                NumberAnimation { target: pill; property: "scale"; to: 0.85; duration: Theme.ms(260); easing.type: Easing.InCubic }
            }

            Icon {
                x: 16; anchors.verticalCenter: parent.verticalCenter
                size: 16
                color: osd.muted ? Theme.dim : Theme.accent
                d: osd.kind === "light"
                   ? "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
                   : Output.icon(osd.value, osd.muted)   // AirPods, casque ou haut-parleur
            }
            Text {
                visible: pill.named
                x: 44; y: 8; width: pill.width - 100
                // nom de la sortie + batterie des écouteurs Bluetooth
                text: osd.outName + (Output.batteryText ? "  ·  " + Output.batteryText : "")
                    + (Output.caseText ? "  ·  " + Output.caseText : ""); elide: Text.ElideRight
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Medium
            }
            Rectangle {
                id: track
                x: 44; width: pill.width - 100; height: 6; radius: 3
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: pill.named ? 7 : 0
                color: Theme.line
                Rectangle {
                    height: parent.height; radius: 3
                    width: Math.max(6, parent.width * (osd.muted ? 0 : osd.value))
                    color: osd.muted ? Theme.dim : Theme.accent
                    Behavior on width { SpringAnimation { spring: Theme.springK; damping: Theme.springSoft; epsilon: 0.3 } }
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }
            }
            Roll {
                anchors.right: parent.right; anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                text: osd.muted ? "muet" : Math.round(osd.value * 100) + "%"
                color: Theme.fg; pixelSize: 12; weight: Font.DemiBold
            }
        }
    }
}
