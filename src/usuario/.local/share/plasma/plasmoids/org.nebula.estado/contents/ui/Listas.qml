import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.volume as Vol
import org.kde.plasma.networkmanagement as NM
import org.kde.bluezqt as BluezQt
import "../../../../../nebula/piezas" as N
// Listas que se despliegan sobre los ajustes rápidos: redes, Bluetooth y aparatos de sonido
Item {
    id: l
    property string cual: ""
    signal volver()
    readonly property var cab: ({ redes: ["wifi", "Redes de Internet"], bluetooth: ["bluetooth", "Aparatos Bluetooth"], salidas: ["speaker", "¿Por dónde suena?"], entradas: ["mic", "¿Qué micrófono uso?"] })[cual] ?? ["", ""]
    NM.Handler { id: gestor }
    NM.EnabledConnections { id: hab }
    ColumnLayout {
        anchors.fill: parent; spacing: 9
        RowLayout { Layout.fillWidth: true; spacing: 10
            N.Boton { Layout.preferredWidth: 32; Layout.preferredHeight: 32; radio: 11; base: N.Tema.tarjeta; ayuda: "Volver"; onPulsado: l.volver(); N.Icono { anchors.centerIn: parent; nombre: "arrow_back"; tam: 17 } }
            N.Texto { Layout.fillWidth: true; text: l.cab[1]; font.pixelSize: 15; font.weight: Font.Bold }
            N.Texto { visible: l.cual === "redes" || l.cual === "bluetooth"; text: l.cual === "redes" ? "Wi-Fi" : "Encendido"; color: N.Tema.tenue }
            N.Interruptor { visible: l.cual === "redes"; puesto: hab.wirelessEnabled; ayuda: puesto ? "Apagar el Wi-Fi" : "Encender el Wi-Fi"; onPulsado: gestor.enableWireless(!puesto) }
            N.Interruptor { visible: l.cual === "bluetooth"; puesto: raiz.bt; ayuda: puesto ? "Apagar el Bluetooth" : "Encender el Bluetooth"; onPulsado: raiz.ponerBt(!raiz.bt) }
        }
        // conectado pero sin internet: qué pasa y qué se puede hacer
        Rectangle { visible: l.cual === "redes" && raiz.sinInternet; Layout.fillWidth: true; Layout.preferredHeight: 62; radius: 14; color: Qt.alpha(N.Tema.ambar, 0.16); border.width: 1; border.color: Qt.alpha(N.Tema.ambar, 0.45)
            Rectangle { x: 13; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; radius: 13; color: N.Tema.ambar; N.Texto { anchors.centerIn: parent; text: "!"; font.pixelSize: 16; font.weight: Font.Black; color: "#241300" } }
            Column { x: 50; width: parent.width - 50 - 116; anchors.verticalCenter: parent.verticalCenter; spacing: 0
                N.Texto { width: parent.width; text: raiz.portal ? "Esta red pide iniciar sesión" : "Conectado, pero sin internet"; font.pixelSize: 13; font.weight: Font.Bold }
                N.Texto { width: parent.width; text: raiz.portal ? "Abre su página para poder navegar" : "La red responde, pero no da internet. Suele arreglarse apagando y encendiendo el router."; font.pixelSize: 10; color: N.Tema.tenue; wrapMode: Text.WordWrap; maximumLineCount: 2 } }
            N.Boton { anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } width: 98; height: 32; radio: 11; base: N.Tema.ambar; ayuda: ""; Accessible.name: tr.text; onPulsado: raiz.portal ? raiz.lanzar("xdg-open http://connectivity-check.ubuntu.com") : raiz.revisarRed()
                N.Texto { id: tr; anchors.centerIn: parent; text: raiz.portal ? "Abrir página" : raiz.revisando ? "Revisando…" : "Revisar"; font.pixelSize: 11; font.weight: Font.Bold; color: "#241300" } } }
        Loader { Layout.fillWidth: true; Layout.fillHeight: true; sourceComponent: l.cual === "redes" ? redes : l.cual === "bluetooth" ? blue : sonido }
        N.Boton { visible: l.cual === "bluetooth" || l.cual === "redes"; Layout.fillWidth: true; Layout.preferredHeight: 38; radio: 13; base: N.Tema.acento; ayuda: ""; Accessible.name: tx.text; onPulsado: raiz.lanzar(l.cual === "redes" ? "systemsettings kcm_networkmanagement" : "bluedevil-wizard")
            Row { anchors.centerIn: parent; spacing: 8; N.Icono { nombre: l.cual === "redes" ? "settings" : "add"; tam: 20; color: N.Tema.sobreAcento } N.Texto { id: tx; height: 20; text: l.cual === "redes" ? "Más opciones de red" : "Agregar un aparato nuevo"; font.weight: Font.Bold; color: N.Tema.sobreAcento } } }
    }
    component Renglon: N.Boton {
        id: r
        property string icono: ""
        property string titulo: ""
        property string detalle: ""
        property bool activo: false
        property bool aviso: false
        property string accion: ""
        signal accionar()
        width: ListView.view ? ListView.view.width : 100; height: 48; radio: 14; base: aviso ? Qt.alpha(N.Tema.ambar, 0.14) : activo ? Qt.alpha(N.Tema.acento, 0.20) : N.Tema.tarjeta; ayuda: ""; Accessible.name: titulo
        N.Icono { x: 14; anchors.verticalCenter: parent.verticalCenter; nombre: r.icono; tam: 18; color: r.aviso ? N.Tema.ambar : r.activo ? N.Tema.acento : N.Tema.tenue }
        Column { anchors { left: parent.left; leftMargin: 44; right: parent.right; rightMargin: r.accion ? 106 : 12; verticalCenter: parent.verticalCenter } spacing: 0
            N.Texto { width: parent.width; text: r.titulo; font.pixelSize: 13; font.weight: Font.Bold }
            N.Texto { width: parent.width; visible: text !== ""; text: r.detalle; font.pixelSize: 11; color: N.Tema.tenue } }
        N.Boton { visible: r.accion !== ""; anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } width: 94; height: 30; radio: 11; base: N.Tema.alta; ayuda: ""; Accessible.name: r.accion; onPulsado: r.accionar(); N.Texto { anchors.centerIn: parent; text: r.accion; font.pixelSize: 11; font.weight: Font.Bold } }
    }
    Component { id: redes
        ListView {
            id: vr; clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            property string pide: ""
            model: NM.AppletProxyModel { sourceModel: NM.NetworkModel { } }
            Component.onCompleted: gestor.requestScan()
            delegate: Item {
                id: red
                required property var model
                readonly property bool on: model.ConnectionState === NM.Enums.Activated
                readonly property bool en: model.ConnectionState === NM.Enums.Activating
                readonly property bool cable: model.Type !== NM.Enums.Wireless
                readonly property bool nueva: !model.Uuid && !cable && [NM.Enums.StaticWep, NM.Enums.WpaPsk, NM.Enums.Wpa2Psk, NM.Enums.SAE].indexOf(model.SecurityType) >= 0
                readonly property bool abierta: vr.pide !== "" && vr.pide === String(model.ItemUniqueName)
                width: ListView.view.width; height: abierta ? 98 : 48
                function conectar() { if (on || en) return; if (nueva) { vr.pide = abierta ? "" : String(model.ItemUniqueName); if (abierta) clave.forceActiveFocus(); return } if (!model.Uuid) gestor.addAndActivateConnection(model.DevicePath, model.SpecificPath); else gestor.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath) }
                Renglon { width: parent.width; icono: red.cable ? "settings_ethernet" : "wifi"; titulo: String(red.model.Ssid || red.model.Name || red.model.ItemUniqueName || ""); activo: red.on; aviso: red.on && raiz.sinInternet
                    detalle: (red.on ? (raiz.portal ? "Pide iniciar sesión" : raiz.sinInternet ? "Conectado, sin internet" : "Conectado") : red.en ? "Conectando…" : red.cable ? "Por cable" : (red.model.Uuid ? "Guardada · " : red.nueva ? "Con contraseña · " : "") + "señal " + Math.round(red.model.Signal ?? 0) + " %") + (red.cable || !red.model.DeviceName ? "" : /^wlx/.test(red.model.DeviceName) ? " · antena USB" : " · antena interna")
                    accion: red.on ? "Desconectar" : ""; onAccionar: gestor.deactivateConnection(red.model.ConnectionPath, red.model.DevicePath); onPulsado: red.conectar() }
                Rectangle { visible: red.abierta; y: 54; width: parent.width; height: 40; radius: 13; color: N.Tema.alta
                    TextInput { id: clave; anchors { fill: parent; leftMargin: 18; rightMargin: 118 } verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; color: N.Tema.texto; font.family: N.Tema.letra; font.pixelSize: 14; clip: true; onAccepted: red.entrar()
                        N.Texto { anchors.verticalCenter: parent.verticalCenter; visible: !parent.text; text: "Contraseña de la red"; color: N.Tema.tenue } }
                    N.Boton { anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter } width: 104; height: 34; radio: 17; base: N.Tema.acento; ayuda: ""; Accessible.name: "Conectar"; onPulsado: red.entrar(); N.Texto { anchors.centerIn: parent; text: "Conectar"; font.weight: Font.Bold; color: N.Tema.sobreAcento } } }
                function entrar() { if (clave.text.length < 5) return; gestor.addAndActivateConnection(model.DevicePath, model.SpecificPath, clave.text); clave.text = ""; vr.pide = "" }
            }
            N.Texto { parent: vr; anchors.centerIn: parent; visible: vr.count === 0; text: "Buscando redes…"; color: N.Tema.tenue }
        }
    }
    Component { id: blue
        ListView {
            id: vb; clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            model: BluezQt.Manager.devices.filter(d => d.paired)
            delegate: Renglon { required property var modelData; property bool ocupado: false; icono: /head|audio/.test(modelData.icon) ? "headphones" : /phone/.test(modelData.icon) ? "smartphone" : /gam/.test(modelData.icon) ? "videogame_asset" : "bluetooth"; titulo: modelData.name; activo: modelData.connected
                detalle: ocupado ? "Un momento…" : modelData.connected ? "Conectado" + (modelData.battery ? " · batería " + modelData.battery.percentage + " %" : "") : "Guardado"; accion: modelData.connected ? "Desconectar" : "Conectar"
                function cambiar() { if (ocupado) return; ocupado = true; const c = modelData.connected ? modelData.disconnectFromDevice() : modelData.connectToDevice(); c.finished.connect(() => ocupado = false) }
                onAccionar: cambiar(); onPulsado: if (!modelData.connected) cambiar() }
            N.Texto { parent: vb; anchors.centerIn: parent; visible: vb.count === 0; text: raiz.bt ? "Todavía no hay aparatos guardados" : "El Bluetooth está apagado"; color: N.Tema.tenue }
        }
    }
    Component { id: sonido
        ListView {
            id: vs; clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            readonly property bool sale: l.cual === "salidas"
            model: sale ? sinks : sources
            Vol.SinkModel { id: sinks }
            Vol.SourceModel { id: sources }
            delegate: Renglon { required property var model; readonly property var ap: model.PulseObject; readonly property bool es: ap === (vs.sale ? raiz.sal : raiz.ent)
                visible: !!ap && !/monitor$/i.test(ap.name ?? ""); height: visible ? 48 : 0; icono: vs.sale ? (/bluez|head/i.test(ap?.name ?? "") ? "headphones" : /hdmi/i.test(ap?.name ?? "") ? "tv" : "speaker") : "mic"; titulo: ap?.description ?? ""; detalle: es ? "En uso" : "Toca para usarlo"; activo: es; onPulsado: ap.default = true }
        }
    }
}
