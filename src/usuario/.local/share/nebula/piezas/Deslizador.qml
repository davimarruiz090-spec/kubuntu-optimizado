import QtQuick
// Barra deslizante con título, valor y flecha para elegir aparato
Rectangle {
    id: d
    property real valor: 0
    property string icono: ""
    property string titulo: ""
    property bool flecha: false
    property bool apagado: false
    property bool callable: true
    property string detalle: Math.round(valor * 100) + " %"
    signal movido(real v)
    signal soltado(real v)
    signal iconoPulsado()
    signal desplegar()
    implicitHeight: 55; radius: 16; color: Tema.tarjeta
    readonly property color tono: apagado ? Tema.gris : Tema.acento
    Boton { x: 6; y: 3; width: 26; height: 26; radio: 13; enabled: d.callable; ayuda: !d.callable ? "" : d.apagado ? "Quitar el silencio" : "Silenciar"; realce: d.callable ? Qt.alpha(Tema.texto, 0.09) : "transparent"; onPulsado: d.iconoPulsado(); Icono { anchors.centerIn: parent; nombre: d.icono; tam: 16; color: d.apagado ? Tema.gris : Tema.texto } }
    Texto { x: 34; y: 3; height: 26; text: d.titulo; font.weight: Font.Bold }
    Texto { anchors { right: parent.right; rightMargin: 30 } y: 3; height: 26; text: d.detalle; font.pixelSize: 11; color: Tema.texto }
    Boton { visible: d.flecha; anchors { right: parent.right; rightMargin: 5 } y: 4; width: 24; height: 24; radio: 12; ayuda: "Elegir aparato"; onPulsado: d.desplegar(); Icono { anchors.centerIn: parent; nombre: "arrow_drop_down"; tam: 18; color: Tema.gris } }
    Item {
        id: via; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 12; rightMargin: 12; bottomMargin: 9 } height: 14
        readonly property real v: Math.max(0, Math.min(1, d.valor))
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 10; radius: 5; color: Tema.alta }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 14 + (parent.width - 14) * via.v; height: 10; radius: 5; color: d.tono }
        Rectangle { x: (parent.width - 14) * via.v; width: 14; height: 14; radius: 7; color: d.tono; border.width: 2; border.color: Tema.panel }
        MouseArea { anchors { fill: parent; margins: -6 } cursorShape: Qt.PointingHandCursor
            function de(x) { return Math.max(0, Math.min(1, (x - 13) / (via.width - 14))) }
            onPressed: m => d.movido(de(m.x))
            onPositionChanged: m => d.movido(de(m.x))
            onReleased: m => d.soltado(de(m.x))
            onWheel: w => { const v = Math.max(0, Math.min(1, d.valor + (w.angleDelta.y > 0 ? 0.05 : -0.05))); d.movido(v); d.soltado(v) } }
    }
}
