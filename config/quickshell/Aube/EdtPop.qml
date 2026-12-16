// Menu de l'emploi du temps : les cours du jour (ou du prochain jour de cours si la journée est finie).
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    exclusionMode: ExclusionMode.Normal
    id: w
    readonly property bool open: Ui.popup === "edt"
    // « alive » ne dépend pas directement de l'ouverture : sinon la fenêtre disparaît une image
    // à la fermeture puis revient pour l'animation de sortie, qui relance celle d'ouverture (clignotement)
    property bool alive: false
    visible: alive
    anchors { top: true; left: true }
    readonly property real sw: screen ? screen.width : 1920
    margins { top: 8; left: Math.max(14, Math.min(sw - 354, (Ui.originX < 0 ? sw / 2 : Ui.originX) - 170)) }
    implicitWidth: 340
    implicitHeight: 560
    mask: Region { item: card }
    color: "transparent"
    WlrLayershell.namespace: "aube-edt"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    onVisibleChanged: if (visible) { Schedule.now = Date.now(); appear.restart(); }
    onOpenChanged: { if (open) { leave.stop(); if (w.alive) appear.restart(); w.alive = true; } else leave.restart(); }

    // aujourd'hui s'il reste des cours, sinon le prochain jour de cours
    readonly property bool todayLeft: Schedule.current !== null || Schedule.next !== null
    readonly property var list: todayLeft ? Schedule.today : (Schedule.upcoming ? Schedule.upcoming.list : [])
    readonly property string head: {
        if (todayLeft) return Tr.s("Aujourd'hui");
        if (!Schedule.upcoming) return Tr.s("Emploi du temps");
        var d = Schedule.upcoming.date, t = new Date(Schedule.now);
        if (d.getTime() - new Date(t.getFullYear(), t.getMonth(), t.getDate()).getTime() < 2 * 86400000) return Tr.s("Demain");
        return d.toLocaleDateString(Tr.locale, "dddd d MMMM").replace(/^./, c => c.toUpperCase());
    }

    Rectangle {
        id: card
        width: 340; height: col.implicitHeight + 28
        radius: 16; color: Theme.win
        border.width: 1; border.color: Theme.line
        focus: true
        Keys.onEscapePressed: Ui.popup = ""
        property real sc: 1
        readonly property real ox: Math.max(0, Math.min(width, (Ui.originX < 0 ? w.sw / 2 : Ui.originX) - w.margins.left))
        transform: Scale { origin.x: card.ox; origin.y: 0; xScale: card.sc; yScale: card.sc }
        ParallelAnimation {
            id: appear
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: Theme.ms(200) }
            NumberAnimation { target: card; property: "y"; from: -6; to: 0; duration: Theme.ms(380); easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "sc"; from: 0.15; to: 1; duration: Theme.ms(480); easing.type: Easing.OutBack; easing.overshoot: 1.05 }
        }
        ParallelAnimation {
            id: leave
            onFinished: if (!open) w.alive = false
            NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.ms(170) }
            NumberAnimation { target: card; property: "sc"; to: 0.3; duration: Theme.ms(180); easing.type: Easing.InCubic }
        }

        Column {
            id: col
            x: 14; y: 14; width: parent.width - 28
            spacing: 6
            Item {
                width: parent.width; height: 26
                Text { anchors.verticalCenter: parent.verticalCenter; text: w.head
                    color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
                Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    text: Schedule.loading ? Tr.s("Mise à jour…") : Schedule.error ? Tr.s("Hors ligne") : ""
                    color: Schedule.error ? Theme.warn : Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
            }
            Text {
                visible: w.list.length === 0
                width: parent.width; wrapMode: Text.WordWrap
                text: Schedule.url || Schedule.hasFile ? Tr.s("Aucun cours dans les 7 prochains jours.")
                    : "Télécharge ton emploi du temps (.ics) depuis l'ENT : il est importé tout seul depuis Téléchargements."
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 12
            }
            // fichier exporté qui arrive au bout : penser à le retélécharger
            Text {
                visible: Schedule.stale
                width: parent.width; wrapMode: Text.WordWrap
                text: Tr.s("Ton emploi du temps s'arrête le ") + new Date(Schedule.lastEnd).toLocaleDateString(Tr.locale, "d MMMM")
                      + Tr.s(" : retélécharge-le sur l'ENT, il sera repris tout seul.")
                color: Theme.warn; font.family: Theme.font; font.pixelSize: 11
            }
            Repeater {
                model: w.list
                Rectangle {
                    id: ev
                    required property var modelData
                    readonly property bool now: modelData.start <= Schedule.now && modelData.end > Schedule.now
                    readonly property bool past: modelData.end <= Schedule.now
                    width: col.width; height: ec.implicitHeight + 16; radius: 12
                    color: now ? Theme.soft : Theme.card
                    border.width: now ? 1 : 0; border.color: Theme.accent
                    opacity: past ? 0.5 : 1
                    Rectangle { x: 0; y: 10; width: 3; height: parent.height - 20; radius: 2; color: ev.now ? Theme.accent : Theme.line }
                    Column {
                        x: 12; width: 52; y: 8
                        Text { text: Schedule.hm(ev.modelData.start); color: ev.now ? Theme.accent : Theme.fg
                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                        Text { text: Schedule.hm(ev.modelData.end); color: Theme.dim
                            font.family: Theme.font; font.pixelSize: 11; font.features: { "tnum": 1 } }
                    }
                    Column {
                        id: ec
                        x: 68; y: 8; width: parent.width - 80
                        spacing: 1
                        Text { width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
                            text: ev.modelData.title; color: Theme.fg
                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                        Text { width: parent.width; elide: Text.ElideRight; visible: text !== ""
                            text: [ev.modelData.room, ev.now ? Tr.s("en cours") : (!ev.past && w.todayLeft ? Schedule.inTime(ev.modelData.start) : "")].filter(x => x).join(" · ")
                            color: ev.now ? Theme.accent : Theme.dim; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Medium }
                        Text { width: parent.width; elide: Text.ElideRight; visible: text !== ""
                            text: ev.modelData.info; color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                    }
                }
            }
        }
    }
}
