import QtQuick
import "../../../../../nebula/piezas" as N

FocusScope {
    id: a
    readonly property var cfg: N.Tema.ajustes
    readonly property string bin: "$HOME/.local/share/nebula/bin/nebula-caparazon "
    property string parte: "dock"
    N.Orden { id: o }
    // ---- actualizaciones
    property var act: ({})
    function leerAct() { o.correr("nebula-actualizar estado", t => { const p = t.split("\n#"); let j = {}; try { j = JSON.parse(p[0]) } catch (e) { } j.pausa = p.length > 1; a.act = j }) }
    Component.onCompleted: leerAct()
    readonly property bool ocupado: act.fase === "buscando" || act.fase === "instalando" || pidiendo
    property bool pidiendo: false
    Timer { interval: a.ocupado ? 2000 : 20000; repeat: true; running: true; onTriggered: { a.leerAct(); a.pidiendo = false } }
    function cuando(s) { if (!s) return "nunca"; const d = new Date(s * 1000), h = new Date(), l = Qt.locale(), hh = l.toString(d, "h:mm ap").toLowerCase().replace(/\s*([ap])\.?\s*m\.?/, " $1. m."); if (d.toDateString() === h.toDateString()) return "hoy, " + hh; h.setDate(h.getDate() - 1); return d.toDateString() === h.toDateString() ? "ayer, " + hh : l.toString(d, "d 'de' MMMM") }
    component Cabeza: Row {
        property string icono: ""; property string titulo: ""; property string sub: ""
        x: 14; y: 14; spacing: 10
        Rectangle { width: 31; height: 31; radius: 10; color: N.Tema.acento; N.Icono { visible: icono.length > 1; anchors.centerIn: parent; nombre: icono; tam: 17; color: N.Tema.sobreAcento } N.Kanji { visible: icono.length === 1; anchors.centerIn: parent; text: icono; font.pixelSize: 15; color: N.Tema.sobreAcento } }
        Column { anchors.verticalCenter: parent.verticalCenter; spacing: -2; N.Texto { height: 18; text: titulo; font.pixelSize: 13; font.weight: Font.Bold } N.Texto { text: sub; font.pixelSize: 10; opacity: 0.8 } }
    }
    // ---------------- apariencia
    N.Tarjeta {
        width: 385; height: 192; radius: 16
        Cabeza { icono: "palette"; titulo: "Apariencia"; sub: (N.Tema.estilos.find(e => e[0] === N.Tema.estilo) ?? ["", ""])[1] + " · " + (a.cfg.autoEstilo ? "Automático" : "Manual") }
        N.Segmentos { anchors { right: parent.right; rightMargin: 17 } y: 11; alto: 37; width: 180; parejo: true; valor: a.cfg.autoEstilo ? "auto" : "fija"; opciones: [["auto", "Automático"], ["fija", "Manual"]]; onElegido: k => { if (k === "fija") a.cfg.estilo = N.Tema.estilo; a.cfg.autoEstilo = k === "auto" } }
        Row { x: 15; y: 60; spacing: 7
            Repeater { model: N.Tema.estilos
                N.Boton { id: mi; required property var modelData; readonly property var pl: { N.Tema.acentoKde; N.Tema.baseKde; return N.Tema.paleta(modelData[0]) } readonly property bool esta: N.Tema.estilo === modelData[0]
                    width: 65; height: 121; radio: 12; base: "transparent"; ayuda: ""; Accessible.name: "Estilo " + modelData[1]; onPulsado: { a.cfg.autoEstilo = false; a.cfg.estilo = modelData[0] }
                    Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border.width: mi.esta ? 1.6 : 1; border.color: mi.esta ? N.Tema.acento : Qt.alpha(N.Tema.texto, 0.10) }
                    Rectangle { x: 7; y: 7; width: 51; height: 88; radius: 8; border.width: 1; border.color: Qt.alpha(N.Tema.texto, 0.05); gradient: Gradient { GradientStop { position: 0; color: mi.pl.tarjeta } GradientStop { position: 0.5; color: mi.pl.panel } GradientStop { position: 1; color: mi.pl.panel } }
                        Rectangle { x: 6; anchors { bottom: parent.bottom; bottomMargin: 6 } width: 18; height: 7; radius: 4; color: mi.pl.acento } }
                    N.Texto { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 } width: parent.width - 6; horizontalAlignment: Text.AlignHCenter; text: mi.modelData[1]; font.pixelSize: 10; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 8; font.weight: mi.esta ? Font.Bold : Font.Medium } } } }
    }
    // ---------------- barra y dock
    N.Tarjeta {
        y: 200; width: 385; height: parent.height - 200; radius: 16
        Cabeza { icono: "dock"; titulo: "Barra y dock"; sub: a.parte === "dock" ? "Dock: " + a.cfg.dock + ", " + (a.cfg.modoDock === "dinamico" ? "se esconde" : "fijo") : "Barra: " + a.cfg.barra + (a.cfg.modoBarra === "dinamico" ? ", se esconde" : ", fija") }
        N.Segmentos { anchors { right: parent.right; rightMargin: 17 } y: 11; alto: 37; width: 180; parejo: true; valor: a.parte; opciones: [["barra", "Barra"], ["dock", "Dock"]]; onElegido: k => a.parte = k }
        // maqueta de la pantalla
        Rectangle { id: maq; x: 15; y: 62; width: 148; height: 148; radius: 11; border.width: 2; border.color: N.Tema.panel; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: N.Tema.mez(N.Tema.panel, N.Tema.tarjeta, 0.5) } GradientStop { position: 1; color: N.Tema.alta } }
            Rectangle { readonly property bool abajo: a.cfg.barra === "abajo"; width: (parent.width - 8) * (a.cfg.anchoBarra === "video" ? 0.88 : 1); height: 10; radius: 3; anchors.horizontalCenter: parent.horizontalCenter; y: abajo ? parent.height - 14 : 4; color: a.parte === "barra" ? N.Tema.acento : N.Tema.mez(N.Tema.acento, N.Tema.panel, 0.55); Behavior on y { NumberAnimation { duration: 180 } } Behavior on width { NumberAnimation { duration: 180 } } }
            Rectangle { readonly property string l: a.cfg.dock; readonly property bool pie: l === "izquierda" || l === "derecha"; width: pie ? 9 : 48; height: pie ? 48 : 9; radius: 4; x: l === "izquierda" ? 4 : l === "derecha" ? parent.width - 13 : (parent.width - width) / 2; y: pie ? (parent.height - height) / 2 : l === "arriba" ? 4 : parent.height - 13; color: a.parte === "dock" ? N.Tema.acento : N.Tema.mez(N.Tema.texto, N.Tema.panel, 0.15); Behavior on x { NumberAnimation { duration: 180 } } Behavior on y { NumberAnimation { duration: 180 } } } }
        Column { anchors { left: maq.right; leftMargin: 13; right: parent.right; rightMargin: 16 } y: 60; spacing: 4
            N.Texto { height: 18; text: a.parte === "dock" ? "Modo" : "Ancho"; font.pixelSize: 11; opacity: 0.8 }
            N.Segmentos { visible: a.parte === "dock"; width: parent.width; parejo: true; alto: 29; valor: a.cfg.modoDock; opciones: [["dinamico", "Se esconde"], ["fijo", "Fijo"]]; onElegido: k => { a.cfg.modoDock = k; o.correr(a.bin + "modo " + k) } }
            N.Segmentos { visible: a.parte === "barra"; width: parent.width; parejo: true; alto: 29; valor: a.cfg.anchoBarra; opciones: [["video", "Con curvas"], ["completo", "Entera"]]; onElegido: k => { a.cfg.anchoBarra = k; o.correr(a.bin + "ancho " + k) } }
            N.Texto { height: 20; text: "Posición"; font.pixelSize: 11; opacity: 0.8 }
            N.Segmentos { width: parent.width; parejo: true; alto: 27; valor: a.parte === "dock" ? a.cfg.dock : a.cfg.barra; opciones: a.parte === "dock" ? [["arriba", "", "arrow_upward"], ["abajo", "", "arrow_downward"], ["izquierda", "", "arrow_back"], ["derecha", "", "arrow_forward"]] : [["arriba", "Arriba"], ["abajo", "Abajo"]]
                onElegido: k => { if (a.parte === "dock") { a.cfg.dock = k; if (k === a.cfg.barra) a.cfg.barra = k === "arriba" ? "abajo" : "arriba" } else { a.cfg.barra = k; if (k === a.cfg.dock) a.cfg.dock = k === "arriba" ? "abajo" : "arriba" } o.correr(a.bin + "colocar " + a.cfg.barra + " " + a.cfg.dock) } }
            N.Boton { width: parent.width; height: 27; radio: 11; base: N.Tema.alta; ayuda: "La larga donde está la corta, y al revés"; onPulsado: { const b = a.cfg.barra === "arriba" ? "abajo" : "arriba"; a.cfg.barra = b; if (a.cfg.dock === b) a.cfg.dock = b === "arriba" ? "abajo" : "arriba"; o.correr(a.bin + "colocar " + a.cfg.barra + " " + a.cfg.dock) }
                Row { anchors.centerIn: parent; spacing: 6; N.Icono { nombre: "swap_vert"; tam: 15; color: N.Tema.gris } N.Texto { height: 15; text: "Invertir las dos"; font.pixelSize: 11; font.weight: Font.Bold } } } }
        Item { x: 16; width: parent.width - 32; anchors { bottom: parent.bottom; bottomMargin: 12 } height: 24
            N.Texto { height: 24; text: a.parte === "dock" ? "Teñir los programas abiertos" : "Esconderla al abrir algo en grande"; font.pixelSize: 11; font.weight: Font.Bold }
            N.Interruptor { visible: a.parte === "dock"; anchors.right: parent.right; y: 1; puesto: a.cfg.iconosTenidos; ayuda: puesto ? "Ver los iconos con sus colores" : "Grises los cerrados y de color los abiertos"; onPulsado: a.cfg.iconosTenidos = !a.cfg.iconosTenidos }
            N.Interruptor { visible: a.parte === "barra"; anchors.right: parent.right; y: 1; puesto: a.cfg.modoBarra === "dinamico"; ayuda: puesto ? "Dejarla siempre a la vista" : "Saldrá al llevar el ratón a su borde"; onPulsado: { a.cfg.modoBarra = puesto ? "fijo" : "dinamico"; o.correr(a.bin + "modobarra " + a.cfg.modoBarra) } } }
    }
    // ---------------- barras de sonido
    N.Tarjeta {
        x: 395; width: parent.width - 395; height: 108; radius: 16
        Cabeza { icono: "music_note"; titulo: "Música"; sub: "Barras al pie del fondo" }
        N.Segmentos { x: 14; y: 60; width: parent.width - 28; parejo: true; alto: 34; valor: a.cfg.ondas ? "si" : "no"; opciones: [["no", "Quitar"], ["si", "Barras"]]; onElegido: k => a.cfg.ondas = k === "si" }
    }
    // ---------------- actualizaciones
    N.Tarjeta {
        x: 395; y: 116; width: parent.width - 395; height: parent.height - 116; radius: 16
        Cabeza { icono: "猫"; titulo: "Actualizaciones"; sub: a.act.pausa ? "En pausa" : "Automáticas" }
        N.Interruptor { anchors { right: parent.right; rightMargin: 13 } y: 19; puesto: !a.act.pausa; ayuda: puesto ? "Pausar las automáticas" : "Volver a activarlas"; onPulsado: { const n = !a.act.pausa; a.act = Object.assign({}, a.act, { pausa: n }); o.correr("nebula-actualizar " + (n ? "pausar" : "reanudar"), () => a.leerAct()) } }
        Rectangle { x: 14; y: 60; width: 24; height: 24; radius: 12; color: a.act.resultado === "error" ? N.Tema.rojo : N.Tema.acento
            N.Icono { id: gira; anchors.centerIn: parent; tam: 15; color: N.Tema.sobreAcento; nombre: a.ocupado ? "sync" : a.act.resultado === "error" ? "priority_high" : a.act.reinicio ? "restart_alt" : "check"; RotationAnimation on rotation { running: a.ocupado; from: 0; to: 360; duration: 1300; loops: Animation.Infinite; onRunningChanged: if (!running) gira.rotation = 0 } } }
        Column { x: 47; y: 56; width: parent.width - 54; spacing: -2
            N.Texto { width: parent.width; height: 18; text: a.act.fase === "instalando" ? "Instalando…" : a.ocupado ? "Buscando…" : a.act.resultado === "error" ? "Algo falló" : a.act.reinicio ? "Falta reiniciar" : a.act.resultado === "pospuesto" ? "Falta terminar" : a.act.ultima ? "Estás al día" : "Aún sin revisar"; font.weight: Font.Bold }
            N.Texto { width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 2; text: a.act.fase === "instalando" || a.act.resultado === "error" ? (a.act.motivo ?? "") : a.ocupado ? "Puedes seguir usando la PC" : a.act.reinicio ? "Se aplica al encender otra vez" : a.act.resultado === "pospuesto" ? "Seguirá cuando la PC esté libre" : (a.act.pendientes ?? []).length ? "Cierra " + a.act.pendientes.join(", ") + " para actualizarlo" : "Revisado: " + a.cuando(a.act.ultima); font.pixelSize: 10; color: N.Tema.tenue } }
        N.Boton { x: 14; y: 97; width: parent.width - 28; height: 32; radio: 11; base: N.Tema.alta; opacity: a.ocupado ? 0.5 : 1; ayuda: ""; Accessible.name: "Buscar ahora"; onPulsado: if (!a.ocupado) { a.pidiendo = true; o.correr("nebula-actualizar ahora", () => a.leerAct()) }
            N.Texto { anchors.centerIn: parent; text: "Buscar ahora"; font.weight: Font.Bold } }
        N.Texto { x: 15; y: 139; height: 16; text: "Lo último"; font.pixelSize: 10; color: N.Tema.tenue }
        ListView { anchors { fill: parent; topMargin: 157; leftMargin: 14; rightMargin: 14; bottomMargin: 10 } clip: true; spacing: 5; boundsBehavior: Flickable.StopAtBounds; model: a.act.cambios ?? []
            delegate: Column { required property var modelData; width: ListView.view.width; spacing: -1
                N.Texto { width: parent.width; text: (modelData.nombres ?? []).join(", "); font.pixelSize: 11; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; maximumLineCount: 2 }
                N.Texto { text: a.cuando(modelData.fecha) + (modelData.n > (modelData.nombres ?? []).length ? " · y " + (modelData.n - modelData.nombres.length) + " piezas más" : ""); font.pixelSize: 9; color: N.Tema.tenue } }
            N.Texto { visible: !(a.act.cambios ?? []).length; width: parent.width; wrapMode: Text.WordWrap; text: "Cuando se instale algo, saldrá aquí."; font.pixelSize: 11; color: N.Tema.tenue } }
    }
}
