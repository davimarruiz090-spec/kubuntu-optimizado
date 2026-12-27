import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "../../../../../nebula/piezas" as N

FocusScope {
    id: p
    focus: true
    readonly property string pag: raiz.pagina
    readonly property var paginas: [["rapidos", "toggle_on", "Ajustes rápidos"], ["calendario", "notifications", "Calendario y avisos"], ["musica", "library_music", "Música"], ["monitor", "insights", "Rendimiento"], ["fondos", "palette", "Fondos y colores"], ["ajustes", "猫", "Personalizar"]]
    readonly property string base: pag === "redes" || pag === "bluetooth" ? "rapidos" : pag
    // en la página de música, todo el panel toma los colores de la carátula
    Mpris.Mpris2Model { id: mpris }
    Item {
        anchors.fill: parent; opacity: p.base === "musica" && tono.status === Image.Ready ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: 260 } }
        Image { id: tono; visible: false; source: p.base === "musica" ? (mpris.currentPlayer?.artUrl ?? "") : ""; sourceSize: Qt.size(12, 9); asynchronous: true }
        N.Portadilla { anchors.fill: parent; radio: 20; source: tono.source; sourceSize: Qt.size(12, 9); opacity: 0.62 }
        Rectangle { anchors.fill: parent; radius: 20; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(N.Tema.panel, 0.62) } GradientStop { position: 1; color: Qt.alpha(N.Tema.panel, 0.90) } } }
    }
    Rectangle {
        x: 6; y: 6; width: 40; height: parent.height - 12; radius: 15; color: N.Tema.mez(N.Tema.panel, N.Tema.tarjeta, 0.85)
        Column { x: 4; y: 9; spacing: 4
            Repeater { model: p.paginas
                N.Boton { required property var modelData; readonly property bool esta: p.base === modelData[0]; width: 32; height: 28; radio: 9; base: esta ? N.Tema.acento : "transparent"; ayuda: modelData[2]; onPulsado: raiz.pagina = modelData[0]
                    N.Icono { visible: modelData[1].length > 1; anchors.centerIn: parent; nombre: modelData[1]; tam: 16; color: esta ? N.Tema.sobreAcento : N.Tema.gris }
                    N.Kanji { visible: modelData[1].length === 1; anchors.centerIn: parent; text: modelData[1]; font.pixelSize: 15; color: esta ? N.Tema.sobreAcento : N.Tema.tenue } } } }
        N.Boton { x: 4; anchors { bottom: parent.bottom; bottomMargin: 7 } width: 32; height: 28; radio: 9; ayuda: "Todos los ajustes del sistema"; onPulsado: raiz.lanzar("systemsettings"); N.Icono { anchors.centerIn: parent; nombre: "settings"; tam: 16; color: N.Tema.gris } }
    }
    Loader {
        focus: true
        anchors { fill: parent; leftMargin: 70; rightMargin: 18; topMargin: 16; bottomMargin: 16 }
        source: ({ rapidos: "Rapidos.qml", calendario: "Calendario.qml", musica: "Musica.qml", monitor: "Monitor.qml", fondos: "Fondos.qml", ajustes: "Ajustes.qml" })[p.base] ?? "Rapidos.qml"
        onLoaded: { item.opacity = 0; aparece.target = item; aparece.restart() }
        NumberAnimation { id: aparece; property: "opacity"; to: 1; duration: 170 }
    }
}
