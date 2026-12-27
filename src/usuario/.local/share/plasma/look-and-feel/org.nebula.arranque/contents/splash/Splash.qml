import QtQuick
// Pantalla de carga del escritorio: sigue donde la dejó el encendido, con la palabra «Kubuntu» ya completa y la misma sombra suave que la recorre.
// La fabrica hacer.py junto con la animación de encendido, para que las dos midan lo mismo.
Rectangle {
    id: raiz
    color: "black"
    property int stage: 0
    readonly property var medidas: [
        { x: 0, y: 0, w: 195, h: 206 },
        { x: 206, y: 59, w: 152, h: 150 },
        { x: 372, y: 0, w: 159, h: 209 },
        { x: 549, y: 59, w: 152, h: 150 },
        { x: 724, y: 55, w: 152, h: 151 },
        { x: 890, y: 20, w: 112, h: 186 },
        { x: 1018, y: 59, w: 152, h: 150 }
    ]
    readonly property real k: Math.round(height * 0.139) / 200      // la K mide lo mismo que en el encendido
    property real fase: -2
    function campana(u) { u = 1 - (u / 1.7) * (u / 1.7); return u > 0 ? u * u : 0 }
    Item {
        id: palabra
        width: 1170 * raiz.k; height: raiz.medidas[0].h * raiz.k
        x: Math.round((raiz.width - width) / 2); y: Math.round((raiz.height - height) / 2)
        opacity: 0
        NumberAnimation on opacity { to: 1; duration: 260; easing.type: Easing.OutCubic }
        Repeater {
            model: 7
            Image {
                required property int index
                readonly property var m: raiz.medidas[index]
                x: m.x * raiz.k; y: m.y * raiz.k; width: m.w * raiz.k; height: m.h * raiz.k
                source: "letras/l" + index + ".png"; smooth: true; mipmap: true
                opacity: 1 - 0.5 * raiz.campana(raiz.fase - index)
            }
        }
    }
    SequentialAnimation on fase {
        loops: Animation.Infinite
        PauseAnimation { duration: 500 }
        NumberAnimation { from: -2; to: 8.4; duration: 1900 }
        PauseAnimation { duration: 700 }
    }
}
