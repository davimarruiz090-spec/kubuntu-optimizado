import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../../../../../nebula/piezas" as N
import "../../../../../nebula/piezas/Oficios.js" as Oficios

FocusScope {
    id: menu
    focus: true
    readonly property var cfg: N.Tema.ajustes
    readonly property bool conApps: raiz.pagina === "apps"
    readonly property bool general: raiz.pagina !== "emojis" && raiz.pagina !== "portapapeles"     // escribir busca en todo el equipo
    readonly property bool buscando: general && campo.text.trim() !== ""
    property int cat: 1                      // 0 favoritas, 1 todas, 2… categorías
    property bool verOcultas: false
    function listo() { campo.text = ""; cat = 1; verOcultas = false; campo.forceActiveFocus(); pag.item?.inicio?.() }
    Component.onCompleted: listo()
    Binding { target: raiz.buscador; property: "query"; value: menu.general ? campo.text : "" }
    Shortcut { sequence: "Ctrl+H"; onActivated: { raiz.pagina = "apps"; campo.text = ""; menu.verOcultas = !menu.verOcultas } }
    readonly property var dibujos: [[/^(todo|all)/i, "apps"], [/juego|game/i, "sports_esports"], [/internet|web/i, "public"], [/multimedia|sonido|v[ií]deo/i, "play_circle_filled"], [/gr[aá]fic/i, "image"], [/oficina|office/i, "business_center"], [/sistema|system/i, "computer"], [/prefer|ajuste|config/i, "settings"], [/utili|acceso|herr/i, "build"], [/educa|cien/i, "school"], [/desarr|progra/i, "code"]]
    function dibujo(t) { for (const d of dibujos) if (d[0].test(t)) return d[1]; return "folder" }
    // ---------------- carril de categorías
    Rectangle {
        x: 6; y: 6; width: 40; height: parent.height - 12; radius: 15; color: N.Tema.mez(N.Tema.panel, N.Tema.tarjeta, 0.85)
        Column { x: 4; y: 9; spacing: 3
            Repeater { model: raiz.programas
                N.Boton { id: ct; required property int index; required property var model; readonly property bool esta: menu.conApps && !menu.buscando && menu.cat === index; readonly property string nom: index === 0 ? "Favoritas" : index === 1 ? "Todas las aplicaciones" : (model.display ?? "")
                    visible: nom !== "" && y < 400; width: 32; height: visible ? 28 : 0; radio: 9; base: esta ? N.Tema.acento : "transparent"; ayuda: nom; onPulsado: { campo.text = ""; raiz.pagina = "apps"; menu.cat = index; menu.verOcultas = false }
                    N.Icono { anchors.centerIn: parent; nombre: ct.index === 0 ? "favorite" : ct.index === 1 ? "apps" : menu.dibujo(ct.nom); tam: 15; color: ct.esta ? N.Tema.sobreAcento : N.Tema.gris } } } }
        Column { x: 4; anchors { bottom: parent.bottom; bottomMargin: 7 } spacing: 3
            Repeater { model: [["archivos", "folder_open", "Mis archivos"], ["ajustes", "settings", "Ajustes de la PC"], ["", "power_settings_new", "Apagar o reiniciar"]]
                N.Boton { id: ab; required property var modelData; readonly property bool esta: raiz.pagina === modelData[0]; width: 32; height: 28; radio: 9; base: esta ? N.Tema.acento : "transparent"; ayuda: modelData[2]; onPulsado: { if (modelData[0] === "") { N.Estado.abrirSesion(); return } campo.text = ""; raiz.pagina = modelData[0] }
                    N.Icono { anchors.centerIn: parent; nombre: ab.modelData[1]; tam: 15; color: ab.esta ? N.Tema.sobreAcento : N.Tema.gris } } } }
    }
    Item {
        anchors { fill: parent; leftMargin: 70; rightMargin: 16; topMargin: 14; bottomMargin: 12 }
        // ---------------- contenido
        ColumnLayout {
            anchors.fill: parent; spacing: 8
            RowLayout {
                Layout.fillWidth: true; Layout.fillHeight: false; spacing: 10
                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 40; radius: 20; color: N.Tema.tarjeta; border.width: 1.5; border.color: campo.activeFocus ? N.Tema.acento : "transparent"
                    N.Icono { x: 15; anchors.verticalCenter: parent.verticalCenter; nombre: "search"; tam: 16; color: N.Tema.gris }
                    TextInput {
                        id: campo; anchors { fill: parent; leftMargin: 41; rightMargin: 52 } verticalAlignment: TextInput.AlignVCenter; focus: true; clip: true; selectByMouse: true; HoverHandler { cursorShape: Qt.IBeamCursor }
                        color: N.Tema.texto; font.family: N.Tema.letra; font.pixelSize: 13; font.weight: Font.Medium; selectionColor: N.Tema.acento; selectedTextColor: N.Tema.sobreAcento; Accessible.name: "Buscar"
                        Keys.onDownPressed: menu.buscando ? hallados.incrementCurrentIndex() : pag.item?.forceActiveFocus()
                        Keys.onUpPressed: if (menu.buscando) hallados.decrementCurrentIndex()
                        Keys.onEscapePressed: if (text) text = ""; else raiz.cerrar()
                        onAccepted: if (menu.buscando) { if (hallados.count) hallados.abrir(Math.max(0, hallados.currentIndex)) } else pag.item?.elegir?.()
                        N.Texto { anchors.verticalCenter: parent.verticalCenter; visible: !parent.text; color: N.Tema.tenue; font.pixelSize: 13; text: raiz.pagina === "emojis" ? "Busca un emoji: gato, corazón, risa…" : raiz.pagina === "portapapeles" ? "Busca en lo que copiaste…" : "Busca aplicaciones, archivos o ajustes…" }
                    }
                    N.Boton { anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } width: 34; height: 22; radio: 7; base: N.Tema.alta; ayuda: ""; Accessible.name: "Borrar o cerrar"; onPulsado: if (campo.text) menu.listo(); else raiz.cerrar(); N.Texto { anchors.centerIn: parent; text: campo.text ? "✕" : "Esc"; font.pixelSize: 10; color: N.Tema.texto } }
                }
                N.Boton { visible: menu.conApps; Layout.preferredWidth: 34; Layout.preferredHeight: 34; radio: 17; base: N.Tema.tarjeta; ayuda: menu.cfg.listaApps ? "Ver en cuadrícula" : "Ver en lista"; onPulsado: menu.cfg.listaApps = !menu.cfg.listaApps; N.Icono { anchors.centerIn: parent; nombre: menu.cfg.listaApps ? "view_module" : "view_list"; tam: 16; color: N.Tema.tenue } }
                N.Segmentos { alto: 40; pildora: true; valor: raiz.pagina; opciones: [["apps", "Apps", "apps"], ["emojis", "Emojis", "mood"], ["portapapeles", "Portapapeles", "content_paste"]]; onElegido: k => { campo.text = ""; raiz.pagina = k; campo.forceActiveFocus() } }
            }
            Loader {
                id: pag; Layout.fillWidth: true; Layout.fillHeight: true; visible: !menu.buscando
                source: ({ apps: "Apps.qml", emojis: "Emojis.qml", portapapeles: "Portapapeles.qml", archivos: "Archivos.qml", ajustes: "Atajos.qml" })[raiz.pagina] ?? "Apps.qml"
                Binding { target: pag.item; property: "filtro"; value: campo.text; when: pag.item && pag.item.filtro !== undefined }
            }
            // ---------------- resultados de la búsqueda
            ListView {
                id: hallados
                Layout.fillWidth: true; Layout.fillHeight: true; visible: menu.buscando; clip: true; spacing: 4; currentIndex: 0; boundsBehavior: Flickable.StopAtBounds
                model: menu.buscando && raiz.buscador.count ? raiz.buscador.modelForRow(0) : null
                onCountChanged: currentIndex = 0
                function abrir(i) { if (model && model.trigger(i, "", null)) raiz.cerrar() }
                section.property: "group"
                section.delegate: N.Texto { required property string section; height: 28; leftPadding: 8; text: section.toUpperCase(); font.pixelSize: 10; font.weight: Font.Bold; color: N.Tema.tenue }
                delegate: N.Boton {
                    id: r; required property int index; required property var model
                    readonly property bool primero: ListView.isCurrentItem; readonly property color tinta: primero ? N.Tema.sobreAcento : N.Tema.texto
                    readonly property var nom: Oficios.de(model.favoriteId, model.display)
                    width: ListView.view.width; height: primero ? 52 : 44; radio: 14; base: primero ? N.Tema.acento : "transparent"; ayuda: ""; Accessible.name: model.display ?? ""; onPulsado: hallados.abrir(index)
                    Kirigami.Icon { id: ri; x: 14; anchors.verticalCenter: parent.verticalCenter; width: r.primero ? 30 : 26; height: width; source: r.model.decoration }
                    Column { anchors { left: ri.right; leftMargin: 14; right: parent.right; rightMargin: 100; verticalCenter: parent.verticalCenter } spacing: -1; N.Texto { width: parent.width; text: r.nom[0]; font.pixelSize: r.primero ? 14 : 12; font.weight: Font.Bold; color: r.tinta } N.Texto { width: parent.width; visible: text !== ""; text: r.nom[1] || (r.model.description ?? ""); font.pixelSize: 10; color: Qt.alpha(r.tinta, 0.7) } }
                    Row { visible: r.primero; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 6; N.Icono { nombre: "keyboard_return"; tam: 18; color: r.tinta } N.Texto { height: 18; text: "Abrir"; font.weight: Font.Bold; color: r.tinta } }
                }
                N.Texto { parent: hallados; anchors.centerIn: parent; visible: menu.buscando && hallados.count === 0 && !raiz.buscador.querying; text: "No encontré nada con ese nombre"; color: N.Tema.tenue; font.pixelSize: 15 }
            }
        }
    }
}
