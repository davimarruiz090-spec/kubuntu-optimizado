import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume as Vol
import org.kde.plasma.networkmanagement as NM
import org.kde.bluezqt as BluezQt
import org.kde.notificationmanager as Notis
import org.kde.plasma.private.sessions as Sesiones
import org.kde.plasma.workspace.dbus as DBus
import "../../../../../nebula/piezas" as N

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    Plasmoid.icon: "preferences-system"
    toolTipMainText: ""; toolTipSubText: ""
    N.Orden { id: orden }
    Sesiones.SessionManagement { id: sesion }
    readonly property alias ordenes: orden
    readonly property alias sesiones: sesion
    function lanzar(o) { panel.cerrar(); orden.correr(o) }
    // ---- sonido
    readonly property var sal: Vol.PreferredDevice.sink
    readonly property var ent: Vol.PreferredDevice.source
    Perilla { id: perSal; ap: raiz.sal; tipo: "sink"; orden: raiz.ordenes }
    Perilla { id: perEnt; ap: raiz.ent; tipo: "source"; orden: raiz.ordenes }
    readonly property real vol: perSal.volumen
    readonly property bool mudo: perSal.mudo
    readonly property string iconoVol: mudo ? "volume_off" : vol < 0.34 ? "volume_mute" : vol < 0.67 ? "volume_down" : "volume_up"
    readonly property real mic: perEnt.volumen
    readonly property bool micMudo: perEnt.mudo
    Vol.SourceOutputModel { id: oyentes }
    readonly property bool micUsado: oyentesN > 0
    readonly property int oyentesN: oyentes.count ?? 0
    function poner(ap, v) { (ap === ent ? perEnt : perSal).poner(v) }
    function paso(v, d) { return Math.max(0, Math.min(1, Math.round((v + (d > 0 ? 0.05 : -0.05)) * 20) / 20)) }
    function callar(ap) { (ap === ent ? perEnt : perSal).callar() }
    function leerSonido() { perSal.leer(); perEnt.leer() }
    // ---- red
    NM.ConnectionIcon { id: iconoRed }
    NM.NetworkStatus { id: estadoRed }
    readonly property string claveRed: String(iconoRed.connectionIcon ?? "")
    readonly property bool conRed: claveRed !== "" && !/(unavailable|disconnected|offline|none|not-connected|flightmode)/.test(claveRed)
    readonly property bool porCable: claveRed.indexOf("wired") >= 0
    readonly property string iconoDeRed: !conRed ? "signal_wifi_off" : porCable ? "settings_ethernet" : "wifi"
    // ---- ¿la red tiene salida a internet? Lo comprueba el sistema: 4 sí; 2 la red pide iniciar sesión; 1 y 3 conectado pero sin internet
    DBus.Properties { id: gestorRed; busType: DBus.BusType.System; service: "org.freedesktop.NetworkManager"; path: "/org/freedesktop/NetworkManager"; iface: "org.freedesktop.NetworkManager"; property int leido: 0; onRefreshed: leido++; onPropertiesChanged: if (leido) leido++ }
    readonly property int salidaRed: gestorRed.leido > 0 ? Number(gestorRed.properties.Connectivity ?? 4) : 4
    readonly property bool dudosa: conRed && salidaRed >= 1 && salidaRed <= 3
    property bool sinInternet: false          // solo después de unos segundos: al conectarse siempre pasa un momento sin salida
    readonly property bool portal: sinInternet && salidaRed === 2
    onDudosaChanged: if (dudosa) firme.restart(); else { firme.stop(); sinInternet = false }
    Timer { id: firme; interval: 4000; onTriggered: raiz.sinInternet = raiz.dudosa }
    property bool revisando: false
    Timer { id: finRevision; interval: 2500; onTriggered: raiz.revisando = false }
    function revisarRed() { if (revisando) return; revisando = true; finRevision.restart(); DBus.SystemBus.asyncCall({ service: "org.freedesktop.NetworkManager", path: "/org/freedesktop/NetworkManager", iface: "org.freedesktop.NetworkManager", member: "CheckConnectivity", arguments: [], signature: "" }) }
    // ---- energía
    DBus.Properties { id: ener; busType: DBus.BusType.System; service: "net.hadess.PowerProfiles"; path: "/net/hadess/PowerProfiles"; iface: "net.hadess.PowerProfiles"; property int leido: 0; onRefreshed: leido++; onPropertiesChanged: if (leido) leido++ }
    readonly property string perfil: ener.leido > 0 ? String(ener.properties.ActiveProfile ?? "balanced") : "balanced"
    onPerfilChanged: N.Estado.ahorro = perfil === "power-saver"
    readonly property var perfiles: ({ "power-saver": ["eco", "Ahorro"], "balanced": ["speed", "Equilibrada"], "performance": ["bolt", "Al máximo"] })
    function perfilSig(d) { const l = ["power-saver", "balanced", "performance"], i = l.indexOf(perfil); return l[Math.max(0, Math.min(2, i + d))] }
    function ponerPerfil(x) { if (x !== perfil) orden.correr("powerprofilesctl set " + x) }
    // ---- brillo del monitor (lo aplica KDE; de 5 a 100 %)
    DBus.Properties { id: pant; busType: DBus.BusType.Session; service: "org.kde.ScreenBrightness"; path: "/org/kde/ScreenBrightness/display0"; iface: "org.kde.ScreenBrightness.Display"; property int leido: 0; onRefreshed: leido++; onPropertiesChanged: if (leido) leido++ }
    readonly property real brilloMax: pant.leido > 0 ? Number(pant.properties.MaxBrightness ?? 0) || 0 : 0        // mirar un dato antes de que llegue lo deja vacío para siempre
    readonly property bool hayBrillo: brilloMax > 0
    property real brillo: pant.leido > 0 && brilloMax > 0 ? Number(pant.properties.Brightness ?? 0) / brilloMax : 1
    function ponerBrillo(v) { v = Math.max(0.05, Math.min(1, v)); DBus.SessionBus.asyncCall({ service: "org.kde.ScreenBrightness", path: "/org/kde/ScreenBrightness/display0", iface: "org.kde.ScreenBrightness.Display", member: "SetBrightness", arguments: [new DBus.int32(Math.round(v * brilloMax)), new DBus.uint32(1)], signature: "(iu)" }) }
    // ---- bluetooth
    readonly property bool bt: BluezQt.Manager.bluetoothOperational
    readonly property int btN: BluezQt.Manager.connectedDevices.length
    function ponerBt(on) { BluezQt.Manager.bluetoothBlocked = !on; BluezQt.Manager.adapters.forEach(a => a.powered = on) }
    // ---- no molestar, luz cálida y mantener despierto
    Notis.Settings { id: avisos }
    Notis.Settings { id: avisosVivos; live: true }
    property int latido: 0
    readonly property bool callado: { latido; const d = avisosVivos.notificationsInhibitedUntil; return !isNaN(d.getTime()) && d.getTime() > Date.now() }
    function ponerCallado(on) { if (on) { const d = new Date(); d.setFullYear(d.getFullYear() + 1); avisos.notificationsInhibitedUntil = d } else { avisos.notificationsInhibitedUntil = undefined; avisos.revokeApplicationInhibitions() } avisos.save(); latido++ }
    property int luz: 0                      // 0 apagada, 1 suave, 2 media, 3 fuerte
    function leerLuz() { orden.correr("a=$(kreadconfig6 --file kwinrc --group NightColor --key Active); t=$(kreadconfig6 --file kwinrc --group NightColor --key NightTemperature --default 4300); echo $a $t", s => { const p = s.trim().split(" "); raiz.luz = p[0] !== "true" ? 0 : Number(p[1]) >= 4800 ? 1 : Number(p[1]) >= 3900 ? 2 : 3 }) }
    function ponerLuz(n) { luz = n; orden.correr("$HOME/.local/share/nebula/bin/nebula-luz " + ["no", "5200", "4300", "3400"][n]) }
    property int cafe: 0                     // cuando es mayor que 0, la pantalla no se apaga sola
    function ponerCafe(on) {
        if (on) { const r = DBus.SessionBus.asyncCall({ service: "org.freedesktop.ScreenSaver", path: "/ScreenSaver", iface: "org.freedesktop.ScreenSaver", member: "Inhibit", arguments: ["Nébula", "Mantener la pantalla encendida"], signature: "(ss)" }); r.finished.connect(() => { if (r.isValid) raiz.cafe = Number(r.value) }) }
        else { DBus.SessionBus.asyncCall({ service: "org.freedesktop.ScreenSaver", path: "/ScreenSaver", iface: "org.freedesktop.ScreenSaver", member: "UnInhibit", arguments: [new DBus.uint32(cafe)], signature: "(u)" }); cafe = 0 }
    }
    // ---- el fondo cambia con la hora solo si la persona lo activa
    property bool fondoAuto: false
    Component.onCompleted: orden.correr("grep -c '\"auto\": true' $HOME/.config/nebula-ambiente.json", t => raiz.fondoAuto = t.trim() === "1")
    Timer { interval: 600000; running: raiz.fondoAuto; repeat: true; triggeredOnStart: true; onTriggered: orden.correr("$HOME/.local/share/nebula/bin/nebula-ambiente --tic") }
    // ---- el panel y el menú de sesión
    property bool climaAbierto: false
    function verClima() { climaAbierto = true; pagina = "calendario" }
    property string pagina: "rapidos"
    property double cerradoEn: 0
    property string cerradaPag: ""
    N.Flotante {
        id: panel
        ancho: 720; alto: 496
        contenido: Component { Panel { } }
        onCerrada: { raiz.cerradoEn = Date.now(); raiz.cerradaPag = raiz.pagina; N.Estado.panelAbierto = "" }
        onAbierta: { raiz.leerLuz(); raiz.leerSonido(); raiz.latido++; N.Clima.refrescar() }
    }
    function cerrarPanel() { panel.cerrar() }
    Connections {
        target: N.Estado
        function onAbrirPanel(p) {
            if (panel.abierto && raiz.pagina === p) { panel.cerrar(); return }
            if (!panel.abierto && raiz.cerradaPag === p && Date.now() - raiz.cerradoEn < 260) return      // el mismo clic que lo cerró
            raiz.pagina = p; N.Estado.panelAbierto = p; if (!panel.abierto) panel.abrir()
            if (p === "redes") raiz.revisarRed()
        }
        function onAbrirSesion() { panel.cerrar(); salida.active = true; salida.item.mostrar() }
    }
    Loader { id: salida; active: false; source: "Sesion.qml" }

    fullRepresentation: Item {
        readonly property real largo: fila.implicitWidth + 30
        Layout.minimumWidth: largo; Layout.preferredWidth: largo; Layout.maximumWidth: largo; Layout.fillHeight: true
        Row {
            id: fila; x: 6; anchors.verticalCenter: parent.verticalCenter; spacing: 5
            N.Ficha { icono: raiz.iconoDeRed; lleno: raiz.conRed; aviso: raiz.sinInternet; ayuda: raiz.portal ? "Esta red pide iniciar sesión" : raiz.sinInternet ? "Conectado, pero sin internet" : raiz.conRed ? (raiz.porCable ? "Internet por cable" : "Internet por Wi-Fi") : "Sin conexión"; nota: raiz.sinInternet ? "Toca para ver los detalles" : String(estadoRed.activeConnections || "Toca para ver las redes"); onPulsado: N.Estado.abrirPanel("redes") }
            N.Ficha { icono: raiz.perfiles[raiz.perfil]?.[0] ?? "speed"; lleno: raiz.perfil === "performance"; ayuda: "Potencia: " + (raiz.perfiles[raiz.perfil]?.[1] ?? raiz.perfil); nota: "Gira la rueda para cambiarla"; conRueda: true; onRueda: d => raiz.ponerPerfil(raiz.perfilSig(d > 0 ? 1 : -1)); onPulsado: raiz.ponerPerfil(raiz.perfil === "performance" ? "balanced" : "performance") }
            N.Ficha { icono: !raiz.bt ? "bluetooth_disabled" : raiz.btN ? "bluetooth_connected" : "bluetooth"; lleno: raiz.bt; ayuda: !raiz.bt ? "Bluetooth apagado" : raiz.btN ? BluezQt.Manager.connectedDevices[0].name : "Bluetooth encendido"; nota: "Toca para ver tus aparatos"; onPulsado: N.Estado.abrirPanel("bluetooth") }
            N.Ficha { visible: raiz.micUsado; icono: raiz.micMudo ? "mic_off" : "mic"; valor: raiz.micMudo ? 0 : raiz.mic; ayuda: raiz.micMudo ? "Micrófono silenciado" : "Micrófono en uso: " + Math.round(raiz.mic * 100) + " %"; nota: "Clic para silenciar, rueda para ajustar"; conRueda: true; onSobreChanged: if (sobre) perEnt.leer(); onRueda: d => raiz.poner(raiz.ent, raiz.paso(raiz.mic, d)); onPulsado: raiz.callar(raiz.ent) }
            N.Ficha { icono: raiz.iconoVol; valor: raiz.mudo ? 0 : raiz.vol; ayuda: raiz.mudo ? "Sonido silenciado" : "Volumen: " + Math.round(raiz.vol * 100) + " %"; nota: "Clic para silenciar, rueda para ajustar"; conRueda: true; onSobreChanged: if (sobre) perSal.leer(); onRueda: d => raiz.poner(raiz.sal, raiz.paso(raiz.vol, d)); onPulsado: b => b === Qt.RightButton ? N.Estado.abrirPanel("rapidos") : raiz.callar(raiz.sal) }
            N.Ficha { icono: "tune"; base: N.Tema.alta; ayuda: "Ajustes rápidos"; onPulsado: N.Estado.abrirPanel("rapidos") }
            N.Ficha { icono: "power_settings_new"; base: N.Tema.alta; ayuda: "Apagar, reiniciar o bloquear"; onPulsado: N.Estado.abrirSesion() }
        }
    }
}
