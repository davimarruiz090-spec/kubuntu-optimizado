import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker
import "../../../../../nebula/piezas" as N

FocusScope {
    id: p
    function ruta(k) { return StandardPaths.writableLocation(k) }
    Kicker.RecentUsageModel { id: recientes; favoritesModel: raiz.programas.favoritesModel; shownItems: Kicker.RecentUsageModel.OnlyDocs }
    ColumnLayout {
        anchors.fill: parent; spacing: 10
        GridLayout {
            Layout.fillWidth: true; columns: 4; columnSpacing: 10; rowSpacing: 10
            Repeater {
                model: [["home", "Mi carpeta", p.ruta(StandardPaths.HomeLocation)], ["description", "Documentos", p.ruta(StandardPaths.DocumentsLocation)], ["download", "Descargas", p.ruta(StandardPaths.DownloadLocation)], ["image", "Imágenes", p.ruta(StandardPaths.PicturesLocation)], ["music_note", "Música", p.ruta(StandardPaths.MusicLocation)], ["movie", "Vídeos", p.ruta(StandardPaths.MoviesLocation)], ["desktop_windows", "Escritorio", p.ruta(StandardPaths.DesktopLocation)], ["delete", "Papelera", "trash:/"]]
                N.Boton { required property var modelData; Layout.fillWidth: true; Layout.preferredWidth: 10; Layout.preferredHeight: 80; radio: 16; base: N.Tema.tarjeta; ayuda: ""; Accessible.name: modelData[1]; onPulsado: { raiz.lanzar("dolphin --new-window '" + modelData[2] + "'") }
                    Rectangle { x: 12; y: 11; width: 31; height: 31; radius: 10; color: N.Tema.acento; N.Icono { anchors.centerIn: parent; nombre: modelData[0]; tam: 18; color: N.Tema.sobreAcento } }
                    N.Texto { anchors { left: parent.left; leftMargin: 14; bottom: parent.bottom; bottomMargin: 11 } text: modelData[1]; font.pixelSize: 12; font.weight: Font.Bold } }
            }
        }
        N.Texto { Layout.leftMargin: 6; Layout.topMargin: 6; text: "Lo último que abriste"; font.pixelSize: 13; font.weight: Font.Bold }
        ListView {
            id: vista; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 4; model: recientes; boundsBehavior: Flickable.StopAtBounds
            delegate: N.Boton { required property int index; required property var model; width: ListView.view.width; height: 46; radio: 13; ayuda: ""; Accessible.name: model.display ?? ""; visible: (model.display ?? "") !== ""; onPulsado: if (vista.model.trigger(index, "", null)) raiz.cerrar()
                RowLayout { anchors { fill: parent; leftMargin: 10; rightMargin: 14 } spacing: 12; Kirigami.Icon { Layout.preferredWidth: 28; Layout.preferredHeight: 28; source: model.decoration } ColumnLayout { Layout.fillWidth: true; spacing: 0; N.Texto { Layout.fillWidth: true; text: model.display ?? ""; font.pixelSize: 12; font.weight: Font.DemiBold } N.Texto { Layout.fillWidth: true; visible: text !== ""; text: model.description ?? ""; font.pixelSize: 10; color: N.Tema.tenue } } } }
            N.Texto { parent: vista; anchors.centerIn: parent; visible: vista.count === 0; text: "Cuando abras documentos o fotos, aparecerán aquí"; color: N.Tema.tenue }
        }
    }
}
