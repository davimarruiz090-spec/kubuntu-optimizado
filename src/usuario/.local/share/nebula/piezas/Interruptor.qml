import QtQuick
Boton {
    id: i
    property bool puesto: false
    implicitWidth: 38; implicitHeight: 22; radio: 11; base: puesto ? Tema.acento : Tema.alta
    Rectangle { width: 14; height: 14; radius: 7; y: 4; x: i.puesto ? i.width - 18 : 4; color: i.puesto ? Tema.sobreAcento : Tema.tenue; Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } } }
}
