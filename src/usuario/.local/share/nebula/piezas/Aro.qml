import QtQuick
import QtQuick.Shapes
// Medidor circular quieto: solo se redibuja cuando cambia el número
Item {
    id: a
    property real valor: 0
    property color color: Tema.acento
    property color fondo: Tema.alta
    property real grosor: 2
    readonly property real v: Math.round(Math.max(0, Math.min(1, valor || 0)) * 50) / 50
    default property alias contenido: c.data
    implicitWidth: 24; implicitHeight: 24
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: a.grosor; strokeColor: a.fondo; fillColor: "transparent"; PathAngleArc { centerX: a.width / 2; centerY: a.height / 2; radiusX: (a.width - a.grosor) / 2; radiusY: (a.height - a.grosor) / 2; startAngle: 0; sweepAngle: 360 } }
        ShapePath { strokeWidth: a.grosor; strokeColor: a.v > 0 ? a.color : "transparent"; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: a.width / 2; centerY: a.height / 2; radiusX: (a.width - a.grosor) / 2; radiusY: (a.height - a.grosor) / 2; startAngle: -90; sweepAngle: 360 * a.v } }
    }
    Item { id: c; anchors.fill: parent }
}
