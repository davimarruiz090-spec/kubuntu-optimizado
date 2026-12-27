import QtQuick
Text {
    color: Tema.texto
    font.family: Tema.letra
    font.pixelSize: 12
    font.weight: Font.Medium
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    renderType: font.pixelSize > 30 ? Text.QtRendering : Text.NativeRendering
}
