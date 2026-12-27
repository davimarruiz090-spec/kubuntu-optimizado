import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.ksysguard.sensors as Sensores
import "../../../../../nebula/piezas" as N

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.icon: "utilities-system-monitor"
    toolTipMainText: ""; toolTipSubText: ""
    Sensores.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 3000 }
    Sensores.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 3000 }
    // Gráfica: cuánto de su capacidad usa (tiempo despierta por velocidad). Solo el tiempo engaña: en reposo va a 200 MHz de 1150 y parecería
    // medio ocupada sin hacer casi nada. El sensor de KDE marca siempre 0 en esta tarjeta.
    N.Orden { id: orden }
    property real gpu: 0
    property real dormida: -1
    property real marcha: 1
    property double leidoEn: 0
    Timer { interval: 6000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: orden.correr("cd /sys/class/drm && cat card*/power/rc6_residency_ms card*/gt_cur_freq_mhz card*/gt_RP0_freq_mhz", t => { const x = t.trim().split("\n").map(Number), r = x[0], a = Date.now(), k = x[2] > 0 ? x[1] / x[2] : 1; if (!(r > 0)) return; if (raiz.dormida >= 0 && a > raiz.leidoEn) raiz.gpu = Math.max(0, Math.min(100, (100 - 100 * (r - raiz.dormida) / (a - raiz.leidoEn)) * (k + raiz.marcha) / 2)); raiz.dormida = r; raiz.leidoEn = a; raiz.marcha = k }) }
    Sensores.Sensor { id: temp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 3000 }
    function n(s) { return Number(s.value ?? 0) || 0 }
    readonly property var v: [n(cpu), n(ram), gpu, n(temp)]
    Timer { interval: 3000; running: true; repeat: true; onTriggered: N.Estado.anotar(raiz.v[0], raiz.v[1], raiz.v[2], raiz.v[3]) }
    fullRepresentation: Item {
        readonly property real largo: fila.implicitWidth + 8
        Layout.minimumWidth: largo; Layout.preferredWidth: largo; Layout.maximumWidth: largo; Layout.fillHeight: true
        Row {
            id: fila; anchors.verticalCenter: parent.verticalCenter; spacing: 5
            Repeater {
                model: [["memory", "Procesador"], ["developer_board", "Memoria"], ["videogame_asset", "Gráfica"], ["device_thermostat", "Temperatura"]]
                N.Boton {
                    id: b
                    required property int index; required property var modelData
                    readonly property real w: raiz.v[index]
                    readonly property bool alto: index === 3 ? w > 82 : index === 1 ? w > 88 : w > 92
                    width: 24; height: 24; radio: 12; enfocable: false; base: "transparent"; ayuda: modelData[1]; nota: Math.round(w) + (index === 3 ? " °C" : " %")
                    onPulsado: N.Estado.abrirPanel("monitor")
                    N.Aro { anchors.fill: parent; valor: b.w / 100; color: b.alto ? N.Tema.rojo : N.Tema.acento }
                    N.Icono { anchors.centerIn: parent; nombre: modelData[0]; tam: 12; color: N.Tema.texto; opacity: 0.9 }
                }
            }
        }
    }
}
