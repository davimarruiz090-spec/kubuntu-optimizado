import QtQuick
import org.kde.plasma.private.volume as Vol
// Volumen de un aparato (salida o micrófono). Lo que pides se ve al instante; al sistema le llega como mucho un cambio cada 60 ms, y al
// terminar se le pregunta cómo quedó, porque con algunos audífonos Bluetooth no avisa de los cambios.
Item {
    id: p
    visible: false
    property var ap: null
    property string tipo: "sink"              // "sink" (salida) o "source" (micrófono)
    property var orden: null
    readonly property real norma: Vol.PulseAudio.NormalVolume
    // lo último que se sabe del sistema
    property real vReal: 0
    property bool mReal: false
    // lo que se acaba de pedir (-1 = nada)
    property real vQuiere: -1
    property int mQuiere: -1
    readonly property real volumen: vQuiere >= 0 ? vQuiere : vReal
    readonly property bool mudo: !ap || (mQuiere >= 0 ? mQuiere === 1 : mReal) || volumen <= 0.001
    property bool pendiente: false
    function oir() { if (ap) { vReal = ap.volume / norma; mReal = ap.muted } }
    onApChanged: { vQuiere = -1; mQuiere = -1; oir(); leer() }
    Component.onCompleted: { oir(); leer() }
    Connections { target: p.ap; function onVolumeChanged() { p.oir() } function onMutedChanged() { p.oir() } }
    function poner(v) {
        if (!ap) return
        v = Math.max(0, Math.min(1, v)); if (v > 0 && (mQuiere >= 0 ? mQuiere === 1 : mReal)) { mQuiere = 0; ap.muted = false }
        vQuiere = v; if (espera.running) pendiente = true; else { enviar(); espera.start() } calma.restart()
    }
    function enviar() { pendiente = false; if (ap) ap.volume = Math.round(vQuiere * norma) }
    function callar() { if (!ap) return; const m = mudo ? 0 : 1; mQuiere = m; ap.muted = m === 1; calma.restart() }
    Timer { id: espera; interval: 60; onTriggered: if (p.pendiente) { p.enviar(); start() } }
    Timer { id: calma; interval: 350; onTriggered: p.leer() }
    // pregunta al sistema, sin fiarse de los avisos
    function leer() {
        if (!ap || !orden) return
        const n = "'" + String(ap.name ?? "").replace(/'/g, "") + "'"
        orden.correr("export LC_ALL=C; pactl get-" + tipo + "-volume " + n + "; pactl get-" + tipo + "-mute " + n, s => {
            const re = /(\d+)\s*\/\s*\d+%/g; let c, alto = -1; while ((c = re.exec(s)) !== null) alto = Math.max(alto, Number(c[1]))
            if (alto >= 0) { vReal = alto / norma; mReal = /Mute:\s*yes/.test(s) }
            if (!calma.running && !espera.running) { vQuiere = -1; mQuiere = -1 }
        })
    }
}
