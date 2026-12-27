import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.clock as Relojes
import org.kde.ksysguard.sensors as Sensores
import org.kde.notificationmanager as Notis
import "../../../../../nebula/piezas" as N

FocusScope {
    id: c
    readonly property var loc: Qt.locale()
    readonly property date ya: reloj.dateTime
    property int mes: ya.getMonth()
    property int anio: ya.getFullYear()
    property bool clima: raiz.climaAbierto
    readonly property int lunes: loc.firstDayOfWeek % 7
    Relojes.Clock { id: reloj; trackSeconds: false }
    Sensores.Sensor { id: tiempoOn; sensorId: "os/system/uptime"; updateRateLimit: 30000 }
    function mover(n) { const d = new Date(anio, mes + n, 1); mes = d.getMonth(); anio = d.getFullYear() }
    function hoy() { mes = ya.getMonth(); anio = ya.getFullYear() }
    readonly property var porDia: { const r = {}; if (N.Clima.listo) { const t = N.Clima.datos.daily.time, d = N.Clima.dias(); for (let i = 0; i < t.length; ++i) r[t[i]] = d[i] } return r }
    function celdas() { const p = new Date(anio, mes, 1), ini = (p.getDay() - lunes + 7) % 7, r = []; for (let i = 0; i < 42; ++i) { const d = new Date(anio, mes, 1 - ini + i); r.push({ n: d.getDate(), k: loc.toString(d, "yyyy-MM-dd"), dentro: d.getMonth() === mes, hoy: d.toDateString() === ya.toDateString() }) } return r }
    function hace(d) { if (!d) return ""; const s = Math.max(0, (ya - d) / 60000); return s < 1.5 ? "ahora" : s < 60 ? Math.round(s) + " min" : s < 1440 ? Math.round(s / 60) + " h" : c.loc.toString(d, "d MMM") }
    readonly property var historial: N.Estado.avisos          // la misma lista que enciende el punto rojo: una creada aquí nacía vacía
    Component.onDestruction: raiz.climaAbierto = false
    Timer { interval: 1500; running: true; onTriggered: if (c.historial) c.historial.lastRead = undefined }
    // ---------------- mes
    N.Tarjeta {
        width: 392; height: parent.height; radius: 16; visible: !c.clima
        N.Texto { id: nm; x: 16; y: 11; height: 30; text: c.loc.toString(new Date(c.anio, c.mes, 1), "MMMM"); font.pixelSize: 16; font.weight: Font.Bold }
        N.Texto { anchors { left: nm.right; leftMargin: 7 } y: 11; height: 30; text: c.anio; font.pixelSize: 16; font.weight: Font.Bold; color: N.Tema.acento }
        Row { anchors { right: parent.right; rightMargin: 12 } y: 13; spacing: 4
            N.Boton { width: 44; height: 26; radio: 13; base: N.Tema.alta; ayuda: "Volver a hoy"; onPulsado: c.hoy(); N.Texto { anchors.centerIn: parent; text: "Hoy"; font.pixelSize: 11; font.weight: Font.Bold } }
            N.Boton { width: 26; height: 26; radio: 13; ayuda: "Mes anterior"; onPulsado: c.mover(-1); N.Icono { anchors.centerIn: parent; nombre: "chevron_left"; tam: 18; color: N.Tema.tenue } }
            N.Boton { width: 26; height: 26; radio: 13; ayuda: "Mes siguiente"; onPulsado: c.mover(1); N.Icono { anchors.centerIn: parent; nombre: "chevron_right"; tam: 18; color: N.Tema.tenue } } }
        Row { x: 15; y: 46; width: parent.width - 30; Repeater { model: 7; N.Texto { required property int index; width: parent.width / 7; height: 18; horizontalAlignment: Text.AlignHCenter; text: c.loc.dayName((c.lunes + index) % 7, Locale.NarrowFormat).toUpperCase(); font.pixelSize: 10; font.weight: Font.Bold; color: N.Tema.tenue } } }
        GridLayout { anchors { fill: parent; topMargin: 68; leftMargin: 13; rightMargin: 13; bottomMargin: 13 } columns: 7; columnSpacing: 4; rowSpacing: 4
            Repeater { model: c.celdas()
                Rectangle { id: ce; required property var modelData; readonly property var t: c.porDia[modelData.k]; readonly property color tinta: modelData.hoy ? N.Tema.sobreAcento : N.Tema.texto
                    Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 10; Layout.preferredHeight: 10; radius: 9; color: modelData.hoy ? N.Tema.acento : Qt.alpha(N.Tema.texto, 0.028)
                    N.Texto { x: 7; y: 3; text: ce.modelData.n; font.pixelSize: 11; font.weight: ce.modelData.hoy ? Font.Bold : Font.Medium; color: ce.tinta; opacity: ce.modelData.dentro ? 1 : 0.55 }
                    Row { visible: !!ce.t; anchors { right: parent.right; bottom: parent.bottom; rightMargin: 5; bottomMargin: 3 } spacing: 2
                        N.IconoClima { tipo: ce.t?.tipo ?? "nublado"; tam: 17 }
                        N.Texto { height: 17; text: (ce.t?.max ?? "") + "°"; font.pixelSize: 9; font.weight: Font.Bold; color: ce.tinta } } } }
        }
    }
    ClimaDetalle { width: 392; height: parent.height; visible: c.clima }
    // ---------------- hora, clima y avisos
    Item {
        x: 403; width: parent.width - 403; height: parent.height
        N.Texto { y: -6; height: 54; text: String((c.ya.getHours() % 12) || 12).padStart(2, "0") + ":" + String(c.ya.getMinutes()).padStart(2, "0"); font.pixelSize: 40; font.weight: Font.Bold }
        N.Boton { anchors.right: parent.right; y: 4; width: cl.implicitWidth + 18; height: 27; radio: 14; base: N.Tema.acento; ayuda: "Ver el clima completo"; onPulsado: raiz.climaAbierto = !raiz.climaAbierto
            Row { id: cl; anchors.centerIn: parent; spacing: 4; N.IconoClima { tipo: N.Clima.tipo; tam: 20 } N.Texto { height: 20; text: N.Clima.listo ? N.Clima.temperatura + "°C" : "—"; font.pixelSize: 12; font.weight: Font.Bold; color: N.Tema.sobreAcento } } }
        N.Texto { y: 46; height: 20; text: { const s = Number(tiempoOn.value ?? 0), a = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60); return (c.ya.getHours() < 12 ? "A.M." : "P.M.") + (s ? " · Activo " + (a ? a + " h " : "") + m + " min" : "") } font.pixelSize: 11; color: N.Tema.tenue }
        N.Segmentos { y: 72; width: parent.width; parejo: true; alto: 26; valor: c.clima ? "clima" : "avisos"; opciones: [["avisos", "Notificaciones"], ["clima", "Clima"]]; onElegido: k => raiz.climaAbierto = k === "clima" }
        N.Tarjeta {
            anchors { fill: parent; topMargin: 106 } radius: 16
            N.Texto { x: 13; y: 8; height: 24; text: "Notificaciones"; font.pixelSize: 13; font.weight: Font.Bold }
            Rectangle { visible: lv.count > 0; anchors { right: parent.right; rightMargin: 11 } y: 10; width: Math.max(20, nu.implicitWidth + 11); height: 20; radius: 10; color: N.Tema.alta; N.Texto { id: nu; anchors.centerIn: parent; text: lv.count; font.pixelSize: 11; font.weight: Font.Bold } }
            ListView {
                id: lv; anchors { fill: parent; topMargin: 38; leftMargin: 8; rightMargin: 8; bottomMargin: 50 } clip: true; spacing: 5; model: c.historial; boundsBehavior: Flickable.StopAtBounds
                delegate: N.Boton {
                    id: a; required property int index; required property var model
                    readonly property var i: c.historial.index(index, 0)
                    width: ListView.view.width; height: Math.max(46, col.implicitHeight + 13); radio: 12; base: N.Tema.alta; ayuda: ""; Accessible.name: model.summary ?? ""
                    onPulsado: if (model.hasDefaultAction) { c.historial.invokeDefaultAction(i); raiz.cerrarPanel() }
                    Kirigami.Icon { x: 8; y: 9; width: 26; height: 26; source: a.model.applicationIconName || a.model.iconName || "notifications" }
                    Column { id: col; x: 42; y: 5; width: parent.width - 62; spacing: -1
                        N.Texto { width: parent.width; text: (a.model.applicationName ?? "") + " · " + c.hace(a.model.updated || a.model.created); font.pixelSize: 9; color: N.Tema.tenue }
                        N.Texto { width: parent.width; text: a.model.summary ?? ""; font.pixelSize: 11; font.weight: Font.Bold }
                        N.Texto { width: parent.width; visible: text !== ""; text: String(a.model.body ?? "").replace(/<br\s*\/?>/gi, " ").replace(/<[^>]*>/g, "").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").trim(); font.pixelSize: 10; color: N.Tema.tenue; wrapMode: Text.WordWrap; maximumLineCount: 3 } }
                    N.Boton { anchors { right: parent.right; rightMargin: 3; top: parent.top; topMargin: 3 } width: 20; height: 20; radio: 10; ayuda: "Quitar"; onPulsado: c.historial.close(a.i); N.Icono { anchors.centerIn: parent; nombre: "close"; tam: 12; color: N.Tema.gris } }
                }
                Column { anchors.centerIn: parent; visible: lv.count === 0; spacing: 4; N.Icono { anchors.horizontalCenter: parent.horizontalCenter; nombre: "notifications_none"; tam: 26; color: Qt.alpha(N.Tema.gris, 0.6) } N.Texto { text: "Sin notificaciones"; color: N.Tema.tenue; anchors.horizontalCenter: parent.horizontalCenter } N.Texto { text: "Todo al día"; font.pixelSize: 9; color: Qt.alpha(N.Tema.tenue, 0.5); anchors.horizontalCenter: parent.horizontalCenter } }
            }
            RowLayout { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 9 } spacing: 7
                N.Boton { Layout.fillWidth: true; Layout.preferredHeight: 31; Layout.preferredWidth: 10; radio: 12; base: raiz.callado ? N.Tema.acento : N.Tema.alta; ayuda: raiz.callado ? "Volver a recibir avisos" : "Que no salten avisos"; onPulsado: raiz.ponerCallado(!raiz.callado)
                    Row { anchors.centerIn: parent; spacing: 6; N.Icono { nombre: "do_not_disturb_on"; tam: 13; color: raiz.callado ? N.Tema.sobreAcento : N.Tema.gris } N.Texto { height: 13; text: "No molestar"; font.pixelSize: 11; font.weight: Font.Bold; color: raiz.callado ? N.Tema.sobreAcento : N.Tema.texto } } }
                N.Boton { Layout.fillWidth: true; Layout.preferredHeight: 31; Layout.preferredWidth: 10; radio: 12; base: N.Tema.alta; ayuda: "Quitar todos los avisos"; onPulsado: c.historial?.clear(Notis.Notifications.ClearExpired)
                    Row { anchors.centerIn: parent; spacing: 6; N.Icono { nombre: "backspace"; tam: 13; color: N.Tema.gris } N.Texto { height: 13; text: "Limpiar"; font.pixelSize: 11; font.weight: Font.Bold } } } }
        }
    }
}
