import QtQuick
// Fila de opciones: opciones: [["clave", "Texto", "icono"]]. Normal: botones sueltos; "pildora": todos dentro de una cápsula
Rectangle {
    id: s
    property var opciones: []
    property string valor: ""
    property real alto: 32
    property bool parejo: false          // reparte el ancho disponible
    property bool pildora: false
    property color fondo: Tema.alta
    readonly property int aire: pildora ? 3 : 0
    readonly property int hueco: pildora ? 2 : 6
    signal elegido(string clave)
    implicitHeight: alto; implicitWidth: fila.implicitWidth + aire * 2; radius: alto / 2; color: pildora ? Tema.tarjeta : "transparent"
    Row {
        id: fila; x: s.aire; y: s.aire; spacing: s.hueco
        Repeater { model: s.opciones
            Boton { required property var modelData; readonly property bool esta: modelData[0] === s.valor
                width: s.parejo ? (s.width - s.aire * 2 - s.hueco * (s.opciones.length - 1)) / s.opciones.length : cont.implicitWidth + 26; height: s.alto - s.aire * 2; radio: s.pildora ? height / 2 : 11; base: esta ? Tema.acento : s.pildora ? "transparent" : s.fondo; ayuda: ""; Accessible.name: modelData[1]; onPulsado: s.elegido(modelData[0])
                Row { id: cont; anchors.centerIn: parent; spacing: 6
                    Icono { visible: (modelData[2] ?? "") !== ""; anchors.verticalCenter: parent.verticalCenter; nombre: modelData[2] ?? ""; tam: 14; color: esta ? Tema.sobreAcento : modelData[1] ? Tema.gris : Tema.texto }
                    Texto { visible: text !== ""; anchors.verticalCenter: parent.verticalCenter; text: modelData[1]; font.pixelSize: 12; font.weight: Font.Bold; color: esta ? Tema.sobreAcento : Tema.texto } } } }
    }
}
