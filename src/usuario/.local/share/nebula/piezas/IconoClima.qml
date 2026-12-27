import QtQuick
// Dibujo del tiempo: tipo: "despejado", "lluvia"...
Item {
    property string tipo: "nublado"
    property real tam: 48
    implicitWidth: tam; implicitHeight: tam
    Image { anchors.fill: parent; source: parent.tipo ? Qt.resolvedUrl("clima/" + parent.tipo + ".svg") : ""; sourceSize: Qt.size(parent.tam * 2, parent.tam * 2); fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true }
}
