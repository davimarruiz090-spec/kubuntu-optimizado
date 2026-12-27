import QtQuick
import QtQuick.Layouts
import "../../../../../nebula/piezas" as N

FocusScope {
    id: p
    readonly property string bin: "$HOME/.local/share/nebula/bin/nebula-ambiente"
    property var fondos: []
    property bool auto: false
    property string poniendo: ""
    N.Orden { id: o }
    function leer() { o.correr(bin + " --galeria", t => { try { const j = JSON.parse(t); p.fondos = j.fondos; p.auto = j.auto } catch (e) { } p.poniendo = "" }) }
    function poner(r) { poniendo = r; o.correr(bin + " '" + r.replace(/'/g, "'\\''") + "'", () => p.leer()) }
    Component.onCompleted: leer()
    ColumnLayout {
        anchors.fill: parent; spacing: 10
        RowLayout {
            Layout.fillWidth: true; spacing: 10
            ColumnLayout { Layout.fillWidth: true; spacing: 0; N.Texto { text: "Elige un fondo"; font.pixelSize: 16; font.weight: Font.Bold } N.Texto { Layout.fillWidth: true; text: "Los colores de todo el sistema cambian a juego"; font.pixelSize: 11; color: N.Tema.tenue } }
            N.Boton { Layout.preferredWidth: t1.implicitWidth + 24; Layout.preferredHeight: 32; radio: 11; base: p.auto ? N.Tema.acento : N.Tema.tarjeta; ayuda: "El valle amanece, se ilumina y anochece contigo"; onPulsado: { p.poniendo = "auto"; raiz.fondoAuto = !p.auto; o.correr(p.bin + " --auto " + (p.auto ? "no" : "si"), () => p.leer()) }
                Row { id: t1; anchors.centerIn: parent; spacing: 8; N.Icono { nombre: p.auto ? "check_circle" : "schedule"; tam: 16; color: p.auto ? N.Tema.sobreAcento : N.Tema.acento } N.Texto { height: 16; text: "Según la hora"; font.weight: Font.Bold; color: p.auto ? N.Tema.sobreAcento : N.Tema.texto } } }
            N.Boton { Layout.preferredWidth: t2.implicitWidth + 24; Layout.preferredHeight: 32; radio: 11; base: N.Tema.tarjeta; ayuda: "Usar una foto tuya"; onPulsado: raiz.lanzar("f=$(kdialog --title 'Elige una imagen' --getopenfilename \"$HOME\" 'Imágenes (*.png *.jpg *.jpeg *.webp)') && " + p.bin + " \"$f\"")
                Row { id: t2; anchors.centerIn: parent; spacing: 8; N.Icono { nombre: "add_photo_alternate"; tam: 16; color: N.Tema.acento } N.Texto { height: 16; text: "Usar mi foto"; font.weight: Font.Bold } } }
        }
        N.Tarjeta { id: mov; readonly property bool puesto: N.Tema.ajustes.vivo; Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 14
            N.Icono { x: 13; anchors.verticalCenter: parent.verticalCenter; nombre: "auto_awesome"; tam: 18; color: mov.puesto ? N.Tema.acento : N.Tema.gris }
            Column { x: 42; anchors.verticalCenter: parent.verticalCenter; spacing: -1; N.Texto { text: "Fondo con movimiento"; font.weight: Font.Bold } N.Texto { text: mov.puesto ? "Se para solo con juegos y ventanas en grande" : "Ahora está quieto"; font.pixelSize: 10; color: N.Tema.tenue } }
            N.Interruptor { anchors { right: parent.right; rightMargin: 11; verticalCenter: parent.verticalCenter } puesto: mov.puesto; ayuda: ""; Accessible.name: "Fondo con movimiento"; onPulsado: N.Tema.ajustes.vivo = !mov.puesto } }
        GridView {
            id: g; N.Texto { parent: g; anchors.centerIn: parent; visible: g.count === 0; text: "Preparando los fondos…"; color: N.Tema.tenue; font.pixelSize: 15 }
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true; model: p.fondos; cellWidth: Math.floor(width / 4); cellHeight: Math.round(cellWidth * 9 / 16) + 28; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 400
            delegate: Item {
                required property var modelData
                width: g.cellWidth; height: g.cellHeight
                N.Boton { id: f; anchors { fill: parent; margins: 4 } radio: 18; ayuda: modelData.vivo ?? ""; Accessible.name: modelData.nombre; realce: "transparent"; onPulsado: p.poner(modelData.ruta)
                    Rectangle { anchors { fill: im; margins: -3 } radius: 17; color: "transparent"; border.width: 3; border.color: modelData.actual ? N.Tema.acento : f.sobre ? modelData.acento : "transparent"; Behavior on border.color { ColorAnimation { duration: 140 } } }
                    N.Portadilla { id: im; anchors { top: parent.top; left: parent.left; right: parent.right; margins: 3 } height: Math.round(width * 9 / 16); radio: 14; source: modelData.mini }
                    Rectangle { anchors { right: im.right; top: im.top; margins: 7 } width: 24; height: 24; radius: 12; visible: modelData.actual || p.poniendo === modelData.ruta; color: N.Tema.acento; N.Icono { anchors.centerIn: parent; nombre: p.poniendo === modelData.ruta ? "hourglass_top" : "check"; tam: 16; color: N.Tema.sobreAcento } }
                    Rectangle { visible: !!modelData.vivo && N.Tema.ajustes.vivo; anchors { left: im.left; top: im.top; margins: 7 } width: 22; height: 22; radius: 11; color: "#a0101014"; N.Icono { anchors.centerIn: parent; nombre: "auto_awesome"; tam: 13; color: "#ffffff" } }
                    Row { anchors { left: im.left; leftMargin: 4; top: im.bottom; topMargin: 4 } spacing: 7; Rectangle { width: 10; height: 10; radius: 5; color: modelData.acento; anchors.verticalCenter: parent.verticalCenter } N.Texto { text: modelData.nombre; font.pixelSize: 11; font.weight: Font.Bold; width: im.width - 26 } } }
            }
        }
    }
}
