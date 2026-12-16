// Liste Bluetooth : mes appareils et appareils à proximité (menu de la barre et centre de contrôle).
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Column {
    id: btCol
    spacing: 4

    Item {
        width: parent.width; height: 32
        Text { text: Tr.s("Bluetooth"); anchors.verticalCenter: parent.verticalCenter; x: 4
            color: Theme.fg; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
        Toggle {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            on: Net.btOn
            onToggled: Net.toggleBt()
        }
    }
    Text {
        visible: !Net.adapter || !Net.btOn
        width: parent.width; leftPadding: 4; topPadding: 4; bottomPadding: 8
        text: !Net.adapter ? Tr.s("Aucun adaptateur Bluetooth trouvé.") : Tr.s("Le Bluetooth est désactivé.")
        color: Theme.dim; font.family: Theme.font; font.pixelSize: 13
    }

    Text {
        visible: Net.btOn && Net.pairedModel.count > 0
        leftPadding: 4; topPadding: 6; bottomPadding: 2
        text: Tr.s("MES APPAREILS"); color: Theme.dim
        font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.8
    }
    Repeater { model: Net.pairedModel; delegate: devRow }

    Item {
        visible: Net.btOn
        width: parent.width; height: 26
        Text {
            x: 4; anchors.bottom: parent.bottom; anchors.bottomMargin: 2
            text: Tr.s("À PROXIMITÉ"); color: Theme.dim
            font.family: Theme.font; font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.8
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 4; anchors.bottom: parent.bottom; anchors.bottomMargin: 2
            visible: Net.adapter && Net.adapter.discovering
            text: Tr.s("Recherche…"); color: Theme.dim
            font.family: Theme.font; font.pixelSize: 11
            SequentialAnimation on opacity { running: Net.view === "bt" && Net.adapter !== null && Net.adapter.discovering; loops: Animation.Infinite
                NumberAnimation { from: 1; to: 0.35; duration: 700 } NumberAnimation { from: 0.35; to: 1; duration: 700 } }
        }
    }
    Text {
        visible: Net.btOn && Net.nearModel.count === 0
        leftPadding: 4; bottomPadding: 6
        text: Tr.s("Mets ton appareil en mode appairage."); color: Theme.dim
        font.family: Theme.font; font.pixelSize: 12
    }
    Flickable {
        visible: Net.btOn && Net.nearModel.count > 0
        width: parent.width
        height: Math.min(nearCol.implicitHeight, 220)
        contentHeight: nearCol.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Column { id: nearCol; width: parent.width; spacing: 2
            Repeater { model: Net.nearModel; delegate: devRow } }
    }

        Component {
            id: devRow
            Rectangle {
                id: drow
                required property string addr
                property var dev: Net.devMap[addr] || null
                visible: dev !== null
                // apparition d'un nouvel appareil : glisse et s'éclaire
                opacity: 0
                transform: Translate { id: rowT; x: 0 }
                Component.onCompleted: rowIn.start()
                ParallelAnimation {
                    id: rowIn
                    NumberAnimation { target: drow; property: "opacity"; from: 0; to: 1; duration: Theme.ms(240) }
                    NumberAnimation { target: rowT; property: "x"; from: 12; to: 0; duration: Theme.ms(320); easing.type: Easing.OutCubic }
                }
                readonly property bool busy: dev !== null && (dev.pairing || dev.state === BluetoothDeviceState.Connecting || dev.state === BluetoothDeviceState.Disconnecting)
                width: btCol.width; height: 42; radius: 10
                color: dma.containsMouse ? Theme.win2 : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.fast } }

                Connections {
                    target: drow.dev
                    function onPairedChanged() { if (drow.dev && drow.dev.paired) { drow.dev.trusted = true; drow.dev.connect(); } }
                }

                Rectangle {
                    x: 8; width: 28; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: (drow.dev ? drow.dev.connected : undefined) ? Theme.accent : Theme.win2
                    // AirPods (par modèle) et casques : notre dessin ; sinon l'icône du système
                    Icon {
                        visible: d !== ""
                        anchors.centerIn: parent; size: 16
                        d: Output.devIcon(drow.dev)
                        color: (drow.dev ? drow.dev.connected : false) ? "#ffffff" : Theme.fg
                    }
                    Image {
                        visible: Output.devIcon(drow.dev) === ""
                        anchors.centerIn: parent; width: 16; height: 16
                        source: drow.dev ? Quickshell.iconPath((drow.dev ? drow.dev.icon : undefined) || "bluetooth", "bluetooth") : ""
                        sourceSize: Qt.size(32, 32)
                        asynchronous: true
                    }
                }
                Column {
                    x: 46; width: parent.width - 46 - (forget.visible ? 34 : 10)
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: (drow.dev ? (drow.dev.name || drow.dev.deviceName) : "") || Tr.s("Appareil sans nom")
                        color: Theme.fg; font.family: Theme.font; font.pixelSize: 13
                        font.weight: (drow.dev ? drow.dev.connected : undefined) ? Font.Bold : Font.Medium
                    }
                    Text {
                        visible: text !== ""
                        text: (drow.dev ? drow.dev.pairing : undefined) ? Tr.s("Appairage…")
                            : (drow.dev ? drow.dev.state : undefined) === BluetoothDeviceState.Connecting ? Tr.s("Connexion…")
                            : (drow.dev ? drow.dev.state : undefined) === BluetoothDeviceState.Disconnecting ? Tr.s("Déconnexion…")
                            : (drow.dev ? drow.dev.connected : undefined) ? (Tr.s("Connecté") + (Output.devBattery(drow.dev) ? " · " + Output.devBattery(drow.dev) : ""))
                            : (drow.dev ? drow.dev.paired : undefined) ? Tr.s("Non connecté") : ""
                        color: (drow.dev ? drow.dev.connected : undefined) ? Theme.accent : Theme.dim
                        font.family: Theme.font; font.pixelSize: 11
                    }
                }
                MouseArea {
                    id: dma
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (drow.busy || !drow.dev) return;
                        if (drow.dev.connected) drow.dev.disconnect();
                        else if (drow.dev.paired) drow.dev.connect();
                        else drow.dev.pair();
                    }
                }
                Icon {
                    id: forget
                    visible: (drow.dev ? drow.dev.paired : undefined) && dma.containsMouse || fma.containsMouse
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    size: 14; color: Theme.dim
                    d: "M6 6l12 12M18 6L6 18"
                    MouseArea { id: fma; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: if (drow.dev) drow.dev.forget() }
                }
            }
        }
}
