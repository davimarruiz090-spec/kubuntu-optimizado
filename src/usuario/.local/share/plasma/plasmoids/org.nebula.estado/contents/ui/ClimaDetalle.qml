import QtQuick
import QtQuick.Layouts
import "../../../../../nebula/piezas" as N
// Clima completo: ahora, próximas horas, siete días y cambio de ciudad
Item {
    id: k
    readonly property var loc: Qt.locale()
    property bool buscando: false
    function corta(d, f) { return loc.toString(d, f).replace(/\s*([ap])\.?\s*m\.?/i, (x, y) => " " + y.toLowerCase() + "m") }
    ColumnLayout {
        anchors.fill: parent; spacing: 8; visible: !k.buscando
        N.Tarjeta { Layout.fillWidth: true; Layout.preferredHeight: 112; radius: 16
            RowLayout { anchors { fill: parent; leftMargin: 10; rightMargin: 10 } spacing: 8
                N.IconoClima { tipo: N.Clima.tipo; tam: 72 }
                N.Texto { text: N.Clima.listo ? N.Clima.temperatura + "°" : "—"; font.pixelSize: 42; font.weight: Font.Bold }
                ColumnLayout { Layout.fillWidth: true; spacing: 2
                    N.Texto { Layout.fillWidth: true; text: N.Clima.estado; font.pixelSize: 15; font.weight: Font.Bold }
                    N.Texto { Layout.fillWidth: true; visible: N.Clima.listo; text: N.Clima.listo ? "Se siente como " + Math.round(N.Clima.ahora.apparent_temperature) + "°" : ""; color: N.Tema.tenue }
                    N.Boton { Layout.topMargin: 3; Layout.preferredWidth: lug.implicitWidth + 22; Layout.preferredHeight: 26; radio: 13; base: N.Tema.alta; ayuda: "Cambiar de ciudad"; onPulsado: { k.buscando = true; ciudad.text = ""; res.model = []; ciudad.forceActiveFocus() }
                        Row { id: lug; anchors.centerIn: parent; spacing: 5; N.Icono { nombre: "place"; tam: 16; color: N.Tema.rojo } N.Texto { height: 16; text: N.Clima.ciudad; font.weight: Font.Bold } N.Icono { nombre: "edit"; tam: 13; color: N.Tema.tenue; anchors.verticalCenter: parent.verticalCenter } } } } } }
        RowLayout { Layout.fillWidth: true; spacing: 8
            Repeater { model: N.Clima.listo ? [["water_drop", "Humedad", Math.round(N.Clima.ahora.relative_humidity_2m) + " %"], ["air", "Viento", Math.round(N.Clima.ahora.wind_speed_10m) + " km/h"], ["umbrella", "Lluvia hoy", N.Clima.datos.daily.precipitation_probability_max[0] + " %"], ["wb_twilight", "Atardece", k.corta(new Date(N.Clima.datos.daily.sunset[0]), k.loc.timeFormat(Locale.ShortFormat))]] : []
                N.Tarjeta { required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.preferredHeight: 46; radius: 13
                    N.Icono { x: 7; anchors.verticalCenter: parent.verticalCenter; nombre: modelData[0]; tam: 15; color: N.Tema.acento }
                    Column { x: 26; anchors.verticalCenter: parent.verticalCenter; spacing: -2; width: parent.width - 28; N.Texto { width: parent.width; text: modelData[2]; font.pixelSize: 11; font.weight: Font.Bold } N.Texto { width: parent.width; text: modelData[1]; font.pixelSize: 9; color: N.Tema.tenue } } } } }
        N.Tarjeta { Layout.fillWidth: true; Layout.preferredHeight: 96; radius: 16
            RowLayout { anchors { fill: parent; margins: 8 } spacing: 0; Repeater { model: N.Clima.horas(7); ColumnLayout { required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 10; spacing: 2
                N.Texto { Layout.alignment: Qt.AlignHCenter; text: k.corta(new Date(modelData.hora), "h ap"); font.pixelSize: 11; color: N.Tema.tenue } N.IconoClima { Layout.alignment: Qt.AlignHCenter; tipo: modelData.tipo; tam: 32 } N.Texto { Layout.alignment: Qt.AlignHCenter; text: modelData.temp + "°"; font.pixelSize: 13; font.weight: Font.Bold } } } } }
        N.Tarjeta { Layout.fillWidth: true; Layout.fillHeight: true; radius: 16
            RowLayout { anchors { fill: parent; margins: 8 } spacing: 0; Repeater { model: N.Clima.dias(); ColumnLayout { required property var modelData; required property int index; Layout.fillWidth: true; Layout.preferredWidth: 10; spacing: 1
                N.Texto { Layout.alignment: Qt.AlignHCenter; text: modelData.dia; font.pixelSize: 12; font.weight: Font.Bold; color: index ? N.Tema.texto : N.Tema.acento } N.IconoClima { Layout.alignment: Qt.AlignHCenter; tipo: modelData.tipo; tam: 32 } N.Texto { Layout.alignment: Qt.AlignHCenter; text: modelData.max + "°"; font.pixelSize: 15; font.weight: Font.Bold } N.Texto { Layout.alignment: Qt.AlignHCenter; text: modelData.min + "°"; font.pixelSize: 12; color: N.Tema.tenue }
                Row { Layout.alignment: Qt.AlignHCenter; spacing: 1; N.Icono { nombre: "water_drop"; tam: 11; color: N.Tema.acento; anchors.verticalCenter: parent.verticalCenter } N.Texto { text: modelData.lluvia + "%"; font.pixelSize: 11; color: N.Tema.tenue } } } } } }
    }
    N.Tarjeta {
        anchors.fill: parent; visible: k.buscando; radius: 16
        ColumnLayout { anchors { fill: parent; margins: 16 } spacing: 10
            RowLayout { N.Texto { Layout.fillWidth: true; text: "¿Dónde estás?"; font.pixelSize: 20; font.weight: Font.Bold } N.Boton { Layout.preferredWidth: 34; Layout.preferredHeight: 34; radio: 17; base: N.Tema.alta; ayuda: "Cerrar"; onPulsado: k.buscando = false; N.Icono { anchors.centerIn: parent; nombre: "close"; tam: 20 } } }
            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 48; radius: 24; color: N.Tema.alta; border.width: 2; border.color: ciudad.activeFocus ? N.Tema.acento : "transparent"
                N.Icono { x: 16; anchors.verticalCenter: parent.verticalCenter; nombre: "search"; tam: 22; color: N.Tema.acento }
                TextInput { id: ciudad; anchors { fill: parent; leftMargin: 48; rightMargin: 16 } verticalAlignment: TextInput.AlignVCenter; color: N.Tema.texto; font.family: N.Tema.letra; font.pixelSize: 16; clip: true; selectByMouse: true; selectionColor: N.Tema.acento; onTextChanged: esperar.restart(); onAccepted: if (res.count) { N.Clima.elegir(res.model[0]); k.buscando = false }
                    N.Texto { anchors.verticalCenter: parent.verticalCenter; visible: !parent.text; text: "Escribe tu ciudad"; color: N.Tema.tenue; font.pixelSize: 16 } }
                Timer { id: esperar; interval: 350; onTriggered: if (ciudad.text.length > 1) N.Clima.buscar(ciudad.text, r => res.model = r); else res.model = [] } }
            ListView { id: res; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 6; model: []
                delegate: N.Boton { required property var modelData; width: ListView.view.width; height: 52; radio: 16; base: N.Tema.alta; ayuda: ""; Accessible.name: "Usar " + modelData.name; onPulsado: { N.Clima.elegir(modelData); k.buscando = false }
                    N.Icono { x: 14; anchors.verticalCenter: parent.verticalCenter; nombre: "place"; tam: 22; color: N.Tema.rojo }
                    Column { x: 48; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter; N.Texto { width: parent.width; text: modelData.name; font.pixelSize: 15; font.weight: Font.Bold } N.Texto { width: parent.width; text: [modelData.admin1, modelData.country].filter(x => x).join(", "); font.pixelSize: 12; color: N.Tema.tenue } } } }
        }
    }
}
