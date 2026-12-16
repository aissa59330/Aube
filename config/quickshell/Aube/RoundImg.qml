// Image aux coins arrondis (recadrée pour remplir).
import QtQuick
import QtQuick.Effects

Item {
    id: ri
    property alias source: img.source
    readonly property bool ready: img.status === Image.Ready
    property real radius: 10
    property int thumb: 360
    property real blur: 0          // 0 à 1
    property real bright: 0        // -1 à 1
    Image {
        id: img
        anchors.fill: parent
        visible: false
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: ri.thumb
        layer.enabled: true
    }
    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        Rectangle { anchors.fill: parent; radius: ri.radius; antialiasing: true }
    }
    MultiEffect {
        anchors.fill: parent
        source: img
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
        blurEnabled: ri.blur > 0
        blur: ri.blur
        blurMax: 40
        brightness: ri.bright
    }
}
