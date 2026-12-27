import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.clipboard as Papeles
import "../../../../../nebula/piezas" as N

FocusScope {
    id: c
    property string filtro: ""
    property bool seguro: false
    Papeles.HistoryModel { id: papeles }
    function elegir() { if (l.currentItem) l.currentItem.usar() }
    ColumnLayout {
        anchors.fill: parent; spacing: 8
        RowLayout { Layout.fillWidth: true; Layout.leftMargin: 6
            N.Texto { Layout.fillWidth: true; text: "Portapapeles"; font.pixelSize: 13; font.weight: Font.Bold }
            N.Boton { visible: l.count > 0; Layout.preferredWidth: li.implicitWidth + 26; Layout.preferredHeight: 26; radio: 10; base: c.seguro ? N.Tema.acento : N.Tema.tarjeta; ayuda: ""; Accessible.name: "Limpiar todo"; onPulsado: if (c.seguro) { papeles.clearHistory(); c.seguro = false } else { c.seguro = true; dud.restart() }
                Timer { id: dud; interval: 3500; onTriggered: c.seguro = false }
                N.Texto { id: li; anchors.centerIn: parent; text: c.seguro ? "¿Borrar todo?" : "Limpiar"; font.pixelSize: 12; font.weight: Font.Bold; color: c.seguro ? N.Tema.sobreAcento : N.Tema.texto } } }
        ListView {
            id: l; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; focus: true; model: papeles; boundsBehavior: Flickable.StopAtBounds
            Keys.onReturnPressed: c.elegir()
            delegate: Item {
                id: d; required property int index; required property var model
                readonly property bool foto: !!model.decoration && !(model.display ?? "")
                readonly property string t: String(model.display ?? "").trim()
                readonly property bool va: c.filtro === "" || t.toLowerCase().indexOf(c.filtro.toLowerCase()) >= 0
                function usar() { papeles.moveToTop(d.model.uuid); raiz.cerrar() }
                width: ListView.view.width; height: va ? (foto ? 104 : Math.min(84, tx.implicitHeight + 28)) + 6 : 0; visible: va
                N.Boton { anchors { fill: parent; bottomMargin: 6 } radio: 14; base: d.ListView.isCurrentItem && l.activeFocus ? N.Tema.alta : N.Tema.tarjeta; ayuda: ""; Accessible.name: d.foto ? "Imagen copiada" : d.t.slice(0, 60); onPulsado: d.usar()
                    N.Texto { id: tx; visible: !d.foto; x: 16; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 110; text: d.t.slice(0, 400); wrapMode: Text.WrapAnywhere; maximumLineCount: 3 }
                    Kirigami.Icon { visible: d.foto; x: 12; anchors.verticalCenter: parent.verticalCenter; width: 150; height: 82; source: d.model.decoration }
                    N.Texto { visible: d.index === 0; anchors { right: parent.right; rightMargin: 48; verticalCenter: parent.verticalCenter } text: "Listo"; font.pixelSize: 11; font.weight: Font.Bold; color: N.Tema.acento }
                    N.Boton { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } width: 32; height: 32; radio: 16; ayuda: "Quitar de la lista"; onPulsado: papeles.remove(d.model.uuid); N.Icono { anchors.centerIn: parent; nombre: "close"; tam: 17; color: N.Tema.tenue } } }
            }
            Column { anchors.centerIn: parent; visible: l.count === 0; spacing: 6; N.Icono { anchors.horizontalCenter: parent.horizontalCenter; nombre: "content_paste"; tam: 40; color: N.Tema.tenue } N.Texto { anchors.horizontalCenter: parent.horizontalCenter; text: "Aún no has copiado nada"; font.weight: Font.Bold } N.Texto { anchors.horizontalCenter: parent.horizontalCenter; text: "Lo que copies con Ctrl + C aparecerá aquí"; color: N.Tema.tenue } }
        }
        N.Texto { Layout.alignment: Qt.AlignHCenter; visible: l.count > 0; text: "Toca uno y pégalo con Ctrl + V"; font.pixelSize: 11; color: N.Tema.tenue }
    }
}
