import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.clock as Relojes
import org.kde.notificationmanager as Notis
import "../../../../../nebula/piezas" as N

PlasmoidItem {
    id: raiz
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    Plasmoid.icon: "preferences-system-time"
    toolTipMainText: ""; toolTipSubText: ""
    Relojes.Clock { id: reloj; trackSeconds: false }
    readonly property date ya: reloj.dateTime
    readonly property var loc: Qt.locale()
    readonly property var cfg: N.Tema.ajustes
    property string modo: "hora"                    // con la rueda pasa a "captura"
    onModoChanged: if (modo === "captura") vuelve.restart(); else raiz.expanded = false
    Timer { id: vuelve; interval: 12000; onTriggered: if (!raiz.expanded && !N.Estado.grabando) raiz.modo = "hora"; else restart() }
    // ---- avisos que asoman junto a la hora
    property var aviso: null
    Notis.Settings { id: conf; live: true }
    Notis.Notifications { id: avisos; limit: 5; showExpired: false; showDismissed: false; showJobs: false; sortMode: Notis.Notifications.SortByDate; groupMode: Notis.Notifications.GroupDisabled }
    Notis.Notifications { id: historial; limit: 60; showExpired: true; showDismissed: true; showJobs: false; sortMode: Notis.Notifications.SortByDate; sortOrder: Qt.DescendingOrder; groupMode: Notis.Notifications.GroupDisabled; Component.onCompleted: N.Estado.avisos = historial }
    function callado() { const h = conf.notificationsInhibitedUntil; return conf.notificationsInhibitedByApplication || (!isNaN(h.getTime()) && h.getTime() > Date.now()) }
    Connections {
        target: avisos
        function onRowsInserted(padre, a, b) {
            if (raiz.callado()) return
            const i = avisos.index(a, 0), R = Notis.Notifications
            raiz.mostrar({ icono: avisos.data(i, R.ApplicationIconNameRole) || avisos.data(i, R.IconNameRole) || "notifications", imagen: "", titulo: avisos.data(i, R.SummaryRole) || avisos.data(i, R.ApplicationNameRole) || "Aviso", texto: String(avisos.data(i, R.BodyRole) || "").replace(/<[^>]*>/g, " ").replace(/\s+/g, " ").trim(), musica: false })
        }
    }
    function mostrar(a) { aviso = a; asoma = true; esconde.restart() }
    property bool asoma: false
    Timer { id: esconde; interval: 6500; onTriggered: raiz.asoma = false }
    Connections { target: N.Estado; function onCancion(titulo, artista, caratula) { if (!raiz.asoma || raiz.aviso.musica) raiz.mostrar({ icono: "multimedia-player", imagen: caratula, titulo: titulo, texto: artista, musica: true }) } }
    // ---- capturas
    N.Orden { id: orden }
    function capturar() { const q = ({ region: "-r", pantalla: "-f", ventana: "-a" })[cfg.captura] ?? "-r"; raiz.modo = "hora"; orden.correr("sleep " + (cfg.retardo || 0.4) + "; spectacle " + q) }
    readonly property string grabador: "$HOME/.local/share/nebula/bin/nebula-grabar "
    Connections { target: N.Estado; function onGrabar() { raiz.grabar() } }
    property bool esperando: false                  // se está eligiendo la zona, o Spectacle sigue abierto
    function grabar() {
        if (N.Estado.grabando) { orden.correr(grabador + "parar", () => raiz.mirar()); return }
        raiz.expanded = false; esperando = true; arranca.restart(); orden.correr("sleep 0.4; " + grabador + (cfg.captura === "ventana" ? "ventana" : "region"))
    }
    Timer { id: arranca; interval: 4000 }
    function mirar() { orden.correr(grabador + "estado", t => { const e = t.trim(), g = e === "grabando"; if (g && !N.Estado.grabando) { N.Estado.desde = Date.now(); raiz.modo = "captura" } if (!g && N.Estado.grabando) raiz.modo = "hora"; N.Estado.grabando = g; if (e === "cerrado" && !arranca.running) raiz.esperando = false }) }
    Timer { interval: N.Estado.grabando ? 3000 : 1000; repeat: true; running: raiz.esperando; onTriggered: raiz.mirar() }
    property string crono: "00:00"
    Timer { interval: 1000; repeat: true; running: N.Estado.grabando; triggeredOnStart: true; onTriggered: { const s = Math.floor((Date.now() - N.Estado.desde) / 1000); raiz.crono = String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") } }

    compactRepresentation: Item {
        id: c
        // sin la raya que KDE pinta sobre una pieza abierta
        function sinRaya() { let q = c.parent; while (q) { if (q.expandedFeedback) { q.expandedFeedback.imagePath = ""; q.expandedFeedback.visible = false; return } q = q.parent } }
        onParentChanged: Qt.callLater(sinRaya)
        Connections { target: raiz; function onExpandedChanged() { c.sinRaya() } }
        readonly property real largo: Math.ceil((raiz.modo === "hora" ? hora.implicitWidth : cap.width) + (raiz.asoma ? chip.lleno + 12 : 0)) + 12
        Layout.minimumWidth: ancho; Layout.preferredWidth: ancho; Layout.maximumWidth: ancho; Layout.fillHeight: true
        property real ancho: largo
        Behavior on ancho { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; property real giro: 0
            onClicked: if (raiz.modo === "hora") N.Estado.abrirPanel("calendario")
            onWheel: w => { giro += w.angleDelta.y; if (Math.abs(giro) >= 120) { giro = 0; raiz.modo = raiz.modo === "hora" ? "captura" : "hora" } } }
        Row {
            id: hora; x: 6; anchors.verticalCenter: parent.verticalCenter; spacing: 9; opacity: raiz.modo === "hora" ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Rectangle { width: 5; height: 5; radius: 3; color: N.Tema.rojo; anchors.verticalCenter: parent.verticalCenter; visible: historial.unreadNotificationsCount > 0 }
            N.Texto { anchors.verticalCenter: parent.verticalCenter; text: raiz.loc.toString(raiz.ya, raiz.loc.timeFormat(Locale.ShortFormat)).toUpperCase().replace(/\s*([AP])\.?\s*M\.?/, " $1.M."); font.pixelSize: 13; font.weight: Font.Bold }
            Rectangle { width: 1; height: 13; color: Qt.alpha(N.Tema.texto, 0.22); anchors.verticalCenter: parent.verticalCenter }
            N.Texto { anchors.verticalCenter: parent.verticalCenter; text: raiz.loc.toString(raiz.ya, "ddd d MMM").replace(/\./g, ""); font.pixelSize: 11; color: N.Tema.tenue }
        }
        Rectangle {
            id: cap; x: 6; anchors.verticalCenter: parent.verticalCenter; width: f2.implicitWidth + 12; height: 28; radius: 14; color: N.Tema.alta; opacity: raiz.modo === "captura" ? 1 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Row { id: f2; x: 6; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                N.Ficha { icono: "photo_camera"; ayuda: "Capturar"; nota: "Una zona, la pantalla o la ventana, según las opciones"; tam: 15; base: "transparent"; conRueda: true; onRueda: raiz.modo = "hora"; onPulsado: raiz.capturar() }
                N.Ficha { icono: N.Estado.grabando ? "stop" : "videocam"; ayuda: N.Estado.grabando ? "Terminar y guardar el vídeo" : "Grabar la pantalla"; nota: N.Estado.grabando ? "" : "Elige una zona, o pulsa Intro para grabarla entera"; tam: 15; base: "transparent"; tinta: N.Tema.rojo; conRueda: true; onRueda: raiz.modo = "hora"; onPulsado: raiz.grabar() }
                N.Ficha { icono: "tune"; ayuda: "Opciones de captura"; tam: 15; base: raiz.expanded ? N.Tema.tarjeta : "transparent"; conRueda: true; onRueda: raiz.modo = "hora"; onPulsado: { vuelve.restart(); raiz.expanded = !raiz.expanded } }
                N.Texto { height: 24; rightPadding: 8; leftPadding: 2; text: raiz.crono; font.weight: Font.Bold; visible: N.Estado.grabando }
            }
        }
        N.Boton {
            id: chip
            readonly property bool doble: tx.text !== ""
            readonly property real lleno: Math.min(300, 34 + Math.max(tt.implicitWidth, tx.implicitWidth) + 14)
            x: (raiz.modo === "hora" ? hora.implicitWidth : cap.width) + 18; anchors.verticalCenter: parent.verticalCenter; width: raiz.asoma ? lleno : 0; height: 30; radio: 9; enfocable: false; clip: true; visible: width > 1; base: N.Tema.tarjeta; ayuda: ""
            Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
            onPulsado: { const m = raiz.aviso?.musica; raiz.asoma = false; N.Estado.abrirPanel(m ? "musica" : "calendario") }
            N.Portadilla { visible: !!raiz.aviso?.imagen; x: 5; y: 5; width: 20; height: 20; radio: 5; source: raiz.aviso?.imagen ?? "" }
            Kirigami.Icon { visible: !raiz.aviso?.imagen; x: 6; y: 6; width: 18; height: 18; source: raiz.aviso?.icono ?? "" }
            N.Texto { id: tt; x: 32; y: chip.doble ? 1 : 0; height: chip.doble ? 15 : 30; width: chip.lleno - 42; text: raiz.aviso?.titulo ?? ""; font.pixelSize: 11; font.weight: Font.Bold }
            N.Texto { id: tx; x: 32; y: 14; height: 14; width: chip.lleno - 42; visible: chip.doble; text: raiz.aviso?.texto ?? ""; font.pixelSize: 10; color: N.Tema.tenue }
        }
    }
    fullRepresentation: Item {
        Layout.preferredWidth: 300; Layout.minimumWidth: 300; Layout.maximumWidth: 300; Layout.preferredHeight: 176; Layout.minimumHeight: 176; Layout.maximumHeight: 176
        Rectangle { anchors { fill: parent; margins: 4 } radius: 18; color: N.Tema.panel }
        Column { anchors { fill: parent; margins: 14 } spacing: 8
            N.Texto { text: "¿Qué capturo?"; font.weight: Font.Bold; height: 20 }
            N.Segmentos { width: parent.width; parejo: true; valor: raiz.cfg.captura; opciones: [["pantalla", "Pantalla"], ["ventana", "Ventana"], ["region", "Región"]]; onElegido: k => raiz.cfg.captura = k }
            N.Texto { text: "¿Cuánto espero antes?"; font.weight: Font.Bold; height: 24 }
            N.Segmentos { width: parent.width; parejo: true; valor: String(raiz.cfg.retardo); opciones: [["0", "Nada"], ["3", "3 s"], ["5", "5 s"]]; onElegido: k => raiz.cfg.retardo = Number(k) }
        }
    }
}
