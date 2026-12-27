import QtQuick
import QtQuick.Layouts
import "../../../../../nebula/piezas" as N

FocusScope {
    ColumnLayout {
        anchors.fill: parent; spacing: 10
        N.Texto { Layout.leftMargin: 6; text: "¿Qué quieres cambiar?"; font.pixelSize: 14; font.weight: Font.Bold }
        GridLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; columns: 3; columnSpacing: 9; rowSpacing: 9
            Repeater {
                model: [["wifi", "Internet y Wi-Fi", "Redes y contraseñas", "systemsettings kcm_networkmanagement"], ["volume_up", "Sonido", "Altavoces y micrófono", "systemsettings kcm_pulseaudio"], ["bluetooth", "Bluetooth", "Audífonos, mandos…", "systemsettings kcm_bluetooth"], ["monitor", "Pantalla", "Tamaño y resolución", "systemsettings kcm_kscreen"], ["keyboard", "Teclado", "Idioma y atajos", "systemsettings kcm_keyboard"], ["mouse", "Ratón", "Velocidad y clics", "systemsettings kcm_mouse"], ["print", "Impresoras", "Agregar o quitar", "systemsettings kcm_printer_manager"], ["shopping_bag", "Tienda de programas", "Instalar y desinstalar", "gtk-launch org.kde.discover"], ["system_update", "Actualizaciones", "Ver y poner al día", "panel:ajustes"], ["palette", "Fondos y colores", "Cambiar el paisaje", "panel:fondos"], ["bolt", "Energía", "Pantalla y ahorro", "systemsettings kcm_powerdevilprofilesconfig"], ["settings", "Ver todo", "Ajustes del sistema", "systemsettings"]]
                N.Boton { required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.fillHeight: true; radio: 16; base: N.Tema.tarjeta; ayuda: ""; Accessible.name: modelData[1]; onPulsado: modelData[3].startsWith("panel:") ? N.Estado.abrirPanel(modelData[3].slice(6)) : raiz.lanzar(modelData[3])
                    Rectangle { x: 13; anchors.verticalCenter: parent.verticalCenter; width: 34; height: 34; radius: 11; color: N.Tema.acento; N.Icono { anchors.centerIn: parent; nombre: modelData[0]; tam: 18; color: N.Tema.sobreAcento } }
                    Column { x: 58; width: parent.width - 64; anchors.verticalCenter: parent.verticalCenter; spacing: 0; N.Texto { width: parent.width; text: modelData[1]; font.pixelSize: 12; font.weight: Font.Bold } N.Texto { width: parent.width; text: modelData[2]; font.pixelSize: 10; color: N.Tema.tenue } } }
            }
        }
    }
}
