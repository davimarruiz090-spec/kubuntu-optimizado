import QtQuick
import "../../../../../nebula/piezas" as N
// Tarjeta con dos caras; los puntitos cambian de una a otra
Rectangle {
    id: n
    property bool cara: false
    property string titulo: ""
    default property alias contenido: dentro.data
    radius: 13; color: Qt.alpha(N.Tema.tarjeta, 0.90)
    N.Texto { x: 11; y: 5; height: 20; text: n.titulo; font.pixelSize: 11; font.weight: Font.Bold; opacity: 0.85 }
    N.Boton { anchors { right: parent.right; rightMargin: 3 } y: 1; width: 32; height: 20; radio: 10; ayuda: "Cambiar"; onPulsado: n.cara = !n.cara
        Row { anchors.centerIn: parent; spacing: 4; Repeater { model: 2; Rectangle { required property int index; width: 5; height: 5; radius: 3; color: (index === 1) === n.cara ? N.Tema.acento : Qt.alpha(N.Tema.texto, 0.28) } } } }
    Item { id: dentro; anchors { fill: parent; topMargin: 29; leftMargin: 10; rightMargin: 10; bottomMargin: 7 } }
}
