import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
// Dibuja la silueta curva detrás de toda la barra (o del dock) y viste a los widgets normales de KDE que viven en ella
Item {
    id: d
    visible: false
    property bool dock: false
    property int radio: 16
    property Item fondo: null
    property Item fila: null
    property var hechos: []
    readonly property int lugar: Plasmoid.location
    readonly property int giro: lugar === PlasmaCore.Types.TopEdge ? 180 : lugar === PlasmaCore.Types.LeftEdge ? 90 : lugar === PlasmaCore.Types.RightEdge ? 270 : 0
    Component {
        id: silueta
        Item {
            z: -1000; anchors.fill: parent
            readonly property bool tumbada: d.giro % 180 !== 0
            readonly property real l: tumbada ? height : width
            readonly property real g: tumbada ? width : height
            readonly property bool entera: l >= (tumbada ? Screen.height : Screen.width) - 4      // de lado a lado no hacen falta curvas
            readonly property real r: Math.min(d.radio, g / 2)
            Shape {
                anchors.centerIn: parent; width: parent.l; height: parent.g; rotation: d.giro; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: 0; strokeColor: "transparent"; fillColor: Tema.panel
                    PathSvg { path: { const w = Math.round(l), h = Math.round(g); if (entera) return `M0 0H${w}V${h}H0Z`
                        return `M0 ${h}A${r} ${r} 0 0 0 ${r} ${h - r}V${r}A${r} ${r} 0 0 1 ${2 * r} 0H${w - 2 * r}A${r} ${r} 0 0 1 ${w - r} ${r}V${h - r}A${r} ${r} 0 0 0 ${w} ${h}Z` } }
                }
            }
        }
    }
    // cápsula de la bandeja: un poco azulada, como en el vídeo; en los estilos claros va oscura porque los iconos de KDE son blancos
    Component { id: capsula; Rectangle { anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter } height: 24; z: -1; radius: 12; color: Tema.claro ? "#34343c" : Tema.mez(Tema.alta, Tema.acento, 0.07) } }
    function vestir() {
        const v = d.Window.window
        if (!v || !v.contentItem) { otra.restart(); return }
        if (!fondo) fondo = silueta.createObject(v.contentItem)
        if (!fila) { let q = d.parent; while (q && !q.isAppletContainer) q = q.parent; if (!q || !q.parent) { otra.restart(); return } fila = q.parent }
        const vivos = []
        for (const h of fila.children) {
            if (!h || !h.isAppletContainer || !h.applet || !h.applet.plasmoid) continue
            const id = h.applet.plasmoid.pluginName
            if (id === "org.kde.plasma.systemtray") { if (hechos.indexOf(h) < 0) { capsula.createObject(h); h.opacity = 0.88 } vivos.push(h) }
        }
        hechos = vivos
    }
    Timer { id: otra; interval: 300; running: true; onTriggered: d.vestir() }
    Connections { target: d.fila; function onChildrenChanged() { otra.restart() } }
    Component.onDestruction: if (fondo) fondo.destroy()
}
