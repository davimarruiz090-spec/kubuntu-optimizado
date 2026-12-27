import QtQuick
import org.kde.plasma.components as PC3
import org.kde.plasma.core as PlasmaCore
// Superficie pulsable: realce suave, ayuda emergente y uso con teclado
Item {
    id: b
    property real radio: 12
    property color base: "transparent"
    property color realce: Qt.alpha(Tema.texto, 0.09)
    property string ayuda: ""
    property string nota: ""
    property bool enfocable: true
    property bool conRueda: false          // si es falso, la rueda sigue de largo (listas)
    property real giro: 0
    readonly property alias sobre: ma.containsMouse
    default property alias contenido: caja.data
    signal pulsado(int boton)
    signal rueda(real delta)
    activeFocusOnTab: enfocable
    Accessible.role: Accessible.Button
    Accessible.name: ayuda
    Accessible.onPressAction: b.pulsado(Qt.LeftButton)
    Keys.onReturnPressed: b.pulsado(Qt.LeftButton)
    Keys.onEnterPressed: b.pulsado(Qt.LeftButton)
    Keys.onSpacePressed: b.pulsado(Qt.LeftButton)
    scale: ma.pressed ? 0.955 : 1
    Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
    Rectangle { anchors.fill: parent; radius: b.radio; color: b.base; border.width: b.activeFocus ? 2 : 0; border.color: Tema.acento; Behavior on color { ColorAnimation { duration: 140 } } }
    Rectangle { anchors.fill: parent; radius: b.radio; color: b.realce; opacity: ma.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
    PlasmaCore.ToolTipArea {
        anchors.fill: parent; active: !b.enfocable && b.ayuda !== ""; mainText: b.ayuda; subText: b.nota
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onClicked: m => b.pulsado(m.button)
            onWheel: w => { w.accepted = b.conRueda; if (!b.conRueda) return; b.giro += w.angleDelta.y; if (Math.abs(b.giro) >= 120) { b.rueda(b.giro); b.giro = 0 } } }
    }
    Item { id: caja; anchors.fill: parent }      // encima de la zona de clic: así funcionan los botones que van dentro de otro
    Loader { active: b.enfocable && b.ayuda !== "" && ma.containsMouse; sourceComponent: Component { Item { PC3.ToolTip { parent: b; text: b.ayuda; delay: 600; margins: 6; visible: true } } } }
}
