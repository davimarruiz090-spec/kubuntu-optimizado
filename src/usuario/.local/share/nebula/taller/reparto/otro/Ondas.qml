import QtQuick
import org.kde.plasma.private.volume as Vol
// Barras de sonido al pie del fondo de pantalla. Solo existen mientras suena música y el fondo está a la vista: en silencio, con un juego
// o con una ventana maximizada no gastan nada. Se mueven con el volumen real de lo que suena.
Item {
    id: o
    property bool activas: Tema.ajustes.ondas && Estado.suena && !Estado.tapado
    property int paso: 15
    property int gordo: 11
    readonly property int cuantas: Math.ceil(width / paso)
    property real nivel: 0
    property real golpe: 0
    property real previo: 0
    property int t: 0
    property var alt: []
    property bool quietas: true
    property bool guiada: false              // la mueve el fondo animado, para dibujar las dos cosas de una sola vez
    visible: !quietas
    height: 270
    Vol.VolumeMonitor { id: oido; target: o.activas ? Vol.PreferredDevice.sink : null }
    // lo que no cambia de una vuelta a otra se calcula una sola vez
    property var fijo: []
    function preparar() { const n = cuantas, r = []; for (let i = 0; i < n; ++i) { const x = i / n; r.push([x, Math.exp(-x * 7), Math.exp(-Math.pow((x - 0.88) * 6, 2)), i * 0.61, i * 0.23, i * 1.37]) } fijo = r; alt = new Array(n).fill(0) }
    function latir() {
        const v = activas ? Math.min(1, Math.pow(Math.max(0, Number(oido.volume) || 0), 0.75) * 1.3) : 0
        golpe = Math.max(v - previo, golpe * 0.72); previo = previo * 0.55 + v * 0.45                       // los golpes de la música levantan los graves
        nivel = v > nivel ? nivel * 0.35 + v * 0.65 : nivel * 0.86 + v * 0.14; t++
        const a = alt, f = fijo, n = f.length, s = t * 0.11, nv = nivel, gp = golpe * 1.1, al = height, cen = 0.46 + 0.05 * Math.sin(s * 0.31), sin = Math.sin; let max = 0
        for (let i = 0; i < n; ++i) {
            const k = f[i], m = (k[0] - cen) * 5.2, r = 0.5 + 0.5 * sin(k[3] + s * 1.9 + sin(k[4] - s) * 2.1), q = 0.5 + 0.5 * sin(k[5] - s * 3.1)
            const h = nv * (0.10 + 0.52 * k[1] * (0.45 + 0.55 * r) + 0.50 * Math.exp(-m * m) * r * r + 0.30 * k[2] * r + 0.10 * q) + gp * k[1] * r
            const w = h > 1 ? 1 : h, y = a[i], z = w > y ? y + (w - y) * 0.55 : y + (w - y) * 0.20; a[i] = z; if (z > max) max = z
            const b = barras.itemAt(i), px = z < 0.012 ? 0 : Math.round(z * al); if (b && b.height !== px) b.height = px
        }
        if (!activas && max < 0.012) quietas = true
    }
    onCuantasChanged: if (!quietas) preparar()
    onActivasChanged: if (activas) { if (quietas) preparar(); quietas = false }
    Timer { interval: 48; repeat: true; running: !o.quietas && !o.guiada; onTriggered: o.latir() }
    Repeater {
        id: barras; model: o.quietas ? 0 : o.cuantas
        Rectangle { required property int index; x: index * o.paso + 2; anchors.bottom: parent.bottom; width: o.gordo; height: 0; topLeftRadius: 5.5; topRightRadius: 5.5; opacity: 0.92; color: { const k = index / Math.max(1, o.cuantas - 1); return k < 0.5 ? Tema.mez(Tema.acento, "#b9b28a", k * 1.5) : Tema.mez("#b9b28a", Tema.ambar, (k - 0.35) / 0.65) } }
    }
}
