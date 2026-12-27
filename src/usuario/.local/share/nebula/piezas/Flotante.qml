import QtQuick
import QtQuick.Effects
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
// Ventana flotante. No existe hasta que se abre, y un rato después de cerrarla se destruye para devolver la memoria.
// Se abre centrada; se agarra de cualquier hueco sin botones y se arrastra. Una vez movida se queda abierta hasta que se cierra.
// La X sale al acercar el ratón a su esquina, y se queda fija si la ventana se movió.
Item {
    id: f
    visible: false
    property Component contenido
    property int ancho: 800
    property int alto: 540
    readonly property int aire: 30           // hueco para la sombra
    property var ventana: null
    property bool movida: false
    readonly property bool abierto: ventana !== null && ventana.visible
    readonly property var pieza: ventana ? ventana.pieza : null
    signal abierta()
    signal cerrada()
    function abrir() { suelta.stop(); movida = false; if (!ventana) ventana = molde.createObject(f); ventana.centrar(); ventana.visible = true; ventana.requestActivate(); ventana.centrar() }
    function cerrar() { if (ventana) ventana.visible = false }
    Timer { id: suelta; interval: 30000; onTriggered: if (f.ventana && !f.ventana.visible) { f.ventana.destroy(); f.ventana = null; basura.restart() } }
    Timer { id: basura; interval: 1500; onTriggered: gc() }
    Component {
        id: molde
        PlasmaCore.Dialog {
            id: v
            property alias pieza: carga.item
            backgroundHints: PlasmaCore.Dialog.NoBackground
            location: PlasmaCore.Types.Floating
            hideOnWindowDeactivate: !f.movida
            // KDE no deja arrastrar lo que está «siempre encima»: mientras se mueve es una ventana normal, y al soltarla vuelve a quedar encima
            type: agarre.va ? PlasmaCore.Dialog.Normal : PlasmaCore.Dialog.Dock
            function centrar() { const g = Plasmoid.containment.screenGeometry; x = Math.round(g.x + (g.width - width) / 2); y = Math.round(g.y + (g.height - height) / 2) }
            onVisibleChanged: { if (visible) { centrar(); entra.restart(); f.abierta() } else { f.movida = false; suelta.restart(); f.cerrada() } }
            onWidthChanged: if (visible && !f.movida) centrar()
            onHeightChanged: if (visible && !f.movida) centrar()
            mainItem: FocusScope {
                focus: true
                width: f.ancho + f.aire * 2; height: f.alto + f.aire * 2
                Keys.onEscapePressed: f.cerrar()
                HoverHandler { id: cerca; readonly property bool esquina: hovered && point.position.x > parent.width - 130 && point.position.y < 120 }
                RectangularShadow { anchors.fill: tarjeta; offset.y: 5; radius: tarjeta.radius; blur: 26; spread: 0; color: Qt.rgba(0, 0, 0, 0.42); opacity: tarjeta.opacity; scale: tarjeta.scale }
                Rectangle {
                    id: tarjeta; x: f.aire; y: f.aire; width: f.ancho; height: f.alto; radius: 20; color: Tema.panel; border.width: 1; border.color: Tema.borde
                    Fuente { }
                    // va debajo del contenido: solo le llegan los clics que ningún botón quiso
                    MouseArea {
                        id: agarre; anchors.fill: parent; hoverEnabled: true
                        property point desde
                        property bool va: false
                        onPressed: m => { desde = Qt.point(m.x, m.y); va = false }
                        onPositionChanged: m => { if (!pressed) va = false; else if (!va && Math.hypot(m.x - desde.x, m.y - desde.y) > 5) { va = true; f.movida = true; v.startSystemMove() } }
                        onDoubleClicked: { f.movida = false; v.centrar() }
                    }
                    Loader { id: carga; anchors.fill: parent; focus: true; sourceComponent: f.contenido }
                    // asa: dice que la ventana se puede mover
                    Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 5; width: agarre.containsMouse && agarre.mouseY < 40 || agarre.va && agarre.pressed ? 54 : 38; height: 4; radius: 2; color: Tema.texto; opacity: agarre.containsMouse && agarre.mouseY < 40 ? 0.45 : 0.20; Behavior on width { NumberAnimation { duration: 140 } } Behavior on opacity { NumberAnimation { duration: 140 } } }
                    // cerrar
                    Boton { visible: opacity > 0; opacity: f.movida || cerca.esquina ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 160 } } x: parent.width - 15; y: -13; width: 28; height: 28; radio: 14; base: Tema.acento; realce: Qt.alpha("#000000", 0.16); ayuda: "Cerrar"; onPulsado: f.cerrar(); Icono { anchors.centerIn: parent; nombre: "close"; tam: 17; color: Tema.sobreAcento } }
                }
                ParallelAnimation { id: entra
                    NumberAnimation { target: tarjeta; property: "scale"; from: 0.955; to: 1; duration: 210; easing.type: Easing.OutCubic }
                    NumberAnimation { target: tarjeta; property: "opacity"; from: 0; to: 1; duration: 150 } }
            }
        }
    }
}
