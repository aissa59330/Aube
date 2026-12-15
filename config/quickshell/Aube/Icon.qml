// Icône vectorielle dessinée à partir d'un chemin SVG en 24×24.
import QtQuick
import QtQuick.Shapes

Item {
    id: ic
    property string d: ""
    property color color: Theme.barFg
    property bool filled: false
    property real size: 14
    width: size; height: size

    Shape {
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.filled ? "transparent" : ic.color
            strokeWidth: ic.filled ? -1 : 2
            fillColor: ic.filled ? ic.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: ic.d }
        }
    }
}
