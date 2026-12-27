import QtQuick
import org.kde.plasma.private.volume as Vol
// Barras de sonido al pie del fondo de pantalla. Solo existen mientras suena música y el fondo está a la vista: en silencio, con un juego
// o con una ventana maximizada no gastan nada. Se mueven con el volumen real de lo que suena; las dibuja la gráfica (arte/fondos/sombras/ondas.frag).
Item {
    id: o
    property bool activas: Tema.ajustes.ondas && Estado.suena && !Estado.tapado
    property real nivel: 0
    property real golpe: 0
    property real previo: 0
    property real s: 0
    property bool quietas: true
    property bool guiada: false              // la mueve el fondo animado, para dibujar las dos cosas de una sola vez
    visible: !quietas
    height: 270
    Vol.VolumeMonitor { id: oido; target: o.activas ? Vol.PreferredDevice.sink : null }
    function latir() {
        const v = activas ? Math.min(1, Math.pow(Math.max(0, Number(oido.volume) || 0), 0.75) * 1.3) : 0
        golpe = Math.max(v - previo, golpe * 0.78); previo = previo * 0.55 + v * 0.45                       // los golpes de la música levantan los graves
        nivel = v > nivel ? nivel * 0.45 + v * 0.55 : nivel * 0.88 + v * 0.12; s += 0.11
        if (!activas && nivel < 0.012) quietas = true
    }
    onActivasChanged: if (activas) quietas = false
    Timer { interval: 48; repeat: true; running: !o.quietas && !o.guiada; onTriggered: o.latir() }
    ShaderEffect {
        anchors.fill: parent; fragmentShader: Qt.resolvedUrl("../fondos/ondas.qsb")
        property real s: o.s; property real nivel: o.nivel; property real golpe: o.golpe * 1.1; property vector2d tam: Qt.vector2d(width, height)
        property color acento: Tema.acento; property color crema: "#b9b28a"; property color ambar: Tema.ambar
    }
}
