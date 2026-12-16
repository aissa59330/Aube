// Notifications : cartes en haut à droite, sous la barre.
//   clic = action par défaut, clic droit = fermer, glisser vers la droite = fermer.
//   Une fine barre montre le temps restant ; elle se met en pause au survol.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    id: root
    // qs -c Aube ipc call notifs clearApp "Nom de l'appli"  →  efface l'historique d'une appli
    IpcHandler {
        target: "notifs"
        function clearApp(app: string): void {
            for (var i = Ui.history.count - 1; i >= 0; i--) if (Ui.history.get(i).app === app) Ui.history.remove(i);
        }
    }
    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            var entry = {
                nid: n.id,
                app: n.appName || Tr.s("Notification"),
                summary: n.summary || "",
                body: n.body || "",
                img: n.image || (n.appIcon ? Quickshell.iconPath(n.appIcon, true) : ""),
                when: Date.now()
            };
            Ui.forget(n.id);
            Ui.history.insert(0, entry);
            while (Ui.history.count > 40) Ui.history.remove(Ui.history.count - 1);
            if (Ui.popup !== "cc") Ui.unread++;
            if (Config.s.dnd) return;
            n.tracked = true;
            root.byId[n.id] = n;
            items.insert(0, {
                nid: n.id,
                app: n.appName || Tr.s("Notification"),
                summary: n.summary || "",
                body: n.body || "",
                img: n.image || (n.appIcon ? Quickshell.iconPath(n.appIcon, true) : ""),
                timeout: n.expireTimeout > 0 ? n.expireTimeout : 5000
            });
            n.closed.connect(() => root.drop(n.id));
        }
    }

    // modèle local : les cartes gardent leur texte pendant l'animation de sortie
    property var byId: ({})
    ListModel { id: items }
    function drop(nid) {
        for (var i = 0; i < items.count; i++)
            if (items.get(i).nid === nid) { items.remove(i); break; }
        delete byId[nid];
    }
    function close(nid) { var n = byId[nid]; if (n) n.dismiss(); else drop(nid); }
    function expire(nid) { var n = byId[nid]; if (n) n.expire(); else drop(nid); }

    PanelWindow {

        exclusionMode: ExclusionMode.Normal   // passe au-dessus des fenêtres sans les pousser
        id: win
        // la fenêtre reste affichée jusqu'à la fin de l'animation de sortie. Avant : « visible: … || anim.running »
        // la cachait une image (l'animation ne tournait pas encore) puis la remontrait : clignotement
        readonly property bool wantShown: items.count > 0
        property bool stayMapped: false
        onWantShownChanged: if (wantShown) stayMapped = true; else unmapLater.restart()
        visible: wantShown || stayMapped
        Timer { id: unmapLater; interval: 40; onTriggered: if (!win.wantShown && !removing.running) win.stayMapped = false }
        Connections { target: removing; function onRunningChanged() { if (!removing.running && !win.wantShown) win.stayMapped = false; } }
        anchors { top: true; right: true }
        margins { top: 8; right: 14 }
        implicitWidth: 360
        implicitHeight: (screen ? screen.height : 1080) - 60   // fixe : les arrivées ne redimensionnent plus la fenêtre
        mask: Region { item: list }
        color: "transparent"
        WlrLayershell.namespace: "aube-notifs"
        WlrLayershell.layer: WlrLayer.Overlay
        Timer { id: removing; interval: 400 }

        ListView {
            id: list
            x: 20
            width: 340
            height: contentHeight
            interactive: false
            spacing: 8
            model: items

            // arrivée : glisse depuis la droite avec un rebond
            add: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "x"; from: 380; to: 0; duration: Theme.ms(520); easing.type: Easing.OutBack; easing.overshoot: 1.05 }
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.ms(220) }
                    NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Theme.ms(420); easing.type: Easing.OutCubic }
                }
            }
            // départ : file vers la droite en s'effaçant
            remove: Transition {
                ScriptAction { script: removing.restart() }
                ParallelAnimation {
                    NumberAnimation { property: "x"; to: 380; duration: Theme.ms(300); easing.type: Easing.InCubic }
                    NumberAnimation { property: "opacity"; to: 0; duration: Theme.ms(260) }
                }
            }
            // les autres cartes se resserrent en douceur
            displaced: Transition {
                SpringAnimation { property: "y"; spring: Theme.springK; damping: Theme.springSoft; epsilon: 0.3 }
            }

            delegate: Rectangle {
                id: card
                required property int nid
                required property string app
                required property string summary
                required property string body
                required property string img
                required property int timeout
                width: 340
                height: body.implicitHeight + 26
                radius: 14
                color: Theme.win
                border.width: 1
                border.color: hover.containsMouse ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.5) : Theme.line
                Behavior on border.color { ColorAnimation { duration: Theme.fast } }
                clip: true

                // temps restant
                property real life: 1
                NumberAnimation on life {
                    from: 1; to: 0
                    duration: card.timeout
                    running: true
                    paused: hover.containsMouse || drag.active
                    onFinished: root.expire(card.nid)
                }
                Rectangle {
                    anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.leftMargin: 14
                    width: (parent.width - 28) * card.life; height: 2; radius: 1
                    color: Theme.accent; opacity: 0.55
                }

                // glisser pour fermer
                property real dx: 0
                transform: Translate { x: card.dx }
                Behavior on dx { enabled: !drag.active; SpringAnimation { spring: Theme.springK * 1.2; damping: Theme.springSoft; epsilon: 0.5 } }
                DragHandler {
                    id: drag
                    target: null
                    xAxis.enabled: true; yAxis.enabled: false
                    onTranslationChanged: card.dx = Math.max(-20, translation.x)
                    onActiveChanged: if (!active) { if (card.dx > 110) root.close(card.nid); else card.dx = 0; }
                }

                MouseArea {
                    id: hover
                    anchors.fill: parent; hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: m => {
                        var n = root.byId[card.nid];
                        var acts = n ? n.actions : [];
                        if (m.button === Qt.LeftButton) for (var i = 0; i < acts.length; i++)
                            if (acts[i].identifier === "default") { acts[i].invoke(); return; }
                        root.close(card.nid);
                    }
                }

                Row {
                    id: body
                    x: 12; y: 12
                    width: parent.width - 24
                    spacing: 10
                    opacity: 1 - Math.min(0.8, Math.max(0, card.dx) / 260)
                    Image {
                        visible: status === Image.Ready
                        width: 32; height: 32
                        source: card.img
                        sourceSize: Qt.size(64, 64)
                        fillMode: Image.PreserveAspectCrop
                    }
                    Column {
                        width: parent.width - (parent.children[0].visible ? 42 : 0)
                        spacing: 2
                        Text {
                            text: card.app
                            color: Theme.accent
                            font.family: Theme.font; font.pixelSize: 11; font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: card.summary
                            color: Theme.fg
                            font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold
                        }
                        Text {
                            visible: text.length > 0
                            width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
                            text: card.body
                            textFormat: Text.StyledText
                            color: Theme.dim
                            font.family: Theme.font; font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
