// Dessin d'un écouteur AirPods (gauche ; « mirror » pour le droit), sans image : juste des formes.
//   pro : embout en silicone + tige courte ; sinon tige longue (AirPods classiques)
import QtQuick

Item {
    id: a
    property bool pro: true
    property bool mirror: false
    property bool dim: false          // écouteur absent (pas dans l'oreille ni dans le boîtier)
    width: 54; height: pro ? 70 : 84
    opacity: dim ? 0.35 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.med } }
    transform: Scale { origin.x: a.width / 2; xScale: a.mirror ? -1 : 1 }

    readonly property color body: Theme.dark ? "#eceef3" : "#fbfbfd"
    readonly property color edge: Theme.dark ? "#9aa0ad" : "#cfd2da"

    // tige
    Rectangle {
        x: 28; y: 26; width: 13; height: a.pro ? 40 : 56; radius: 6.5
        color: a.body; border.width: 1; border.color: a.edge
        // capteur de pression en bas de la tige
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - 14; width: 5; height: 8; radius: 2.5
            color: "transparent"; border.width: 1; border.color: a.edge; visible: a.pro }
    }
    // embout (Pro)
    Rectangle {
        visible: a.pro
        x: 2; y: 16; width: 20; height: 20; radius: 10
        color: Theme.dark ? "#d5d8df" : "#eeeff3"; border.width: 1; border.color: a.edge
    }
    // tête
    Rectangle {
        x: 10; y: 4; width: 36; height: 32; radius: 16
        color: a.body; border.width: 1; border.color: a.edge
        // grille du haut-parleur
        Rectangle { x: 20; y: 8; width: 9; height: 4; radius: 2; color: "#2a2c33"; opacity: 0.85 }
        // reflet
        Rectangle { x: 7; y: 5; width: 10; height: 6; radius: 3; color: "white"; opacity: 0.7 }
    }
}
