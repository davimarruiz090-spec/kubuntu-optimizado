import QtQuick
import QtQuick.Shapes
import "../../../../../nebula/piezas" as N
// Curva del procesador en los últimos minutos, como adorno al pie de la tarjeta
Item {
    id: o
    property real radio: 0
    property string clave: "cpu"
    function camino(cerrado) {
        N.Estado.vuelta; const l = N.Estado.hist[clave], w = width, h = height; if (l.length < 2 || w < 2) return ""
        const n = l.length, pt = i => [w * i / (n - 1), h - 6 - (h - 14) * Math.min(1, l[i] / 100)]; let s = `M0 ${h}L0 ${pt(0)[1].toFixed(1)}`
        for (let i = 1; i < n; ++i) { const a = pt(i - 1), b = pt(i), m = (a[0] + b[0]) / 2; s += `C${m.toFixed(1)} ${a[1].toFixed(1)} ${m.toFixed(1)} ${b[1].toFixed(1)} ${b[0].toFixed(1)} ${b[1].toFixed(1)}` }
        if (!cerrado) return s.replace(/^M0 [\d.]+L/, "M"); return s + `L${w} ${h - radio}A${radio} ${radio} 0 0 1 ${w - radio} ${h}H${radio}A${radio} ${radio} 0 0 1 0 ${h - radio}Z`
    }
    Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: o.height; GradientStop { position: 0; color: Qt.alpha(N.Tema.acento, 0.42) } GradientStop { position: 1; color: Qt.alpha(N.Tema.acento, 0.10) } } PathSvg { path: o.camino(true) } }
        ShapePath { strokeWidth: 1.3; strokeColor: N.Tema.mez(N.Tema.acento, "#ffffff", 0.35); fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathSvg { path: o.camino(false) } } }
}
