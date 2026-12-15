// Branchement / débranchement du chargeur : une petite carte sort de l'icône batterie (en haut à droite).
//   Branché : prise qui s'enfiche, « Sur secteur », pourcentage et temps de charge.
//   Débranché : « Sur batterie » et autonomie estimée.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower

PanelWindow {
    id: w
    readonly property var dev: UPower.displayDevice
    readonly property bool has: dev !== null && dev.isPresent
    readonly property bool ac: has && !UPower.onBattery
    readonly property real pct: has ? (dev.percentage <= 1 ? dev.percentage : dev.percentage / 100) : 0
    property bool shown: false
    property bool ready: false
    Timer { running: true; interval: 2500; onTriggered: w.ready = true }   // pas d'alerte au démarrage

    onAcChanged: {
        if (!ready || !has) return;
        shown = true; hide.restart(); pop.restart(); plug.restart();
    }
    Timer { id: hide; interval: 3800; onTriggered: w.shown = false }

    function dur(s) {
        if (!(s > 0)) return "";
        var h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60);
        return h > 0 ? h + " h " + (m < 10 ? "0" : "") + m : m + " min";
    }

    visible: shown || card.opacity > 0.01
    anchors { top: true; right: true }
    margins { top: 8; right: 14 }
    implicitWidth: 300
    implicitHeight: 90
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    mask: Region { item: card }
    WlrLayershell.namespace: "aube-power"
    WlrLayershell.layer: WlrLayer.Overlay

    Rectangle {
        id: card
        anchors.right: parent.right
        width: 290; height: 68
        radius: 18
        color: Theme.win
        border.width: 1; border.color: Theme.line
        opacity: w.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: w.shown ? Theme.ms(150) : Theme.ms(300) } }
        transform: [
            Scale { id: sc; origin.x: card.width - 40; origin.y: 0; xScale: 1; yScale: 1 },
            Translate { id: tr; y: 0 }
        ]
        ParallelAnimation {
            id: pop
            NumberAnimation { target: sc; properties: "xScale,yScale"; from: 0.6; to: 1; duration: Theme.ms(460); easing.type: Easing.OutBack; easing.overshoot: 1.4 }
            NumberAnimation { target: tr; property: "y"; from: -14; to: 0; duration: Theme.ms(420); easing.type: Easing.OutCubic }
        }

        // pastille : prise (secteur) ou batterie
        Rectangle {
            id: dot
            x: 14; anchors.verticalCenter: parent.verticalCenter
            width: 40; height: 40; radius: 20
            color: w.ac ? Theme.ok : (w.pct < 0.2 ? Theme.red : Theme.accent)
            Behavior on color { ColorAnimation { duration: Theme.med } }
            clip: true
            Icon {
                id: plugIcon
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height - height) / 2
                size: 20; color: "#ffffff"
                d: w.ac ? "M9 2v5M15 2v5M6 7h12v4a6 6 0 0 1-12 0zM12 17v5"
                        : "M7 6h9a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM20 10v4M8 10v4M11 10v4"
            }
            // la prise descend et s'enfiche (ou ressort quand on débranche)
            SequentialAnimation {
                id: plug
                NumberAnimation { target: plugIcon; property: "y"; from: w.ac ? -22 : 10; to: w.ac ? 12 : -4; duration: Theme.ms(260); easing.type: Easing.OutCubic }
                NumberAnimation { target: plugIcon; property: "y"; to: 10; duration: Theme.ms(240); easing.type: Easing.OutBack; easing.overshoot: 2.5 }
            }
            // onde à l'enfichage
            Rectangle {
                anchors.centerIn: parent; width: parent.width; height: width; radius: width / 2
                color: "transparent"; border.width: 2; border.color: dot.color
                opacity: 0
                SequentialAnimation on opacity { running: w.shown && w.ac && Theme.anim; NumberAnimation { from: 0.8; to: 0; duration: 800 } }
                SequentialAnimation on scale { running: w.shown && w.ac && Theme.anim; NumberAnimation { from: 1; to: 1.7; duration: 800; easing.type: Easing.OutCubic } }
            }
        }
        Column {
            x: 66; width: parent.width - 80
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { text: w.ac ? Tr.s("Branché sur secteur") : Tr.s("Sur batterie")
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.Bold }
            Text {
                width: parent.width; elide: Text.ElideRight
                text: Math.round(w.pct * 100) + " %"
                    + (w.ac ? (w.dev && w.dev.state === UPowerDeviceState.FullyCharged || w.pct >= 0.995 ? Tr.s(" · batterie pleine")
                                : (w.dur(w.dev ? w.dev.timeToFull : 0) ? Tr.s(" · pleine dans ") + w.dur(w.dev.timeToFull) : Tr.s(" · en charge")))
                            : (w.dur(w.dev ? w.dev.timeToEmpty : 0) ? " · environ " + w.dur(w.dev.timeToEmpty) : ""))
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
            }
            // jauge
            Rectangle {
                width: parent.width; height: 4; radius: 2
                color: Theme.dark ? "#2c3247" : "#e3e1dc"
                Rectangle { height: parent.height; radius: 2; width: parent.width * w.pct; color: dot.color
                    Behavior on width { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } } }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: w.shown = false }
    }

    // test : qs -c Aube ipc call power test
    IpcHandler {
        target: "power"
        function test(): void { w.shown = true; hide.restart(); pop.restart(); plug.restart(); }
    }
}
