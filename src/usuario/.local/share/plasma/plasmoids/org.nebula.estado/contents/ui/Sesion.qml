import QtQuick
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sesiones
import "../../../../../nebula/piezas" as N
// Menú de sesión a pantalla completa. Nada se apaga hasta elegir un botón; Esc o un clic fuera lo cierran.
Item {
    id: s
    function mostrar() { if (!v.visible) v.toggle(); fondo.forceActiveFocus(); entra.restart() }
    function cerrar() { if (v.visible) v.toggle() }
    // sin «Suspender»: esta PC arranca desde una USB y al dormirse no despierta (ver /etc/systemd/sleep.conf.d/nebula-usb.conf)
    readonly property var acciones: [["lock", "Bloquear", () => raiz.sesiones.lock()], ["logout", "Cerrar sesión", () => raiz.sesiones.requestLogout(Sesiones.SessionManagement.Skip)], ["restart_alt", "Reiniciar", () => raiz.sesiones.requestReboot(Sesiones.SessionManagement.Skip)], ["power_settings_new", "Apagar", () => raiz.sesiones.requestShutdown(Sesiones.SessionManagement.Skip)]]
    property int foco: 0
    function hacer(i) { cerrar(); espera.cual = i; espera.restart() }
    Timer { id: espera; property int cual: 0; interval: 220; onTriggered: s.acciones[cual][2]() }
    Kicker.DashboardWindow {
        id: v
        backgroundColor: Qt.rgba(0, 0, 0, 0.55)
        onKeyEscapePressed: s.cerrar()
        mainItem: FocusScope {
            id: fondo; focus: true; width: v.width; height: v.height
            Keys.onEscapePressed: s.cerrar()
            Keys.onLeftPressed: s.foco = (s.foco + s.acciones.length - 1) % s.acciones.length
            Keys.onRightPressed: s.foco = (s.foco + 1) % s.acciones.length
            Keys.onReturnPressed: s.hacer(s.foco)
            Keys.onEnterPressed: s.hacer(s.foco)
            MouseArea { anchors.fill: parent; onClicked: s.cerrar() }
            Column {
                id: centro; anchors.centerIn: parent; spacing: 34
                Row {
                    spacing: 26
                    Repeater {
                        model: s.acciones
                        Item {
                            required property int index; required property var modelData
                            readonly property bool esta: s.foco === index
                            width: 124; height: 164
                            Rectangle { id: r; anchors.horizontalCenter: parent.horizontalCenter; width: 112; height: 112; radius: 56; color: parent.esta ? N.Tema.acento : Qt.rgba(1, 1, 1, 0.16); scale: parent.esta ? 1.06 : 1
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                                N.Icono { anchors.centerIn: parent; nombre: modelData[0]; tam: 52; color: esta ? N.Tema.sobreAcento : "#ffffff" } }
                            N.Texto { anchors { top: r.bottom; topMargin: 16; horizontalCenter: parent.horizontalCenter } text: modelData[1]; font.pixelSize: 16; font.weight: Font.Bold; color: "#ffffff" }
                            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: s.foco = index; onClicked: s.hacer(index) }
                        }
                    }
                }
                N.Texto { anchors.horizontalCenter: parent.horizontalCenter; text: "Pulsa Esc o haz clic fuera para volver"; font.pixelSize: 14; color: "#b8ffffff" }
            }
        }
    }
    ParallelAnimation { id: entra
        NumberAnimation { target: centro; property: "opacity"; from: 0; to: 1; duration: 200 }
        NumberAnimation { target: centro; property: "scale"; from: 0.92; to: 1; duration: 240; easing.type: Easing.OutCubic } }
}
