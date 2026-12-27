import QtQuick
import org.kde.plasma.plasma5support as P5
// Ejecuta una orden y devuelve su salida: correr("orden", (texto, codigo) => {...})
P5.DataSource {
    engine: "executable"
    property int cuenta: 0
    property var esperas: ({})
    function correr(orden, listo) { const k = orden + " #" + (++cuenta); if (listo) esperas[k] = listo; connectSource(k) }
    onNewData: (fuente, datos) => { disconnectSource(fuente); const f = esperas[fuente]; delete esperas[fuente]; if (f) f(datos["stdout"] ?? "", datos["exit code"] ?? 0) }
}
