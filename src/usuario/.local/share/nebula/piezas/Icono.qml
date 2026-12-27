import QtQuick
// Símbolo de la fuente Material Icons: nombre: "search", "home"...
Item {
    property alias nombre: t.text
    property alias color: t.color
    property real tam: 20
    implicitWidth: tam; implicitHeight: tam
    Text { id: t; anchors.centerIn: parent; color: Tema.texto; font.family: "Material Icons"; font.pixelSize: parent.tam; textFormat: Text.PlainText; renderType: Text.QtRendering }
}
