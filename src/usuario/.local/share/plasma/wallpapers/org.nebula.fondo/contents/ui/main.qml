import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid
import "../../../../../nebula/piezas" as N
import "Escenas.js" as Escenas
// Fondo de pantalla de Nébula. La imagen quieta está siempre debajo; encima, si el fondo está «vivo», la escena que se mueve.
// El movimiento lo dibuja la tarjeta gráfica y se para del todo cuando hay un juego o una ventana en grande, y en modo de ahorro.
WallpaperItem {
    id: w
    readonly property string imagen: String(w.configuration.Image ?? "")
    readonly property string clave: decodeURIComponent(imagen.replace(/^.*\//, "").replace(/\.\w+$/, ""))
    readonly property var escena: /\/Nebula\/[^/]+$/.test(imagen) ? (Escenas.lista[clave] ?? null) : null
    readonly property string dir: Qt.resolvedUrl("../../../../../nebula/fondos/")
    readonly property bool vivo: N.Tema.ajustes.vivo
    readonly property bool anda: vivo && !N.Estado.tapado && !N.Estado.ahorro && w.visible
    // ---- reloj de la animación: con ventanas abiertas va un poco más tranquilo
    property real t: 40
    property double previo: 0
    property double ahora: Date.now()
    Timer {
        interval: N.Estado.conVentanas && ondas.quietas ? 66 : 50; repeat: true; running: w.anda
        property int n: 0
        onRunningChanged: w.previo = Date.now()
        onTriggered: { const a = Date.now(); w.t += Math.min(0.12, (a - w.previo) / 1000); w.previo = a; if (++n % 2) w.latido(); if (!ondas.quietas) ondas.latir(); if (w.escena) { if (w.escena.mira) w.mirar(); else if (w.escena.extra) w.ahora = a } }
    }
    signal latido()
    Timer { interval: 10000; repeat: true; triggeredOnStart: true; running: !w.vivo && !!w.escena?.extra && w.visible; onTriggered: w.ahora = Date.now() }     // quieto, pero en hora
    // ---- el gato sigue el ratón con los ojos; si no se mueve en un rato, mira a su aire
    property real mx: 0
    property real my: 0
    property real quietoDesde: -100
    property var raton: null
    readonly property bool mira: !!(escena && escena.mira)
    function mirar() {
        const n = t - quietoDesde > 5 || !raton, p = raton ? raton.punto.position : null
        const x = n ? 0.8 * Math.sin(t * 0.31) * Math.max(0, Math.sin(t * 0.13)) : Math.max(-1, Math.min(1, (p.x / w.width - 0.5) * 2.6)), y = n ? 0 : Math.max(-1, Math.min(1, (p.y / w.height - 0.36) * 2.2))
        mx += (x - mx) * 0.14; my += (y - my) * 0.14
    }
    // va encima de todo (si no, el escritorio se queda con el ratón) y no estorba los clics
    Component { id: sigue; Item { anchors.fill: parent; z: 99999; readonly property alias punto: h.point; HoverHandler { id: h; onPointChanged: w.quietoDesde = w.t } } }
    onMiraChanged: buscaRaton.restart()
    Timer { id: buscaRaton; interval: 1500; running: true; onTriggered: { if (w.mira && !w.raton && w.Window.window) w.raton = sigue.createObject(w.Window.window.contentItem); else if (!w.mira && w.raton) { w.raton.destroy(); w.raton = null } } }
    Component.onDestruction: if (raton) raton.destroy()

    Binding { target: N.Estado; property: "fondo"; value: w.imagen }
    N.Fuente { }
    Rectangle { anchors.fill: parent; color: "#0b0c12" }
    Item {
        id: lienzo; anchors.centerIn: parent; width: 1920 * k; height: 1080 * k; readonly property real k: Math.max(w.width / 1920, w.height / 1080)
        Image { anchors.fill: parent; source: w.imagen; fillMode: Image.PreserveAspectCrop; asynchronous: true; retainWhileLoading: true; sourceSize.height: Math.ceil(lienzo.height); visible: !(viva.item && viva.item.lista && viva.item.opacity === 1) }
        Loader { id: viva; anchors.fill: parent; active: (w.vivo || !!w.escena?.extra) && w.imagen !== ""; sourceComponent: w.escena ? conEscena : conMotas }
    }
    // ---- una escena propia, con su foto y sus capas
    Component { id: conEscena
        Item {
            id: s
            property var e: w.escena
            property string clave: w.clave
            readonly property bool lista: f1.status === Image.Ready && f2.status === Image.Ready && f3.status === Image.Ready && (!e?.suelo || f4.status === Image.Ready)
            opacity: lista ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
            Image { id: f1; visible: false; source: w.dir + s.clave + "/foto.png"; asynchronous: true }
            Image { id: f2; visible: false; source: w.dir + s.clave + "/capas.png"; asynchronous: true; mipmap: s.e?.efecto === "reloj" }
            Image { id: f3; visible: false; source: w.dir + "ruido.png" }
            Image { id: f4; visible: false; source: s.e?.suelo ? w.dir + s.clave + "/suelo.png" : ""; asynchronous: true }
            readonly property bool aurora: (s.e?.a?.[0] ?? 0) > 0
            Loader { id: au; active: s.aurora; sourceComponent: Component { ShaderEffect { width: 480; height: 270; property real t: w.t; property vector4d a: ef.a; property real brio: 0; property real modo: 0; property color luz: "black"; property color bruma: "black"; property var foto: null; property var capas: null; property var ruido: f3; blending: false; fragmentShader: w.dir + "aurora.qsb" } } }
            ShaderEffectSource { id: cie; visible: false; sourceItem: au.item; hideSource: true; live: false; textureSize: Qt.size(480, 270); smooth: true }      // «live» dibujaría todo dos veces
            Connections { target: w; enabled: s.aurora; function onLatido() { cie.scheduleUpdate() } }
            ShaderEffect {
                id: ef; anchors.fill: parent; blending: s.opacity < 1
                property real t: w.t
                property real brio: s.e?.brio ?? 0
                property real modo: 0
                property color luz: s.e?.luz ?? "white"
                property color bruma: s.e?.bruma ?? "white"
                property vector4d a: s.e?.mira ? Qt.vector4d(w.mx, w.my, 0, 0) : s.e?.extra ? Qt.vector4d(Escenas.luna(w.ahora), (w.ahora % 60000) / 60000, 0, 0) : s.e?.a ? Qt.vector4d(s.e.a[0], s.e.a[1], s.e.a[2], s.e.a[3]) : Qt.vector4d(0, 0, 0, 0)
                property var foto: f1
                property var capas: f2
                property var ruido: f3
                property var suelo: f4
                property var cielo: cie
                fragmentShader: s.e ? w.dir + s.e.efecto + ".qsb" : ""
            }
            // las agujas del reloj de oro
            Loader { active: s.e?.extra === "agujas"; sourceComponent: Component {
                Item { x: lienzo.width / 2; y: lienzo.height / 2; scale: lienzo.k
                    readonly property date h: new Date(Math.floor(w.ahora / 5000) * 5000)
                    readonly property real minutos: h.getMinutes() + h.getSeconds() / 60
                    component Aguja: Image { property real eje: 0; x: -width / 2; y: -eje; transformOrigin: Item.Top; antialiasing: true; smooth: true; mipmap: true }
                    Item { rotation: (parent.h.getHours() % 12 + parent.minutos / 60) * 30; Aguja { source: w.dir + "reloj-de-oro/horas.png"; width: 70; height: 262; eje: 232 } }
                    Item { rotation: parent.minutos * 6; Aguja { source: w.dir + "reloj-de-oro/minutos.png"; width: 60; height: 390; eje: 360 } }
                    Rectangle { anchors.centerIn: parent; width: 22; height: 22; radius: 11; color: "#1a130c"; border.width: 2.5; border.color: "#e6b35c"; Rectangle { anchors.centerIn: parent; width: 9; height: 9; radius: 4.5; color: "#ffe2a2" } }
                } } }
        }
    }
    // ---- cualquier otra foto: motas de luz por encima
    Component { id: conMotas
        ShaderEffect { readonly property bool lista: false; property real t: w.t; property real brio: 0.45; property real modo: 0; property color luz: Qt.lighter(N.Tema.acentoKde, 1.25); property color bruma: "black"; property vector4d a: Qt.vector4d(0, 0, 0, 0); property var foto: null; property var capas: null; property var ruido: null; fragmentShader: w.dir + "motas.qsb" }
    }
    N.Ondas { id: ondas; guiada: w.anda; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } }
}
