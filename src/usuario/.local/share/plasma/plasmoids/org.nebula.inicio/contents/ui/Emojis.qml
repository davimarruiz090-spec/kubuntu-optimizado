import QtQuick
import QtQuick.Layouts
import org.kde.plasma.emoji as Emoji
import "../../../../../nebula/piezas" as N

FocusScope {
    id: e
    property string filtro: ""
    property string copiado: ""
    property string cat: ""
    readonly property var nombres: ({ "Smileys and Emotion": ["mood", "Caritas"], "People and Body": ["emoji_people", "Personas"], "Animals and Nature": ["pets", "Animales"], "Food and Drink": ["restaurant", "Comida"], "Travel and Places": ["flight", "Viajes"], "Activities": ["sports_soccer", "Actividades"], "Objects": ["lightbulb_outline", "Objetos"], "Symbols": ["favorite", "Símbolos"], "Flags": ["flag", "Banderas"] })
    Emoji.EmojiModel { id: todos }
    Emoji.CategoryModelFilter { id: porCat; sourceModel: todos; category: e.cat }
    Emoji.SearchModelFilter { id: porTexto; sourceModel: porCat; search: e.filtro }
    function copiar(t) { Emoji.CopyHelper.copyTextToClipboard(t); copiado = t; adios.restart() }
    function elegir() { if (r.count) { const i = porTexto.index(Math.max(0, r.currentIndex), 0); copiar(String(porTexto.data(i, Qt.DisplayRole))) } }
    Timer { id: adios; interval: 650; onTriggered: { e.copiado = ""; raiz.cerrar() } }
    ColumnLayout {
        anchors.fill: parent; spacing: 8
        Flow { Layout.fillWidth: true; spacing: 5; visible: e.filtro === ""
            Repeater { model: [""].concat(todos.categories.filter(c => e.nombres[c]))
                N.Boton { id: cb; required property string modelData; readonly property bool esta: e.cat === modelData; readonly property var n: e.nombres[modelData] ?? ["grid_view", "Todos"]; width: 32; height: 28; radio: 9; base: esta ? N.Tema.acento : N.Tema.tarjeta; ayuda: n[1]; onPulsado: e.cat = modelData; N.Icono { anchors.centerIn: parent; nombre: cb.n[0]; tam: 15; color: cb.esta ? N.Tema.sobreAcento : N.Tema.tenue } } } }
        GridView {
            id: r; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; focus: true; model: porTexto; cellWidth: Math.floor(width / 13); cellHeight: 48; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 0; reuseItems: true
            Keys.onReturnPressed: e.elegir()
            delegate: N.Boton { required property string display; required property string toolTip; required property int index; width: GridView.view.cellWidth; height: GridView.view.cellHeight; radio: 14; ayuda: toolTip; activeFocusOnTab: false; base: GridView.isCurrentItem && r.activeFocus ? N.Tema.tarjeta : "transparent"; onPulsado: e.copiar(display)
                Text { anchors.centerIn: parent; text: display; font.pixelSize: 25; font.family: "Noto Color Emoji" } }
            N.Texto { parent: r; anchors.centerIn: parent; visible: r.count === 0; text: "Ninguno con ese nombre"; color: N.Tema.tenue }
        }
    }
    Rectangle { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 } width: av.implicitWidth + 40; height: 40; radius: 14; color: N.Tema.acento; opacity: e.copiado ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: 130 } }
        N.Texto { id: av; anchors.centerIn: parent; text: e.copiado + "  Copiado: pégalo con Ctrl + V"; font.pixelSize: 13; font.weight: Font.Bold; color: N.Tema.sobreAcento } }
}
