import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager
import "../../../../../nebula/piezas" as N

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.icon: "user-desktop"
    toolTipMainText: ""; toolTipSubText: ""
    readonly property var cifras: ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
    readonly property var ids: info.desktopIds
    readonly property int actual: Math.max(0, ids.indexOf(info.currentDesktop))
    TaskManager.VirtualDesktopInfo { id: info }
    function ir(i) { if (i >= 0 && i < ids.length) DBus.SessionBus.asyncCall({ service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin", member: "setCurrentDesktop", arguments: [new DBus.int32(i + 1)], signature: "(i)" }) }
    function vista() { DBus.SessionBus.asyncCall({ service: "org.kde.kglobalaccel", path: "/component/kwin", iface: "org.kde.kglobalaccel.Component", member: "invokeShortcut", arguments: ["Overview"], signature: "(s)" }) }
    // ventana que se está usando
    TaskManager.TasksModel { id: ventanas; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false }
    // ventanas por escritorio, contadas de la misma lista
    property var cuentas: ({})
    // ¿hay algo que tape el fondo o un juego? Entonces el fondo y las barras de sonido se quedan quietos
    readonly property var juegos: /steam_app|minecraft|mcpelauncher|gamescope|\.exe$|lutris|heroic|retroarch|among|supertux|xonotic|0ad|hedgewars|godot/i
    function contar() { let tapa = false, hay = false; const g = Plasmoid.containment.screenGeometry, total = Math.max(1, g.width * g.height); const c = {}, A = TaskManager.AbstractTasksModel; for (let i = 0; i < ventanas.count; ++i) { const x = ventanas.index(i, 0); if (!ventanas.data(x, A.IsWindow)) continue; const d = ventanas.data(x, A.IsOnAllVirtualDesktops) ? ids : (ventanas.data(x, A.VirtualDesktops) ?? []); for (const k of d) c[k] = (c[k] ?? 0) + 1; if (d.indexOf(info.currentDesktop) >= 0 && !ventanas.data(x, A.IsMinimized)) { hay = true; const q = ventanas.data(x, A.Geometry); if (ventanas.data(x, A.IsMaximized) || ventanas.data(x, A.IsFullScreen) || (q && q.width * q.height > total * 0.72) || juegos.test(String(ventanas.data(x, A.AppId) ?? ""))) tapa = true } } cuentas = c; N.Estado.tapado = tapa; N.Estado.conVentanas = hay }
    Timer { id: cuenta; interval: 250; onTriggered: raiz.contar() }
    Connections { target: ventanas
        function onCountChanged() { cuenta.restart() }
        function onDataChanged(a, b, roles) { const A = TaskManager.AbstractTasksModel; if (!roles || !roles.length || [A.VirtualDesktops, A.IsMaximized, A.IsFullScreen, A.IsMinimized, A.Geometry].some(r => roles.indexOf(r) >= 0)) cuenta.restart() } }
    property string nombre: ""
    property var icono: ""
    function leer() { const i = ventanas.activeTask; const n = i && i.valid ? ventanas.data(i, TaskManager.AbstractTasksModel.AppName) : ""; if (!n && (N.Estado.menuAbierto || N.Estado.panelAbierto !== "")) return; nombre = n || ""; if (n) icono = ventanas.data(i, Qt.DecorationRole) }
    Connections { target: ventanas; function onActiveTaskChanged() { Qt.callLater(raiz.leer) } }
    Connections { target: N.Estado; function onMenuAbiertoChanged() { if (!N.Estado.menuAbierto) espera.restart() } function onPanelAbiertoChanged() { if (N.Estado.panelAbierto === "") espera.restart() } }
    Timer { id: espera; interval: 350; onTriggered: raiz.leer() }
    onActualChanged: cuenta.restart()
    Component.onCompleted: { leer(); cuenta.restart() }
    fullRepresentation: Item {
        readonly property real largo: fila.implicitWidth + 6
        Layout.minimumWidth: largo; Layout.preferredWidth: largo; Layout.maximumWidth: largo; Layout.fillHeight: true
        Row {
            id: fila; anchors.verticalCenter: parent.verticalCenter; spacing: 3
            Repeater {
                model: raiz.ids
                N.Boton {
                    id: b
                    required property int index
                    required property var modelData
                    readonly property bool aqui: index === raiz.actual
                    width: 24; height: 24; radio: 12; enfocable: false; conRueda: true; base: N.Tema.alta
                    ayuda: "Escritorio " + (index + 1); nota: aqui ? "Aquí estás" : b.n > 0 ? b.n + (b.n === 1 ? " ventana" : " ventanas") : "Vacío"
                    onPulsado: raiz.ir(index)
                    onRueda: d => raiz.ir(raiz.actual + (d < 0 ? 1 : -1))
                    readonly property int n: raiz.cuentas[modelData] ?? 0
                    N.Kanji { anchors.centerIn: parent; text: raiz.cifras[b.index] ?? (b.index + 1); font.pixelSize: 13; color: b.aqui ? N.Tema.acento : N.Tema.texto; opacity: b.aqui ? 1 : b.n > 0 ? 0.9 : 0.62 }
                    Rectangle { visible: !b.aqui && b.n > 0; width: 3; height: 3; radius: 2; color: N.Tema.acento; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 1 } }
                }
            }
            Item { width: 12; height: 1 }
            N.Boton {
                id: v
                readonly property bool hay: raiz.nombre !== ""
                width: Math.min(230, 38 + t.implicitWidth); height: 24; radio: 12; enfocable: false; ayuda: "Ver todas las ventanas"; onPulsado: raiz.vista()
                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Rectangle { width: 24; height: 24; radius: 12; color: N.Tema.alta
                    Kirigami.Icon { anchors.centerIn: parent; width: 15; height: 15; visible: v.hay; source: raiz.icono }
                    N.Icono { anchors.centerIn: parent; visible: !v.hay; nombre: "desktop_windows"; tam: 13; color: N.Tema.gris } }
                N.Texto { id: t; x: 30; width: parent.width - 32; height: 24; text: v.hay ? raiz.nombre : "Escritorio"; font.weight: Font.Bold }
            }
        }
    }
}
