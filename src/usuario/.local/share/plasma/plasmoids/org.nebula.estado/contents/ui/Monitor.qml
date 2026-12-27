import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.ksysguard.sensors as Sensores
import "../../../../../nebula/piezas" as N

FocusScope {
    id: m
    property int cual: 0
    readonly property int tope: 60
    property var hist: [N.Estado.hist.cpu.slice(), N.Estado.hist.ram.slice(), N.Estado.hist.gpu.slice(), [], [], N.Estado.hist.temp.slice()]
    property int vuelta: 0
    // sensores que solo trabajan con esta página abierta
    component S: Sensores.Sensor { updateRateLimit: 1500; readonly property real n: Number(value ?? 0) || 0 }
    S { id: cpu; sensorId: "cpu/all/usage" }
    S { id: ram; sensorId: "memory/physical/usedPercent" }
    S { id: swap; sensorId: "memory/swap/usedPercent" }
    S { id: baja; sensorId: "network/all/download" }
    S { id: sube; sensorId: "network/all/upload" }
    S { id: temp; sensorId: "cpu/all/averageTemperature" }
    S { id: usada; sensorId: "memory/physical/used" }
    S { id: total; sensorId: "memory/physical/total" }
    S { id: grafica; sensorId: "gpu/gpu1/name" }
    property string modelo: ""
    Component.onCompleted: raiz.ordenes.correr("grep -m1 'model name' /proc/cpuinfo | cut -d: -f2", s => m.modelo = s.replace(/\(R\)|\(TM\)|CPU/g, "").replace(/@.*/, "").replace(/\s+/g, " ").trim())
    readonly property real redTope: Math.max(262144, ...hist[4])
    readonly property var v: [cpu.n, ram.n, (N.Estado.vuelta, N.Estado.hist.gpu.length ? N.Estado.hist.gpu[N.Estado.hist.gpu.length - 1] : 0), swap.n, baja.n + sube.n, temp.n]
    Timer { interval: 1500; repeat: true; running: true; onTriggered: { if (!(cpu.n > 0)) return; for (let i = 0; i < 6; ++i) { m.hist[i].push(m.v[i]); if (m.hist[i].length > m.tope) m.hist[i].shift() } m.vuelta++ } }
    function gb(x) { return (x / 1073741824).toLocaleString(Qt.locale(), "f", 1) }
    function texto(i, x) { if (i === 4) return x >= 1048576 ? (x / 1048576).toFixed(1) + " MB/s" : Math.round(x / 1024) + " KB/s"; return Math.round(x) + (i === 5 ? " °C" : " %") }
    readonly property var info: [["memory", "Procesador", modelo], ["developer_board", "Memoria", total.n ? gb(usada.n) + " de " + gb(total.n) + " GB en uso" : ""], ["videogame_asset", "Gráfica", String(grafica.value ?? "") || "Intel"], ["swap_horiz", "Memoria de apoyo", "Se usa cuando la memoria se llena"], ["swap_vert", "Internet", "Bajada " + texto(4, baja.n) + " · Subida " + texto(4, sube.n)], ["device_thermostat", "Temperatura", "Normal por debajo de 80 °C"]]
    function camino(l, w, h, max, cierra) { if (l.length < 2 || w < 2) return ""; const n = tope; let s = ""; for (let i = 0; i < l.length; ++i) { const x = w - (l.length - 1 - i) * w / (n - 1), y = h - (h - 3) * Math.min(1, l[i] / max); s += (i ? "L" : "M") + x.toFixed(1) + " " + y.toFixed(1) } return cierra ? s + `L${w} ${h}L${(w - (l.length - 1) * w / (n - 1)).toFixed(1)} ${h}Z` : s }
    // ---------------- tarjetas
    Column {
        id: izq; width: 170; spacing: 6
        Repeater { model: ["CPU", "RAM", "GPU", "Apoyo", "Red", "Temp"]
            N.Boton { id: ta; required property int index; required property string modelData; readonly property bool esta: m.cual === index; readonly property color tinta: esta ? N.Tema.sobreAcento : N.Tema.texto
                width: izq.width; height: (m.height - 30) / 6; radio: 15; base: esta ? N.Tema.acento : N.Tema.tarjeta; ayuda: ""; Accessible.name: modelData; onPulsado: m.cual = index
                Column { x: 13; anchors.verticalCenter: parent.verticalCenter; spacing: -2; N.Texto { text: ta.modelData; font.pixelSize: 10; color: Qt.alpha(ta.tinta, 0.85) } N.Texto { text: m.texto(ta.index, m.v[ta.index]); font.pixelSize: ta.index === 4 ? 13 : 16; font.weight: Font.Bold; color: ta.tinta } }
                Shape { x: parent.width - 86; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 3; width: 74; height: 26; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillColor: Qt.alpha(ta.esta ? N.Tema.sobreAcento : N.Tema.acento, 0.16); PathSvg { path: { m.vuelta; return m.camino(m.hist[ta.index], 74, 26, ta.index === 4 ? m.redTope : 100, true) } } }
                    ShapePath { strokeWidth: 1.3; strokeColor: ta.esta ? N.Tema.sobreAcento : N.Tema.acento; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathSvg { path: { m.vuelta; return m.camino(m.hist[ta.index], 74, 26, ta.index === 4 ? m.redTope : 100, false) } } } } } }
    }
    // ---------------- gráfica grande
    N.Tarjeta {
        x: 181; width: parent.width - 181; height: parent.height - 72; radius: 16
        N.Icono { x: 15; y: 13; nombre: m.info[m.cual][0]; tam: 16; color: N.Tema.gris }
        Column { x: 37; y: 9; width: parent.width - 170; spacing: -2; N.Texto { height: 22; text: m.info[m.cual][1]; font.pixelSize: 14; font.weight: Font.Bold } N.Texto { width: parent.width; text: m.info[m.cual][2]; font.pixelSize: 10; color: N.Tema.tenue } }
        N.Texto { anchors { right: parent.right; rightMargin: 16 } y: 11; height: 40; text: m.texto(m.cual, m.v[m.cual]); font.pixelSize: 31; font.weight: Font.Bold }
        Item {
            id: g; anchors { fill: parent; leftMargin: 15; rightMargin: 40; topMargin: 72; bottomMargin: 27 }
            readonly property real max: m.cual === 4 ? m.redTope : 100
            Repeater { model: 5; Item { id: li; required property int index; y: g.height * index / 4; width: g.width; Rectangle { width: parent.width; height: 1; color: Qt.alpha(N.Tema.texto, 0.09) } N.Texto { x: g.width + 6; y: -8; text: m.cual === 4 ? m.texto(4, g.max * (4 - li.index) / 4).replace("/s", "").replace(" ", "") : (100 - 25 * li.index) + (m.cual === 5 ? "°" : "%"); font.pixelSize: 9; color: N.Tema.tenue } } }
            Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: g.height; GradientStop { position: 0; color: Qt.alpha(N.Tema.acento, 0.34) } GradientStop { position: 1; color: Qt.alpha(N.Tema.acento, 0.10) } } PathSvg { path: { m.vuelta; return m.camino(m.hist[m.cual], g.width, g.height, g.max, true) } } }
                ShapePath { strokeWidth: 1.8; strokeColor: N.Tema.acento; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; capStyle: ShapePath.RoundCap; PathSvg { path: { m.vuelta; return m.camino(m.hist[m.cual], g.width, g.height, g.max, false) } } } }
        }
        N.Texto { x: 15; anchors { bottom: parent.bottom; bottomMargin: 6 } text: "hace un rato"; font.pixelSize: 9; color: N.Tema.tenue }
        N.Texto { anchors { right: parent.right; rightMargin: 14; bottom: parent.bottom; bottomMargin: 6 } text: "ahora"; font.pixelSize: 9; color: N.Tema.tenue }
    }
    RowLayout { x: 181; y: parent.height - 62; width: parent.width - 181; height: 62; spacing: 8
        id: pie; readonly property var l: { m.vuelta; return m.hist[m.cual] }
        Repeater { model: [["Actual", x => x[x.length - 1]], ["Máx", x => Math.max(...x)], ["Mín", x => Math.min(...x)], ["Media", x => x.reduce((a, b) => a + b, 0) / x.length]]
            N.Tarjeta { id: es; required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.fillHeight: true; radius: 14; Column { anchors.centerIn: parent; spacing: -1; N.Texto { anchors.horizontalCenter: parent.horizontalCenter; text: es.modelData[0]; font.pixelSize: 10; opacity: 0.85 } N.Texto { anchors.horizontalCenter: parent.horizontalCenter; text: pie.l.length ? m.texto(m.cual, es.modelData[1](pie.l)) : "—"; font.pixelSize: m.cual === 4 ? 12 : 15; font.weight: Font.Bold } } } }
        N.Boton { Layout.preferredWidth: 62; Layout.fillHeight: true; radio: 14; base: N.Tema.acento; ayuda: "Ver qué programas consumen más"; onPulsado: raiz.lanzar("gtk-launch org.kde.plasma-systemmonitor"); N.Icono { anchors.centerIn: parent; nombre: "list_alt"; tam: 21; color: N.Tema.sobreAcento } }
    }
}
