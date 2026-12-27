pragma Singleton
import QtQuick
import QtCore
// Colores y medidas de todo el conjunto. El acento y la base salen de los colores del sistema (los trae Fuente); el estilo elegido decide las superficies.
Item {
    id: t
    property color acentoKde: "#5fe3c4"
    property color baseKde: "#0d1625"
    readonly property alias ajustes: cfg
    Settings {
        id: cfg
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nebula.conf"; category: "caparazon"
        property string estilo: "oled"
        property bool autoEstilo: false
        property bool iconosTenidos: true
        property bool compacta: false
        property bool letra: false
        property string captura: "region"
        property int retardo: 0
        property bool listaApps: false
        property string barra: "arriba"
        property string anchoBarra: "video"
        property string dock: "abajo"
        property string modoDock: "dinamico"
        property string fijados: ""
        property bool ondas: true
        property string modoBarra: "fijo"          // "dinamico": la barra larga también se esconde
        property bool vivo: true                   // el fondo se mueve
        // los ajustes nuevos van siempre AL FINAL: si falta uno en el archivo, Qt guarda vacíos todos los que vienen detrás
    }
    property int hora: new Date().getHours()
    Timer { interval: 300000; running: cfg.autoEstilo; repeat: true; triggeredOnStart: true; onTriggered: t.hora = new Date().getHours() }
    readonly property string estilo: cfg.autoEstilo ? (hora >= 7 && hora < 18 ? "perla" : "material") : cfg.estilo
    readonly property var estilos: [["material", "Material"], ["oled", "OLED"], ["perla", "Perla"], ["ghost", "Ghost"], ["mamba", "Mamba Negra"]]

    function mez(a, b, k) { a = Qt.color(a); b = Qt.color(b); return Qt.rgba(a.r * (1 - k) + b.r * k, a.g * (1 - k) + b.g * k, a.b * (1 - k) + b.b * k, 1) }
    function lum(c) { const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); c = Qt.color(c); return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b) }
    function contraste(a, b) { const x = lum(a) + 0.05, y = lum(b) + 0.05; return x > y ? x / y : y / x }
    function legible(c, sobre, min) { let r = Qt.color(c); const hacia = lum(sobre) > 0.35 ? "#000000" : "#ffffff"; for (let i = 0; i < 16 && contraste(r, sobre) < min; ++i) r = mez(r, hacia, 0.08); return r }
    function paleta(id) {
        const a = acentoKde
        if (id === "oled") return { panel: "#101011", tarjeta: "#1a1a1b", alta: "#29292b", texto: "#efeff0", acento: a }
        if (id === "mamba") return { panel: "#000000", tarjeta: "#141415", alta: "#232325", texto: "#ececed", acento: mez(a, "#000000", 0.14) }
        if (id === "perla") { const p = mez("#f5f0e8", a, 0.035); return { panel: p, tarjeta: mez(p, "#5a4a35", 0.085), alta: mez(p, "#5a4a35", 0.17), texto: "#211c17", acento: legible(a, p, 3.4) } }
        if (id === "ghost") { const p = mez("#fcfcfe", a, 0.02); return { panel: p, tarjeta: mez(p, "#1c1c28", 0.065), alta: mez(p, "#1c1c28", 0.13), texto: "#1a1a20", acento: legible(a, p, 3.0) } }
        const p = mez("#141416", mez(baseKde, "#000000", 0.05), 0.62); return { panel: p, tarjeta: mez(p, "#ffffff", 0.055), alta: mez(p, "#ffffff", 0.125), texto: "#f1f1f3", acento: a }
    }
    readonly property var p: { acentoKde; baseKde; return paleta(estilo) }
    readonly property bool claro: estilo === "perla" || estilo === "ghost"
    property color panel: p.panel
    property color tarjeta: p.tarjeta
    property color alta: p.alta
    property color texto: p.texto
    property color acento: p.acento
    Behavior on panel { ColorAnimation { duration: 260 } }
    Behavior on tarjeta { ColorAnimation { duration: 260 } }
    Behavior on alta { ColorAnimation { duration: 260 } }
    readonly property color tenue: Qt.alpha(texto, claro ? 0.64 : 0.62)
    readonly property color borde: Qt.alpha(texto, claro ? 0.12 : 0.09)
    readonly property color sobreAcento: contraste(acento, "#101014") >= contraste(acento, "#ffffff") ? mez("#0b0c10", acento, 0.12) : "#ffffff"
    readonly property color rojo: claro ? "#c8324a" : "#ff7b87"
    readonly property string letra: "Noto Sans Display"
    readonly property string serifa: "Noto Serif"
    readonly property color gris: claro ? "#6d6d72" : "#8d8d90"                 // iconos secundarios
    readonly property color ambar: "#ffa52b"                                       // el otro extremo de las barras de sonido
    readonly property string kanji: "Noto Sans CJK JP"
}
