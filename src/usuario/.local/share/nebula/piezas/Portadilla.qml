import QtQuick
import QtQuick.Effects
// Imagen con esquinas redondeadas
Item {
    id: p
    property alias source: im.source
    property alias status: im.status
    property alias sourceSize: im.sourceSize
    property real radio: 12
    Component.onCompleted: if (im.sourceSize.width <= 0) im.sourceSize = Qt.size(Math.max(64, Math.round(p.width * 1.4)), 0)
    Image { id: im; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: true; visible: false; layer.enabled: true }
    Rectangle { id: masc; anchors.fill: parent; radius: p.radio; visible: false; layer.enabled: true; layer.smooth: true }
    MultiEffect { anchors.fill: parent; source: im; maskEnabled: true; maskSource: masc; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0; visible: im.status === Image.Ready }
}
