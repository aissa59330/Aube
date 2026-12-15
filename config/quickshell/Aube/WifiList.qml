// Liste des réseaux Wi-Fi (menu de la barre et centre de contrôle).
import QtQuick
import Quickshell

Column {
    id: wifiCol
    spacing: 4

    Item {
        width: parent.width; height: 32
        Text { text: "Wi-Fi"; anchors.verticalCenter: parent.verticalCenter; x: 4
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 12
            Icon {
                visible: Net.wifiOn
                anchors.verticalCenter: parent.verticalCenter
                size: 16; color: Theme.dim
                d: "M20 11a8 8 0 1 0-2.3 5.7M20 5v6h-6"
                RotationAnimation on rotation { running: Net.scanning; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: Net.scan(true) }
            }
            Toggle { on: Net.wifiOn; onToggled: Net.setWifi(!Net.wifiOn) }
        }
    }

    Text {
        visible: Net.wifiError !== ""
        width: parent.width; wrapMode: Text.Wrap; leftPadding: 4; bottomPadding: 4
        text: Net.wifiError; color: Theme.red
        font.family: Theme.font; font.pixelSize: 12
    }
    Text {
        visible: !Net.wifiOn
        width: parent.width; leftPadding: 4; topPadding: 4; bottomPadding: 8
        text: Tr.s("Le Wi-Fi est désactivé."); color: Theme.dim
        font.family: Theme.font; font.pixelSize: 13
    }
    Text {
        visible: Net.wifiOn && Net.netModel.count === 0
        width: parent.width; leftPadding: 4; topPadding: 4; bottomPadding: 8
        text: Tr.s("Recherche des réseaux…"); color: Theme.dim
        font.family: Theme.font; font.pixelSize: 13
    }

    ListView {
        id: netList
        visible: Net.wifiOn
        width: parent.width
        height: Math.min(contentHeight, 360)
        clip: true
        spacing: 2
        model: Net.netModel
        boundsBehavior: Flickable.StopAtBounds
        reuseItems: false
        // nouveau réseau : fondu + glissement ; les autres se décalent en douceur
        add: Transition { ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.ms(220) }
            NumberAnimation { property: "x"; from: 12; to: 0; duration: Theme.ms(300); easing.type: Easing.OutCubic } } }
        displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.ms(240); easing.type: Easing.OutCubic } }
        move: Transition { NumberAnimation { properties: "y"; duration: Theme.ms(240); easing.type: Easing.OutCubic } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.ms(150) } }
        delegate: Column {
            id: nrow
            required property string ssid
            required property int signal
            required property bool secure
            required property bool enterprise
            required property bool active
            required property bool saved
            readonly property var modelData: ({ ssid: ssid, signal: signal, secure: secure, enterprise: enterprise, active: active, saved: saved })
            width: netList.width
            readonly property bool asking: Net.askPass === modelData.ssid
            Rectangle {
                width: parent.width; height: 40; radius: 10
                color: nma.containsMouse || nrow.asking ? Theme.win2 : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.fast } }
                // force du signal : 3 arcs
                Item {
                    x: 10; width: 18; height: 18; anchors.verticalCenter: parent.verticalCenter
                    Icon { size: 18; color: nrow.modelData.active ? Theme.accent : Theme.fg; opacity: 0.25
                           d: "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01" }
                    Icon { size: 18; color: nrow.modelData.active ? Theme.accent : Theme.fg
                           d: nrow.modelData.signal > 70 ? "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01"
                            : nrow.modelData.signal > 40 ? "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M12 19.5h.01"
                            : "M8.5 16a5 5 0 0 1 7 0M12 19.5h.01" }
                }
                Column {
                    x: 40; width: parent.width - 90
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: nrow.modelData.ssid
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 13
                        font.weight: nrow.modelData.active ? Font.Bold : Font.Medium
                    }
                    Text {
                        visible: text !== ""
                        text: Net.wifiBusy === nrow.modelData.ssid ? Tr.s("Connexion…")
                            : nrow.modelData.active ? Tr.s("Connecté") : (nrow.modelData.saved ? Tr.s("Enregistré") : "")
                        color: nrow.modelData.active ? Theme.accent : Theme.dim
                        font.family: Theme.font; font.pixelSize: 11
                    }
                }
                // presque tous les réseaux sont protégés : on ne signale que l'exception, un réseau ouvert
                Row {
                    visible: !nrow.modelData.secure
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Icon { anchors.verticalCenter: parent.verticalCenter; size: 12; color: Theme.warn
                        d: "M6 11h12v10H6zM8.5 11V7.5a3.5 3.5 0 0 1 6.6-1.6" }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: Tr.s("Ouvert"); color: Theme.warn
                        font.family: Theme.font; font.pixelSize: 11; font.weight: Font.Medium }
                }
                MouseArea { id: nma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: Net.wifiClick(nrow.modelData) }
            }
            // mot de passe
            Item {
                visible: nrow.asking
                width: parent.width; height: visible ? 48 : 0
                Rectangle {
                    x: 6; y: 6; width: parent.width - 96; height: 34; radius: 9
                    color: Theme.win2; border.width: 1; border.color: pw.activeFocus ? Theme.accent : Theme.line
                    TextInput {
                        id: pw
                        x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter
                        echoMode: TextInput.Password
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 13; clip: true
                        onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                        Keys.onReturnPressed: if (text.length) Net.connectWithPass(nrow.modelData.ssid, text)
                        Keys.onEscapePressed: Net.askPass = ""
                        Text { visible: !pw.text; text: Tr.s("Mot de passe"); color: Theme.dim; font: pw.font }
                    }
                }
                Rectangle {
                    anchors.right: parent.right; anchors.rightMargin: 6; y: 6
                    width: 80; height: 34; radius: 9
                    color: pw.text.length ? Theme.accent : Theme.win2
                    Text { anchors.centerIn: parent; text: Tr.s("Rejoindre")
                           color: pw.text.length ? "#ffffff" : Theme.dim
                           font.family: Theme.font; font.pixelSize: 12; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (pw.text.length) Net.connectWithPass(nrow.modelData.ssid, pw.text) }
                }
            }
        }
    }
}
