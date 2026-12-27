pragma Singleton
import QtQuick
// Lo que comparten las piezas de la barra y del dock
QtObject {
    signal abrirMenu(string pagina)       // "" abre o cierra; "emojis", "portapapeles", "archivos", "ajustes"
    signal abrirPanel(string pagina)      // rapidos, calendario, musica, monitor, fondos, ajustes
    signal abrirSesion()
    signal cancion(string titulo, string artista, string caratula)
    // qué suena y si alguna ventana tapa el fondo (de eso dependen las barras de sonido)
    property bool suena: false
    property bool tapado: false           // una ventana en grande, casi en grande, o un juego
    property var avisos: null             // historial de notificaciones; lo pone la pieza de la hora y lo enseña el panel
    property bool ahorro: false           // modo de ahorro de energía: el fondo se queda quieto
    property bool conVentanas: false      // hay alguna ventana a la vista
    property string fondo: ""             // imagen del fondo de pantalla
    // programas fijados en el dock
    signal fijar(string app, bool si)
    property var fijados: []
    property bool menuAbierto: false
    property string panelAbierto: ""
    // historial de los medidores (lo llena la pieza de los anillos)
    property var hist: ({ cpu: [], ram: [], gpu: [], temp: [] })
    property int vuelta: 0
    readonly property int tope: 60
    function anotar(cpu, ram, gpu, temp) { const v = { cpu: cpu, ram: ram, gpu: gpu, temp: temp }; for (const k in v) { const h = hist[k]; h.push(v[k]); if (h.length > tope) h.shift() } vuelta++ }
    // grabación de pantalla en marcha
    signal grabar()
    property bool grabando: false
    property double desde: 0
}
