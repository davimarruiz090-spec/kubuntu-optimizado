import QtQuick
import org.kde.kirigami as Kirigami
// Lleva los colores del sistema al Tema compartido (tiene que estar dentro de una ventana)
Item {
    id: f
    width: 0; height: 0
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    readonly property color a: Kirigami.Theme.focusColor
    readonly property color b: Kirigami.Theme.backgroundColor
    readonly property color t: Kirigami.Theme.textColor
    function copiar() { if (a.a > 0 && b.a > 0 && t.a > 0 && !Qt.colorEqual(b, t)) { Tema.acentoKde = a; Tema.baseKde = b } }
    onAChanged: Qt.callLater(copiar)
    onBChanged: Qt.callLater(copiar)
    onTChanged: Qt.callLater(copiar)
    onWindowChanged: Qt.callLater(copiar)
    Component.onCompleted: Qt.callLater(copiar)
}
