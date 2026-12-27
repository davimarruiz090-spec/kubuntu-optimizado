import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import "../../../../../nebula/piezas" as N
import "../../../../../nebula/piezas/Oficios.js" as Oficios

FocusScope {
    id: p
    readonly property bool enLista: menu.cfg.listaApps
    readonly property var lista: { raiz.vuelta; return menu.cat === 0 ? raiz.programas.favoritesModel : raiz.programas.modelForRow(menu.cat) }
    readonly property var ocultas: Plasmoid.configuration.hiddenApplications ?? []
    property var letras: ({})
    function limpia(id) { return String(id ?? "").replace(/^applications:/, "") }
    function origen(i) { return visibles.mapToSource(visibles.index(i, 0)).row }
    // la misma lista, sin las aplicaciones que la persona ocultó
    KItemModels.KSortFilterProxyModel { id: visibles; sourceModel: p.lista
        filterRowCallback: { const o = p.ocultas; return (fila, padre) => !o.length || o.indexOf(p.limpia(sourceModel.data(sourceModel.index(fila, 0, padre), Qt.UserRole + 3))) < 0 } }
    Connections { target: visibles; function onCountChanged() { Qt.callLater(p.indice) } }
    function inicio() { rejilla.positionViewAtBeginning() }
    function elegir() { if (rejilla.currentIndex >= 0) rejilla.abrir(rejilla.currentIndex) }
    function sin(s) { return s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toUpperCase() }
    function indice() { const r = {}; const m = visibles; if (menu.cat === 1) for (let i = 0; i < m.count; ++i) { const t = sin(String(m.data(m.index(i, 0), Qt.DisplayRole) ?? "")).charAt(0), k = /[A-Z]/.test(t) ? t : "#"; if (r[k] === undefined) r[k] = i } letras = r }
    onListaChanged: Qt.callLater(indice)
    Component.onCompleted: indice()
    ColumnLayout {
        anchors.fill: parent; spacing: 6; visible: !menu.verOcultas
        // ---- recientes
        Row { visible: rec.visible; Layout.leftMargin: 2; Layout.topMargin: 3; spacing: 6; N.Icono { nombre: "history"; tam: 13; color: N.Tema.gris } N.Texto { height: 13; text: "Recientes"; font.weight: Font.Bold } }
        Row { id: rec; visible: menu.cat === 1 && raiz.recientes.count > 0; Layout.fillWidth: true; Layout.preferredHeight: 86
            Repeater { model: raiz.recientes
                N.Boton { required property int index; required property var model; visible: index < 7; width: visible ? 88 : 0; height: 84; radio: 13; ayuda: ""; Accessible.name: model.display ?? ""; onPulsado: if (raiz.recientes.trigger(index, "", null)) raiz.cerrar()
                    Kirigami.Icon { id: ri; anchors { top: parent.top; topMargin: 13; horizontalCenter: parent.horizontalCenter } width: 36; height: 36; source: model.decoration }
                    N.Texto { anchors { top: ri.bottom; topMargin: 6; left: parent.left; right: parent.right; margins: 5 } horizontalAlignment: Text.AlignHCenter; text: Oficios.de(model.favoriteId, model.display)[0]; font.pixelSize: 11 } } } }
        RowLayout { Layout.fillWidth: true
            N.Icono { Layout.leftMargin: 2; nombre: "apps"; tam: 13; color: N.Tema.gris }
            N.Texto { Layout.fillWidth: true; text: menu.cat === 0 ? "Favoritas" : menu.cat === 1 ? "Todas las aplicaciones" : String(raiz.programas.data(raiz.programas.index(menu.cat, 0), Qt.DisplayRole) ?? ""); font.weight: Font.Bold }
            N.Boton { visible: p.ocultas.length > 0; Layout.preferredWidth: oc.implicitWidth + 20; Layout.preferredHeight: 20; radio: 10; base: N.Tema.tarjeta; ayuda: "También con Ctrl + H"; onPulsado: menu.verOcultas = true; N.Texto { id: oc; anchors.centerIn: parent; text: p.ocultas.length + (p.ocultas.length === 1 ? " oculta" : " ocultas"); font.pixelSize: 11; font.weight: Font.Bold; color: N.Tema.tenue } } }
        Item {
            Layout.fillWidth: true; Layout.fillHeight: true
            GridView {
                id: rejilla
                anchors { fill: parent; rightMargin: abc.visible ? 24 : 0 } clip: true; focus: true; model: visibles; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 300
                cellWidth: p.enLista ? Math.floor(width / 2) : Math.floor(width / 5); cellHeight: p.enLista ? 50 : 97; currentIndex: -1
                onActiveFocusChanged: if (activeFocus && currentIndex < 0) currentIndex = 0
                function abrir(i) { if (i >= 0 && p.lista.trigger(p.origen(i), "", null)) raiz.cerrar() }
                Keys.onReturnPressed: abrir(currentIndex)
                Keys.onEnterPressed: abrir(currentIndex)
                delegate: Item {
                    id: d
                    required property int index; required property var model
                    readonly property var nom: Oficios.de(model.favoriteId, model.display)
                    readonly property bool marcado: GridView.isCurrentItem && rejilla.activeFocus
                    width: GridView.view.cellWidth; height: GridView.view.cellHeight
                    N.Boton {
                        id: app
                        anchors { fill: parent; margins: 3 } radio: 13; activeFocusOnTab: false; base: d.marcado ? N.Tema.tarjeta : "transparent"; ayuda: ""; Accessible.name: d.nom[0] + ". " + d.nom[1]
                        onPulsado: b => b === Qt.RightButton ? opciones.abrir(app, d.index, d.model) : rejilla.abrir(d.index)
                        Kirigami.Icon { x: p.enLista ? 10 : (parent.width - width) / 2; y: p.enLista ? (parent.height - height) / 2 : 9; width: p.enLista ? 30 : 38; height: width; source: d.model.decoration; scale: app.sobre ? 1.08 : 1; Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } } }
                        Column { x: p.enLista ? 50 : 4; width: parent.width - x - 4; y: p.enLista ? (parent.height - height) / 2 : 53; spacing: -2
                            N.Texto { width: parent.width; horizontalAlignment: p.enLista ? Text.AlignLeft : Text.AlignHCenter; text: d.nom[0]; font.pixelSize: 12; font.weight: p.enLista ? Font.Bold : Font.Medium; wrapMode: p.enLista || d.nom[1] ? Text.NoWrap : Text.WordWrap; maximumLineCount: p.enLista || d.nom[1] ? 1 : 2; lineHeight: 0.95 }
                            N.Texto { width: parent.width; horizontalAlignment: p.enLista ? Text.AlignLeft : Text.AlignHCenter; visible: text !== ""; text: d.nom[1]; font.pixelSize: 10; color: N.Tema.tenue } }
                    }
                }
                N.Texto { parent: rejilla; anchors.centerIn: parent; visible: rejilla.count === 0; text: menu.cat === 0 ? "Haz clic derecho en una aplicación para fijarla aquí" : "Nada por aquí"; color: N.Tema.tenue }
            }
            Column { id: abc; visible: menu.cat === 1; anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 0
                Repeater { model: Object.keys(p.letras).sort()
                    N.Boton { required property string modelData; width: 17; height: Math.min(17, abc.parent.height / Object.keys(p.letras).length); radio: 8; ayuda: ""; Accessible.name: "Ir a la letra " + modelData; activeFocusOnTab: false; onPulsado: rejilla.positionViewAtIndex(p.letras[modelData], GridView.Beginning); N.Texto { anchors.centerIn: parent; text: modelData; font.pixelSize: 9; font.weight: Font.Bold; color: parent.parent.sobre ? N.Tema.acento : N.Tema.tenue } } } }
        }
    }
    // ---- ocultas
    ColumnLayout { anchors.fill: parent; visible: menu.verOcultas; spacing: 8
        RowLayout { N.Boton { Layout.preferredWidth: 36; Layout.preferredHeight: 36; radio: 18; base: N.Tema.tarjeta; ayuda: "Volver"; onPulsado: menu.verOcultas = false; N.Icono { anchors.centerIn: parent; nombre: "arrow_back"; tam: 20 } } N.Texto { text: "Aplicaciones que ocultaste"; font.pixelSize: 16; font.weight: Font.Bold } }
        ListView { id: lo; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 5; model: p.ocultas
            delegate: Rectangle { required property string modelData; width: ListView.view.width; height: 48; radius: 16; color: N.Tema.tarjeta; N.Texto { x: 16; height: 48; width: parent.width - 170; text: Oficios.de(modelData, modelData.replace(/\.desktop$/, "").split(".").pop())[0]; font.weight: Font.Bold }
                N.Boton { anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } width: 136; height: 34; radio: 17; base: N.Tema.acento; ayuda: ""; Accessible.name: "Volver a mostrar"; onPulsado: { Plasmoid.configuration.hiddenApplications = p.ocultas.filter(x => x !== modelData) } N.Texto { anchors.centerIn: parent; text: "Volver a mostrar"; font.pixelSize: 12; font.weight: Font.Bold; color: N.Tema.sobreAcento } } }
            N.Texto { parent: lo; anchors.centerIn: parent; visible: lo.count === 0; text: "No has ocultado ninguna. Se ocultan con clic derecho."; color: N.Tema.tenue } } }
    // ---- clic derecho
    PlasmaExtras.Menu {
        id: opciones
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        function sumar(texto, icono, f) { const x = uno.createObject(opciones, { text: texto, icon: icono }); x.clicked.connect(f); addMenuItem(x) }
        function abrir(donde, i, m) {
            clearMenuItems(); visualParent = donde; const fav = raiz.programas.favoritesModel, id = m.favoriteId, modelo_ = p.lista, fila = p.origen(i), limpio = p.limpia(id)
            if (id && fav.enabled) { const ya = fav.isFavorite(id); sumar(ya ? "Quitar de Favoritas" : "Añadir a Favoritas", ya ? "bookmark-remove" : "bookmark-new", () => ya ? fav.removeFavorite(id) : fav.addFavorite(id)) }
            if (/\.desktop$/.test(limpio)) { const f = N.Estado.fijados.indexOf("applications:" + limpio) >= 0; sumar(f ? "Quitar del dock" : "Fijar en el dock", f ? "window-unpin" : "window-pin", () => N.Estado.fijar(limpio, !f)) }
            for (const a of (m.hasActionList ? m.actionList ?? [] : [])) { if (a.type === "separator" || !a.text || a.subActions || /TaskManager|addToPanel|addToDesktop/i.test(a.actionId ?? "")) continue; if (a.actionId === "hideApplication") continue; sumar(a.text, a.icon ?? "", () => { if (modelo_.trigger(fila, a.actionId, a.actionArgument)) raiz.cerrar() }) }
            if (limpio) sumar("Ocultar del menú", "view-hidden", () => { Plasmoid.configuration.hiddenApplications = p.ocultas.concat([limpio]) })
            openRelative()
        }
    }
    Component { id: uno; PlasmaExtras.MenuItem { } }
}
