import QtQuick
// Botón redondo de la barra; "lleno" lo pinta con el acento, "valor" (0 a 1) le pone un anillo y "aviso" le cuelga una admiración, como en el celular
Boton {
    id: f
    property string icono: ""
    property bool lleno: false
    property bool aviso: false
    property real valor: -1
    property real tam: 14
    property color tinta: aviso ? Tema.ambar : lleno ? Tema.sobreAcento : Tema.texto
    implicitWidth: 24; implicitHeight: 24; radio: 12; enfocable: false
    base: aviso ? Qt.alpha(Tema.ambar, 0.20) : lleno ? Tema.acento : Tema.tarjeta
    Loader { anchors.fill: parent; active: f.valor >= 0; sourceComponent: Aro { valor: f.valor; color: Tema.acento; grosor: 2 } }
    Icono { anchors.centerIn: parent; nombre: f.icono; tam: f.tam; color: f.tinta }
    Rectangle { visible: f.aviso; x: parent.width - 11; y: parent.height - 12; width: 12; height: 12; radius: 6; color: Tema.ambar; border.width: 1.5; border.color: Tema.panel; Texto { anchors.centerIn: parent; text: "!"; font.pixelSize: 9; font.weight: Font.Black; color: "#241300"; elide: Text.ElideNone } }
}
