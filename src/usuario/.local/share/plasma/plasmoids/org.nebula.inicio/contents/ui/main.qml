import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import "../../../../../nebula/piezas" as N

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    Plasmoid.icon: "start-here-kde"
    Plasmoid.onActivated: N.Estado.abrirMenu("")
    toolTipMainText: ""; toolTipSubText: ""
    property int vuelta: 0                    // cambia cuando se instala o quita un programa
    property string pagina: "apps"
    readonly property alias programas: modelo
    readonly property alias buscador: corredor
    readonly property alias recientes: ultimas
    function cerrar() { menu.cerrar() }
    function lanzar(o) { menu.cerrar(); orden.correr(o) }
    N.Orden { id: orden }
    Kicker.RootModel {
        id: modelo
        autoPopulate: false; appletInterface: raiz; appNameFormat: 2; flat: true; sorted: true; showSeparators: false; showTopLevelItems: true
        showAllApps: true; showAllAppsCategorized: false; showRecentApps: false; showRecentDocs: false; showPowerSession: false; showFavoritesPlaceholder: true; highlightNewlyInstalledApps: false
        Component.onCompleted: { favoritesModel.initForClient("org.kde.plasma.kickoff.favorites.instance-3"); refresh() }
        onRefreshed: raiz.vuelta++
    }
    Kicker.RunnerModel { id: corredor; appletInterface: raiz; mergeResults: true; favoritesModel: modelo.favoritesModel }
    Kicker.RecentUsageModel { id: ultimas; favoritesModel: modelo.favoritesModel; shownItems: Kicker.RecentUsageModel.OnlyApps }
    property double cerradoEn: 0
    N.Flotante {
        id: menu; ancho: 774; alto: 558
        contenido: Component { Menu { } }
        onAbierta: { N.Estado.menuAbierto = true; pieza?.listo() }
        onCerrada: { N.Estado.menuAbierto = false; raiz.cerradoEn = Date.now(); corredor.query = "" }
    }
    Connections { target: N.Estado
        function onAbrirMenu(p) {
            if (menu.abierto && (p === "" || p === raiz.pagina)) { menu.cerrar(); return }
            if (!menu.abierto && p === "" && Date.now() - raiz.cerradoEn < 260) return
            raiz.pagina = p || "apps"; if (!menu.abierto) menu.abrir()
        }
        function onAbrirPanel() { menu.cerrar() }
        function onAbrirSesion() { menu.cerrar() }
    }
    fullRepresentation: Item {
        Layout.minimumWidth: 66; Layout.preferredWidth: 66; Layout.maximumWidth: 66; Layout.fillHeight: true
        N.Fuente { }
        N.Concha { }
        N.Boton {
            x: 25; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 28; radio: 14; enfocable: false; ayuda: "Inicio"; nota: "También con la tecla Windows"; base: N.Estado.menuAbierto ? Qt.alpha(N.Tema.acento, 0.20) : "transparent"
            onPulsado: N.Estado.abrirMenu("")
            N.Kanji { anchors.centerIn: parent; text: "猫"; font.pixelSize: 16; color: N.Tema.acento }
        }
    }
}
