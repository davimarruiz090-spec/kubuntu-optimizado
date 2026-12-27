import QtQuick
// Interruptor del panel: vertical (pequeño) u horizontal (ancho)
Boton {
    id: z
    property bool encendido: false
    property bool ancho: false
    property bool flecha: false
    property bool aviso: false
    property string icono: ""
    property string titulo: ""
    property string detalle: ""
    signal desplegar()
    readonly property color tinta: aviso ? "#241300" : encendido ? Tema.sobreAcento : Tema.texto
    radio: 16; base: aviso ? Tema.ambar : encendido ? Tema.acento : Tema.tarjeta; ayuda: ""; Accessible.name: titulo + (detalle ? ": " + detalle : "")
    Column {
        visible: !z.ancho; anchors.centerIn: parent; spacing: 2; width: parent.width - 8
        Icono { anchors.horizontalCenter: parent.horizontalCenter; nombre: z.icono; tam: 18; color: z.tinta }
        Texto { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: z.titulo; font.pixelSize: 12; font.weight: Font.Bold; color: z.tinta }
        Texto { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: text !== ""; text: z.detalle; font.pixelSize: 10; color: Qt.alpha(z.tinta, 0.72) }
    }
    Icono { id: ic; visible: z.ancho; x: 16; anchors.verticalCenter: parent.verticalCenter; nombre: z.icono; tam: 21; color: z.tinta }
    Column {
        visible: z.ancho; anchors { left: ic.right; leftMargin: 13; right: parent.right; rightMargin: z.flecha ? 40 : 12; verticalCenter: parent.verticalCenter } spacing: 0
        Texto { width: parent.width; text: z.titulo; font.pixelSize: 13; font.weight: Font.Bold; color: z.tinta }
        Texto { width: parent.width; visible: text !== ""; text: z.detalle; font.pixelSize: 11; color: Qt.alpha(z.tinta, 0.72) }
    }
    Boton { visible: z.flecha; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } width: 30; height: 30; radio: 15; realce: Qt.alpha(z.tinta, 0.14); ayuda: "Ver la lista"; onPulsado: z.desplegar(); Icono { anchors.centerIn: parent; nombre: "expand_more"; tam: 20; color: z.tinta } }
}
