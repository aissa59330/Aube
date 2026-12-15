// Page « Concentration » du centre de contrôle : lancer / arrêter, heure de fin, durées.
import QtQuick
import Quickshell

Column {
    id: fp
    spacing: 8

    // ── en-tête ──
    Item {
        width: parent.width; height: 32
        Text { text: Tr.s("Concentration"); anchors.verticalCenter: parent.verticalCenter; x: 4
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
        Toggle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            on: Focus.active; onToggled: Focus.toggle() }
    }

    // ── minuteur en cours ──
    Rectangle {
        width: parent.width; height: Focus.active ? 78 : 0
        visible: height > 1
        clip: true
        radius: 14
        color: Qt.rgba((Focus.pause ? Theme.ok : Theme.accent).r, (Focus.pause ? Theme.ok : Theme.accent).g, (Focus.pause ? Theme.ok : Theme.accent).b, 0.12)
        Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
        Column {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { text: Focus.fmt(Focus.left); color: Theme.fg
                font.family: Theme.font; font.pixelSize: 26; font.weight: Font.Bold; font.features: { "tnum": 1 } }
            Text { text: Focus.pause ? Tr.s("Pause")
                       : Focus.until ? Tr.s("Travail jusqu'à ") + Focus.until
                       : Tr.s("Travail · séance ") + (Focus.rounds + 1)
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 12 }
        }
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
            height: 30; width: skipT.implicitWidth + 24; radius: 15
            color: sma.containsMouse ? Theme.win : Theme.win2
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Text { id: skipT; anchors.centerIn: parent; text: Focus.pause ? Tr.s("Reprendre") : Tr.s("Pause")
                color: Theme.fg; font.family: Theme.font; font.pixelSize: 12; font.weight: Font.Medium }
            MouseArea { id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Focus.skip() }
        }
    }

    // ── heure de fin ──
    Rectangle {
        width: parent.width; height: endCol.implicitHeight + 20; radius: 14
        color: Theme.card; border.width: 1; border.color: Theme.line
        Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
        clip: true
        Column {
            id: endCol
            x: 12; y: 10; width: parent.width - 24
            spacing: 10
            Item {
                width: parent.width; height: 24
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text { text: Tr.s("Heure de fin"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Text { text: Focus.until ? Tr.s("S'arrête seule à ") + Focus.until : Tr.s("La séance continue jusqu'à ce que tu l'arrêtes")
                        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
                }
                Toggle { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    on: Focus.until !== ""
                    onToggled: if (Focus.until) Focus.clearUntil(); else Focus.shiftUntil(0) }
            }
            // sélecteur : − HH:MM + (par quart d'heure, molette aussi)
            Item {
                visible: Focus.until !== ""
                width: parent.width; height: 44
                Row {
                    anchors.centerIn: parent
                    spacing: 14
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34; height: 34; radius: 17
                        color: mma.containsMouse ? Theme.win2 : "transparent"
                        border.width: 1; border.color: Theme.line
                        Icon { anchors.centerIn: parent; size: 14; color: Theme.fg; d: "M5 12h14" }
                        MouseArea { id: mma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Focus.shiftUntil(-15) }
                    }
                    Text {
                        id: hhmm
                        anchors.verticalCenter: parent.verticalCenter
                        width: 92; horizontalAlignment: Text.AlignHCenter
                        text: Focus.until
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 28; font.weight: Font.Bold; font.features: { "tnum": 1 }
                        // petit rebond à chaque changement
                        onTextChanged: if (Theme.anim) bump.restart()
                        SequentialAnimation {
                            id: bump
                            NumberAnimation { target: hhmm; property: "scale"; to: 1.08; duration: Theme.ms(80) }
                            NumberAnimation { target: hhmm; property: "scale"; to: 1; duration: Theme.ms(260); easing.type: Easing.OutBack; easing.overshoot: 2 }
                        }
                        MouseArea {
                            anchors.fill: parent
                            onWheel: w => Focus.shiftUntil(w.angleDelta.y > 0 ? 15 : -15)
                        }
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34; height: 34; radius: 17
                        color: pma.containsMouse ? Theme.win2 : "transparent"
                        border.width: 1; border.color: Theme.line
                        Icon { anchors.centerIn: parent; size: 14; color: Theme.fg; d: "M12 5v14M5 12h14" }
                        MouseArea { id: pma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Focus.shiftUntil(15) }
                    }
                }
            }
            // raccourcis : dans 30 min, 1 h, 2 h, 3 h
            Row {
                visible: Focus.until !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                Repeater {
                    model: [{ t: "+30 min", m: 30 }, { t: "+1 h", m: 60 }, { t: "+2 h", m: 120 }, { t: "+3 h", m: 180 }]
                    Rectangle {
                        required property var modelData
                        height: 26; width: ct.implicitWidth + 20; radius: 13
                        color: cma.containsMouse ? Theme.accent : Theme.win2
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                        Text { id: ct; anchors.centerIn: parent; text: parent.modelData.t
                            color: cma.containsMouse ? "#ffffff" : Theme.fg; font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Medium }
                        MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { var d = new Date(Date.now() + parent.modelData.m * 60000); Focus.setUntil(d.getHours(), d.getMinutes()); } }
                    }
                }
            }
            Text {
                visible: Focus.until !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                text: "dans " + Focus.fmtLong(Math.max(0, Math.round((Focus.untilAt - clock.date.getTime()) / 1000)))
                color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
                SystemClock { id: clock; precision: SystemClock.Seconds }
            }
        }
    }

    // ── durées ──
    Item {
        width: parent.width; height: 32
        Text { x: 4; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Travail"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 12 }
        SSeg { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            itemWidth: 51; current: Config.s.focusWork;   // 4 × 51 = 3 × 68 : les deux sélecteurs ont la même largeur onPicked: v => Config.set("focusWork", v)
            options: [{ label: "15", value: 15 }, { label: "25", value: 25 }, { label: "45", value: 45 }, { label: "60", value: 60 }] }
    }
    Item {
        width: parent.width; height: 32
        Text { x: 4; anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Pause"); color: Theme.fg; font.family: Theme.font; font.pixelSize: 12 }
        SSeg { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            itemWidth: 68; current: Config.s.focusBreak; onPicked: v => Config.set("focusBreak", v)
            options: [{ label: "5", value: 5 }, { label: "10", value: 10 }, { label: "15", value: 15 }] }
    }
    Text { x: 4; text: Tr.s("Durées en minutes · notifications masquées pendant le travail")
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 11 }
}
