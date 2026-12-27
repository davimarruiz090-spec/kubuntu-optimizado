import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.private.mpris as Mpris
import org.kde.taskmanager as TaskManager
import "../../../../../nebula/piezas" as N
import "../../../../../nebula/piezas/Oficios.js" as Oficios

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.icon: "multimedia-player"
    toolTipMainText: ""; toolTipSubText: ""
    readonly property bool pie: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int lugar: Plasmoid.location
    // ---- lo que suena
    readonly property var rep: mpris.currentPlayer
    readonly property bool hay: rep !== null && rep !== undefined && (rep.track ?? "") !== ""
    readonly property bool sonando: hay && rep.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string titulo: hay ? rep.track : "Nada sonando"
    readonly property string artista: hay ? (rep.artist || rep.identity || "") : "Toca para elegir"
    readonly property string caratula: hay ? (rep.artUrl ?? "") : ""
    property real avance: 0
    Mpris.Mpris2Model { id: mpris }
    Timer { interval: 2500; repeat: true; triggeredOnStart: true; running: raiz.sonando; onTriggered: { raiz.rep.updatePosition(); const l = Number(raiz.rep.length ?? 0); raiz.avance = l > 0 ? Number(raiz.rep.position ?? 0) / l : 0 } }
    onSonandoChanged: N.Estado.suena = sonando
    onTituloChanged: if (sonando) anuncia.restart()
    Timer { id: anuncia; interval: 900; onTriggered: if (raiz.sonando) N.Estado.cancion(raiz.titulo, raiz.artista, raiz.caratula) }
    // ---- programas
    readonly property var cfg: N.Tema.ajustes
    readonly property var deFabrica: ["applications:systemsettings.desktop", "applications:org.kde.dolphin.desktop", "applications:org.kde.konsole.desktop", "preferred://browser"]
    TaskManager.VirtualDesktopInfo { id: escritorio }
    TaskManager.TasksModel {
        id: tareas
        filterByVirtualDesktop: false; filterByScreen: false; filterByActivity: false; groupMode: TaskManager.TasksModel.GroupApplications; groupInline: false; groupingWindowTasksThreshold: -1
        sortMode: TaskManager.TasksModel.SortManual; launchInPlace: true; separateLaunchers: false; hideActivatedLaunchers: true; virtualDesktop: escritorio.currentDesktop
        property bool lista: false
        onLauncherListChanged: if (lista) { raiz.cfg.fijados = Array.from(launcherList).join("|"); N.Estado.fijados = Array.from(launcherList) }
        Component.onCompleted: { launcherList = raiz.cfg.fijados ? raiz.cfg.fijados.split("|") : raiz.deFabrica; lista = true; N.Estado.fijados = Array.from(launcherList); raiz.modelo = tareas }
    }
    property var modelo: null
    Connections { target: N.Estado; function onFijar(app, si) { const u = app.indexOf(":") > 0 ? app : "applications:" + app; if (si) tareas.requestAddLauncher(u); else tareas.requestRemoveLauncher(u) } }
    function dato(i, r) { return tareas.data(i, r) }
    function pulsar(fila, m) {
        const i = tareas.makeModelIndex(fila)
        if (m.IsGroupParent) { ciclar(fila); return }
        if (m.IsWindow && m.IsActive) tareas.requestToggleMinimized(i); else tareas.requestActivate(i)
    }
    function ciclar(fila) {      // varias ventanas: va pasando de una a otra
        const A = TaskManager.AbstractTasksModel, n = tareas.rowCount(tareas.makeModelIndex(fila)); let activa = -1, ult = 0, cuando = 0
        for (let c = 0; c < n; ++c) { const h = tareas.makeModelIndex(fila, c); if (dato(h, A.IsActive)) activa = c; const l = Number(dato(h, A.LastActivated) ?? 0); if (l > cuando) { cuando = l; ult = c } }
        tareas.requestActivate(tareas.makeModelIndex(fila, activa < 0 ? ult : (activa + 1) % n))
    }
    function titulos(fila, m) { if (!m.IsGroupParent) return m.IsWindow ? String(m.display ?? "") : ""; const n = tareas.rowCount(tareas.makeModelIndex(fila)), r = []; for (let c = 0; c < Math.min(n, 6); ++c) r.push(String(dato(tareas.makeModelIndex(fila, c), Qt.DisplayRole) ?? "")); return r.join("\n") }
    // después de arrastrar: guarda los fijados en el orden en que quedaron
    function guardarOrden() { const A = TaskManager.AbstractTasksModel, l = Array.from(tareas.launcherList), r = []; for (let f = 0; f < tareas.count; ++f) { const p = tareas.launcherPosition(dato(tareas.makeModelIndex(f), A.LauncherUrlWithoutIcon)); if (p >= 0 && r.indexOf(l[p]) < 0) r.push(l[p]) } if (r.length === l.length && r.join() !== l.join()) tareas.launcherList = r }
    N.Orden { id: orden }

    fullRepresentation: Item {
        id: c
        readonly property real largo: 28 + caja.implicitWidth + 24
        readonly property real alto: 22 + caja.implicitHeight + 22
        Layout.minimumWidth: raiz.pie ? 0 : largo; Layout.preferredWidth: raiz.pie ? 46 : largo; Layout.maximumWidth: raiz.pie ? Infinity : largo; Layout.fillHeight: !raiz.pie; Layout.fillWidth: raiz.pie
        Layout.minimumHeight: raiz.pie ? alto : 0; Layout.preferredHeight: raiz.pie ? alto : 46; Layout.maximumHeight: raiz.pie ? alto : Infinity
        N.Fuente { }
        N.Concha { }
        Grid {
            id: caja
            x: raiz.pie ? 0 : 24; y: raiz.pie ? 26 : 0; columns: raiz.pie ? 1 : 2; spacing: raiz.pie ? 6 : 4
            // ---- música
            Item {
                width: raiz.pie ? c.width : 238; height: raiz.pie ? 40 : c.height
                N.Boton {
                    anchors.centerIn: parent; width: raiz.pie ? 38 : 236; height: 38; radio: 14; enfocable: false; base: N.Tema.mez(N.Tema.panel, N.Tema.tarjeta, 0.75); conRueda: true
                    ayuda: raiz.hay ? raiz.titulo : "Música"; nota: raiz.hay ? raiz.artista : "Lo que suene en el navegador o en Elisa aparece aquí"
                    onPulsado: b => { if (b === Qt.MiddleButton && raiz.hay) raiz.rep.PlayPause(); else N.Estado.abrirPanel("musica") }
                    onRueda: d => { const n = mpris.rowCount(); if (n > 1) mpris.currentIndex = (mpris.currentIndex + (d < 0 ? 1 : n - 1)) % n }
                    N.Aro { x: raiz.pie ? 3 : 14; y: 3; width: 32; height: 32; grosor: 2; valor: raiz.hay ? raiz.avance : 0; color: N.Tema.acento
                        Rectangle { anchors.centerIn: parent; width: 27; height: 27; radius: 14; color: N.Tema.alta; visible: car.status !== Image.Ready; N.Icono { anchors.centerIn: parent; nombre: "music_note"; tam: 15; color: N.Tema.gris } }
                        N.Portadilla { id: car; anchors.centerIn: parent; width: 27; height: 27; radio: 14; source: raiz.caratula } }
                    Column { visible: !raiz.pie; x: 54; width: 116; anchors.verticalCenter: parent.verticalCenter; spacing: -3
                        N.Texto { width: parent.width; text: raiz.titulo; font.pixelSize: 12; font.weight: Font.Bold }
                        N.Texto { width: parent.width; text: raiz.artista; font.pixelSize: 10; color: N.Tema.tenue } }
                    Row { visible: !raiz.pie; anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } spacing: -1
                        Repeater { model: ["fast_rewind", "play", "fast_forward"]
                            N.Boton { required property string modelData; required property int index; width: 21; height: 24; radio: 10; enfocable: false; onPulsado: { if (!raiz.hay) { N.Estado.abrirPanel("musica"); return } index === 0 ? raiz.rep.Previous() : index === 1 ? raiz.rep.PlayPause() : raiz.rep.Next() }
                                N.Icono { anchors.centerIn: parent; tam: index === 1 ? 15 : 14; nombre: index === 1 ? (raiz.sonando ? "pause" : "play_arrow") : index ? "skip_next" : "skip_previous"; color: raiz.hay ? N.Tema.gris : Qt.alpha(N.Tema.gris, 0.5) } } } }
                }
            }
            // ---- programas fijados y abiertos
            Grid {
                id: fila
                columns: raiz.pie ? 1 : 99
                move: Transition { NumberAnimation { properties: "x,y"; duration: 170; easing.type: Easing.OutCubic } }
                add: Transition { NumberAnimation { properties: "scale"; from: 0.4; to: 1; duration: 190; easing.type: Easing.OutBack } }
                Repeater {
                    id: lista; model: raiz.modelo
                    delegate: Item {
                        id: t
                        required property int index; required property var model
                        readonly property bool abierto: model.IsWindow === true || model.IsGroupParent === true
                        readonly property int cuantas: model.IsGroupParent ? model.ChildCount : 1
                        readonly property bool activo: model.IsActive === true
                        readonly property bool llama: model.IsDemandingAttention === true
                        readonly property bool tenido: N.Tema.ajustes.iconosTenidos
                        readonly property var nom: Oficios.de(String(model.LauncherUrlWithoutIcon ?? ""), String(model.AppName ?? ""))
                        width: raiz.pie ? c.width : 45; height: raiz.pie ? 45 : c.height
                        function donde() { const l = raiz?.modelo; if (l && width > 0) l.requestPublishDelegateGeometry(l.makeModelIndex(index), Qt.rect(0, 0, width, height), t) }
                        Component.onCompleted: Qt.callLater(donde)
                        onXChanged: Qt.callLater(donde)
                        onAbiertoChanged: Qt.callLater(donde)
                        // luz suave detrás del que se señala o pide atención
                        Rectangle { anchors.centerIn: ic; width: 34; height: 34; radius: 11; color: N.Tema.acento; opacity: t.llama ? 0.45 : ma.containsMouse ? 0.17 : t.activo ? 0.10 : 0; Behavior on opacity { NumberAnimation { duration: 140 } } }
                        Kirigami.Icon {
                            id: ic; anchors.centerIn: parent; width: 24; height: 24; source: t.model.decoration; opacity: t.model.IsStartup ? 0.5 : t.model.IsMinimized ? 0.75 : 1; scale: ma.pressed ? 0.88 : ma.containsMouse ? 1.12 : 1; Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                            layer.enabled: t.tenido
                            layer.effect: MultiEffect { saturation: t.abierto ? -0.55 : -1; colorization: t.abierto ? 0.62 : 0; colorizationColor: N.Tema.acento; brightness: N.Tema.claro ? -0.08 : t.abierto ? 0.02 : 0 }
                        }
                        // punto de «abierto», pegado al borde de la pantalla
                        Rectangle { visible: t.abierto; width: 4; height: 4; radius: 2; color: t.activo ? N.Tema.acento : N.Tema.gris
                            x: raiz.lugar === PlasmaCore.Types.LeftEdge ? 3 : raiz.lugar === PlasmaCore.Types.RightEdge ? parent.width - 7 : (parent.width - 4) / 2; y: raiz.pie ? (parent.height - 4) / 2 : raiz.lugar === PlasmaCore.Types.TopEdge ? 3 : parent.height - 7 }
                        // número de ventanas
                        Rectangle { visible: t.cuantas > 1; x: ic.x + 17; y: ic.y - 5; width: 14; height: 14; radius: 7; color: N.Tema.acento; N.Texto { anchors.centerIn: parent; text: t.cuantas; font.pixelSize: 9; font.weight: Font.Black; color: N.Tema.sobreAcento } }
                        PlasmaCore.ToolTipArea {
                            anchors.fill: parent; active: !arrastre.active; mainText: t.nom[0]; subText: t.abierto ? raiz.titulos(t.index, t.model) : t.nom[1]
                            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                                onClicked: e => { if (e.button === Qt.RightButton) opciones.abrir(t); else if (e.button === Qt.MiddleButton) tareas.requestNewInstance(tareas.makeModelIndex(t.index)); else raiz.pulsar(t.index, t.model) } }
                        }
                        // arrastrar para cambiar el orden
                        DragHandler { id: arrastre; target: null; xAxis.enabled: !raiz.pie; yAxis.enabled: raiz.pie; acceptedButtons: Qt.LeftButton
                            onActiveChanged: if (!active) Qt.callLater(raiz.guardarOrden)
                            onTranslationChanged: { const p = raiz.pie ? centroid.position.y : centroid.position.x, l = raiz.pie ? t.height : t.width, d = p < -6 ? -1 : p > l + 6 ? 1 : 0; if (d && t.index + d >= 0 && t.index + d < lista.count && !pausa.running) { pausa.restart(); tareas.move(t.index, t.index + d) } } }
                        Timer { id: pausa; interval: 190 }
                    }
                }
            }
        }
    }
    // ---- clic derecho
    PlasmaExtras.Menu {
        id: opciones
        placement: raiz.lugar === PlasmaCore.Types.TopEdge ? PlasmaExtras.Menu.BottomPosedLeftAlignedPopup : raiz.lugar === PlasmaCore.Types.LeftEdge ? PlasmaExtras.Menu.RightPosedTopAlignedPopup : raiz.lugar === PlasmaCore.Types.RightEdge ? PlasmaExtras.Menu.LeftPosedTopAlignedPopup : PlasmaExtras.Menu.TopPosedLeftAlignedPopup
        function sumar(texto, icono, f) { const x = uno.createObject(opciones, { text: texto, icon: icono }); x.clicked.connect(f); addMenuItem(x) }
        function raya() { addMenuItem(uno.createObject(opciones, { separator: true })) }
        function abrir(t) {
            const i = tareas.makePersistentModelIndex(t.index), m = t.model, url = String(m.LauncherUrlWithoutIcon ?? ""), app = url.replace(/^applications:/, ""), fijo = tareas.launcherPosition(url) !== -1, suyo = url !== "" && url !== "undefined"
            const nueva = m.CanLaunchNewInstance === true, abierto = t.abierto, varias = t.cuantas
            const fin = () => {
                if (suyo) sumar(fijo ? "Quitar del dock" : "Fijar en el dock", fijo ? "window-unpin" : "window-pin", () => fijo ? tareas.requestRemoveLauncher(url) : tareas.requestAddLauncher(url))
                if (nueva) sumar(abierto ? "Abrir otra ventana" : "Abrir", "window-new", () => tareas.requestNewInstance(i))
                if (abierto) sumar(varias > 1 ? "Cerrar las " + varias + " ventanas" : "Cerrar", "window-close", () => tareas.requestClose(i))
                openRelative()
            }
            clearMenuItems(); visualParent = t
            orden.correr("$HOME/.local/share/nebula/bin/nebula-acciones '" + (suyo ? app : "").replace(/'/g, "") + "'", s => { let l = []; try { l = JSON.parse(s) } catch (e) { } const visto = {}; for (const a of l) { if (visto[a[0]]) continue; visto[a[0]] = 1; sumar(a[0], a[1], () => orden.correr("setsid -f " + a[2] + " >/dev/null 2>&1")) } if (l.length) raya(); fin() })
        }
    }
    Component { id: uno; PlasmaExtras.MenuItem { } }
}
