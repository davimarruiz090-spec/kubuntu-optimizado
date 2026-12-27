import QtQuick
import QtQuick.Layouts
import org.kde.plasma.clock as Relojes
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.networkmanagement as NM
import org.kde.bluezqt as BluezQt
import org.kde.ksysguard.sensors as Sensores
import "../../../../../nebula/piezas" as N
import "frases.js" as Frases

FocusScope {
    id: q
    readonly property var loc: Qt.locale()
    readonly property date ya: reloj.dateTime
    property string lista: raiz.pagina === "redes" ? "redes" : raiz.pagina === "bluetooth" ? "bluetooth" : ""
    function verLista(l) { lista = l }
    function volver() { lista = ""; raiz.pagina = "rapidos" }
    Relojes.Clock { id: reloj; trackSeconds: false }
    Sensores.Sensor { id: tiempoOn; sensorId: "os/system/uptime"; updateRateLimit: 30000 }
    Sensores.Sensor { id: apoyo; sensorId: "memory/swap/usedPercent"; updateRateLimit: 3000 }
    Sensores.Sensor { id: baja; sensorId: "network/all/download"; updateRateLimit: 3000 }
    Mpris.Mpris2Model { id: mpris }
    readonly property var rep: mpris.currentPlayer
    readonly property bool suena: !!rep && (rep.track ?? "") !== ""
    readonly property int h: ya.getHours()
    function ult(k) { N.Estado.vuelta; const l = N.Estado.hist[k]; return l.length ? l[l.length - 1] : 0 }
    // ---------------- tarjeta personal
    Rectangle {
        width: 234; height: parent.height; radius: 20; color: N.Tema.tarjeta
        N.Portadilla { anchors.fill: parent; radio: 20; source: q.suena && (q.rep.artUrl ?? "") !== "" ? q.rep.artUrl : N.Estado.fondo; sourceSize: Qt.size(16, 32); opacity: 0.80 }
        Rectangle { anchors.fill: parent; radius: 20; gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(N.Tema.panel, 0.30) } GradientStop { position: 1; color: Qt.alpha(N.Tema.panel, 0.52) } } }
        // retrato: el gato de «Luna roja». Para cambiarlo basta con sustituir la imagen
        Item { x: 12; y: 14; width: 56; height: 56
            N.Portadilla { anchors { fill: parent; margins: 1 } radio: 27; source: Qt.resolvedUrl("../../../../../nebula/fondos/gato-perfil.png"); sourceSize: Qt.size(54, 54) }
            Rectangle { anchors.fill: parent; radius: 28; color: "transparent"; antialiasing: true; border.width: 1.5; border.color: Qt.alpha(N.Tema.acento, 0.85) } }
        Column { x: 80; y: 19; spacing: 0
            N.Texto { height: 25; text: q.h < 5 || q.h >= 19 ? "Buenas noches" : q.h < 12 ? "Buenos días" : "Buenas tardes"; font.pixelSize: 17; font.weight: Font.Bold }
            Row { spacing: 6; Rectangle { width: 5; height: 5; radius: 3; color: N.Tema.acento; anchors.verticalCenter: parent.verticalCenter } N.Texto { height: 18; text: { const s = Number(tiempoOn.value ?? 0), a = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60); return s ? "Encendido " + (a ? a + " h " : "") + m + " min" : "" } font.pixelSize: 12 } } }
        N.Texto { x: 12; y: 82; height: 62; text: String((q.h % 12) || 12).padStart(2, "0"); font.pixelSize: 47; font.weight: Font.Bold }
        N.Texto { x: 74; y: 82; height: 62; text: String(q.ya.getMinutes()).padStart(2, "0"); font.pixelSize: 47; font.weight: Font.Bold; color: N.Tema.acento }
        Column { x: 136; y: 83; spacing: 2
            N.Texto { height: 18; text: q.loc.toString(q.ya, "dddd").toUpperCase(); font.pixelSize: 10; font.weight: Font.Bold; font.letterSpacing: 0.6 }
            N.Texto { height: 18; text: q.loc.toString(q.ya, "d MMM yyyy").replace(/\./g, ""); font.pixelSize: 11 }
            N.Texto { height: 18; text: q.h < 12 ? "A.M." : "P.M."; font.pixelSize: 11; font.weight: Font.Bold; color: N.Tema.acento } }
        Naipe {
            id: n1; x: 11; y: 151; width: 212; height: 88; cara: true; titulo: cara ? "Monitor del sistema" : q.loc.toString(q.ya, "MMMM").replace(/^./, x => x.toUpperCase())
            Row { visible: n1.cara; anchors.fill: parent
                Repeater { model: [["CPU", "cpu", "%"], ["RAM", "ram", "%"], ["GPU", "gpu", "%"], ["Apoyo", "", "%"], ["Red", "", "%"], ["Temp", "temp", "°"]]
                    Column { id: an; required property var modelData; required property int index; width: parent.width / 6; spacing: 2; readonly property real v: index === 3 ? Number(apoyo.value ?? 0) || 0 : index === 4 ? Math.min(100, (Number(baja.value ?? 0) || 0) / 104857.6) : q.ult(modelData[1])
                        N.Aro { anchors.horizontalCenter: parent.horizontalCenter; width: 25; height: 25; grosor: 2; valor: an.v / 100; fondo: Qt.alpha(N.Tema.texto, 0.22); N.Texto { anchors.centerIn: parent; text: Math.round(an.v) + an.modelData[2]; font.pixelSize: 7; font.weight: Font.Black; elide: Text.ElideNone } }
                        N.Texto { width: parent.width; height: 14; horizontalAlignment: Text.AlignHCenter; text: an.modelData[0]; font.pixelSize: 9; color: N.Tema.texto; opacity: 0.85 } } } }
            Row { visible: !n1.cara; anchors.fill: parent
                Repeater { model: 7
                    Column { id: di; required property int index; readonly property date d: { const x = new Date(q.ya), l = q.loc.firstDayOfWeek % 7; x.setDate(x.getDate() - ((x.getDay() - l + 7) % 7) + index); return x } readonly property bool hoy: d.toDateString() === q.ya.toDateString()
                        width: parent.width / 7; spacing: 1
                        N.Texto { width: parent.width; height: 14; horizontalAlignment: Text.AlignHCenter; text: q.loc.dayName(di.d.getDay(), Locale.NarrowFormat).toUpperCase(); font.pixelSize: 9; color: N.Tema.tenue }
                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 24; height: 26; radius: 8; color: di.hoy ? N.Tema.acento : "transparent"; N.Texto { anchors.centerIn: parent; text: di.d.getDate(); font.pixelSize: 11; font.weight: Font.Bold; color: di.hoy ? N.Tema.sobreAcento : N.Tema.texto } } } } }
        }
        Naipe {
            id: n2; x: 11; y: 245; width: 212; height: 110; cara: q.suena; titulo: cara ? "Música" : "Frase del día"
            N.Texto { visible: !n2.cara; anchors.fill: parent; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: "«" + Frases.de(q.ya) + "»"; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideNone }
            Item { visible: n2.cara; anchors.fill: parent
                N.Portadilla { id: car; width: 40; height: 40; radio: 7; source: q.rep?.artUrl ?? "" }
                Rectangle { visible: car.status !== Image.Ready; width: 40; height: 40; radius: 7; color: N.Tema.alta; N.Icono { anchors.centerIn: parent; nombre: "music_note"; tam: 20; color: N.Tema.gris } }
                Column { x: 50; width: parent.width - 50; spacing: -2
                    N.Texto { width: parent.width; height: 18; text: q.suena ? q.rep.track : "Nada sonando"; font.weight: Font.Bold }
                    N.Texto { width: parent.width; height: 15; text: q.suena ? (q.rep.artist || q.rep.identity || "") : "Pon algo de música"; font.pixelSize: 10 }
                    N.Texto { width: parent.width; height: 13; text: q.suena ? (q.rep.album ?? "") : ""; font.pixelSize: 9; color: N.Tema.tenue } }
                Row { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -1 } spacing: 12; opacity: q.suena ? 1 : 0.4
                    Repeater { model: ["skip_previous", "", "skip_next"]
                        N.Boton { required property string modelData; required property int index; width: 27; height: 27; radio: 14; base: index === 1 ? N.Tema.acento : "transparent"; ayuda: ["Anterior", "Reproducir o pausar", "Siguiente"][index]; onPulsado: if (q.suena) index === 0 ? q.rep.Previous() : index === 1 ? q.rep.PlayPause() : q.rep.Next()
                            N.Icono { anchors.centerIn: parent; tam: 16; nombre: index === 1 ? (q.suena && q.rep.playbackStatus === Mpris.PlaybackStatus.Playing ? "pause" : "play_arrow") : modelData; color: index === 1 ? N.Tema.sobreAcento : N.Tema.gris } } } } }
        }
        Onda { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 92; radio: 20 }
        // clima y grabar la pantalla
        N.Boton { x: 11; anchors { bottom: parent.bottom; bottomMargin: 11 } width: cli.implicitWidth + 18; height: 27; radio: 14; base: Qt.alpha(N.Tema.panel, 0.80); ayuda: "Ver el clima"; onPulsado: raiz.verClima()
            Row { id: cli; anchors.centerIn: parent; spacing: 5; N.IconoClima { tipo: N.Clima.tipo; tam: 21 } N.Texto { height: 21; text: N.Clima.listo ? N.Clima.temperatura + "°" : "—"; font.weight: Font.Bold } } }
        N.Boton { anchors { right: parent.right; bottom: parent.bottom; margins: 11 } width: 46; height: 27; radio: 14; base: N.Estado.grabando ? "#a01020" : Qt.alpha(N.Tema.panel, 0.80); ayuda: N.Estado.grabando ? "Terminar la grabación" : "Grabar la pantalla"; onPulsado: { raiz.cerrarPanel(); N.Estado.grabar() }
            Row { anchors.centerIn: parent; spacing: 5; Rectangle { width: 8; height: 8; radius: N.Estado.grabando ? 2 : 4; color: N.Estado.grabando ? "#ffffff" : N.Tema.rojo; anchors.verticalCenter: parent.verticalCenter } N.Icono { nombre: "videocam"; tam: 14; color: N.Tema.gris } } }
    }
    // ---------------- controles
    Item {
        x: 245; width: parent.width - 245; height: parent.height
        ColumnLayout {
            anchors.fill: parent; spacing: 8; visible: q.lista === ""
            N.Deslizador { Layout.fillWidth: true; titulo: "Volumen"; valor: Math.min(1, raiz.vol); apagado: raiz.mudo; icono: raiz.iconoVol; flecha: true; onMovido: v => raiz.poner(raiz.sal, v); onIconoPulsado: raiz.callar(raiz.sal); onDesplegar: q.verLista("salidas") }
            N.Deslizador { Layout.fillWidth: true; titulo: "Micrófono"; valor: Math.min(1, raiz.mic); apagado: raiz.micMudo; icono: raiz.micMudo ? "mic_off" : "mic"; flecha: true; onMovido: v => raiz.poner(raiz.ent, v); onIconoPulsado: raiz.callar(raiz.ent); onDesplegar: q.verLista("entradas") }
            N.Deslizador { Layout.fillWidth: true; visible: raiz.hayBrillo; titulo: "Brillo"; valor: raiz.brillo; callable: false; icono: "monitor"; onMovido: v => raiz.ponerBrillo(v) }
            RowLayout { Layout.fillWidth: true; Layout.fillHeight: false; Layout.preferredHeight: 85; Layout.maximumHeight: 85; spacing: 8
                N.Azulejo { Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.fillHeight: true; ancho: true; flecha: true; icono: !raiz.bt ? "bluetooth_disabled" : raiz.btN ? "bluetooth_connected" : "bluetooth"; titulo: "Bluetooth"; encendido: raiz.bt; detalle: !raiz.bt ? "Apagado" : raiz.btN ? BluezQt.Manager.connectedDevices[0].name : "Sin aparatos"; onPulsado: raiz.ponerBt(!raiz.bt); onDesplegar: q.verLista("bluetooth") }
                N.Azulejo { Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.fillHeight: true; ancho: true; flecha: true; icono: raiz.iconoDeRed; titulo: "Red"; encendido: raiz.conRed; aviso: raiz.sinInternet; detalle: raiz.portal ? "Pide iniciar sesión" : raiz.sinInternet ? "Sin internet" : raiz.conRed ? "Conectado" : "Sin conexión"; onPulsado: q.verLista("redes"); onDesplegar: q.verLista("redes") }
            }
            GridLayout { Layout.fillWidth: true; Layout.fillHeight: true; columns: 4; columnSpacing: 8; rowSpacing: 8
                component Az: N.Azulejo { Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.fillHeight: true; Layout.preferredHeight: 10 }
                Az { icono: "style"; titulo: "Estilo"; detalle: (N.Tema.estilos.find(e => e[0] === N.Tema.estilo) ?? ["", ""])[1]; onPulsado: { const l = N.Tema.estilos.map(e => e[0]), a = N.Tema.ajustes; a.autoEstilo = false; a.estilo = l[(l.indexOf(N.Tema.estilo) + 1) % l.length] } }
                Az { icono: raiz.perfiles[raiz.perfil]?.[0] ?? "speed"; titulo: "Energía"; detalle: raiz.perfiles[raiz.perfil]?.[1] ?? ""; encendido: raiz.perfil === "performance"; onPulsado: raiz.ponerPerfil(({ "balanced": "performance", "performance": "power-saver", "power-saver": "balanced" })[raiz.perfil]) }
                Az { icono: "airplanemode_active"; titulo: "Modo avión"; encendido: NM.Configuration.airplaneModeEnabled; onPulsado: gestor.enableAirplaneMode(!encendido) }
                Az { icono: "coffee"; titulo: "Despierto"; encendido: raiz.cafe > 0; onPulsado: raiz.ponerCafe(!encendido) }
                Az { icono: "nightlight"; titulo: "Luz nocturna"; detalle: ["", "Suave", "Media", "Fuerte"][raiz.luz]; encendido: raiz.luz > 0; onPulsado: raiz.ponerLuz((raiz.luz + 1) % 4) }
                Az { icono: encendido ? "notifications_off" : "do_not_disturb_on"; titulo: "No molestar"; encendido: raiz.callado; onPulsado: raiz.ponerCallado(!raiz.callado) }
                Az { icono: "camera"; titulo: "Captura"; onPulsado: raiz.lanzar("sleep 0.5; spectacle -r") }
                Az { icono: "power_settings_new"; titulo: "Sesión"; onPulsado: N.Estado.abrirSesion() }
            }
        }
        NM.Handler { id: gestor }
        Loader { anchors.fill: parent; active: q.lista !== ""; sourceComponent: Listas { cual: q.lista; onVolver: q.volver() } }
    }
}
