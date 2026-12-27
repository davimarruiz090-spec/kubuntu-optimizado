import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.private.volume as Vol
import "../../../../../nebula/piezas" as N

FocusScope {
    id: m
    readonly property var cfg: N.Tema.ajustes
    readonly property var rep: mpris.currentPlayer
    readonly property bool hay: !!rep && (rep.track ?? "") !== ""
    readonly property bool suena: hay && rep.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string titulo: hay ? rep.track : ""
    readonly property string artista: hay ? (rep.artist || rep.identity || "") : ""
    readonly property real largo: hay ? Number(rep.length ?? 0) : 0
    property real pos: 0
    Mpris.Mpris2Model { id: mpris }
    function mmss(us) { const s = Math.max(0, Math.floor(us / 1000000)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    Timer { interval: 500; repeat: true; triggeredOnStart: true; running: m.hay; onTriggered: { m.rep.updatePosition(); m.pos = Number(m.rep.position ?? 0) } }
    // ---- barras que siguen el volumen de lo que suena (solo con esta página abierta)
    Vol.VolumeMonitor { id: oido; target: m.suena ? raiz.sal : null }
    property real pulso: 0
    property int golpe: 0
    Timer { interval: 60; repeat: true; running: m.suena && (m.cfg.compacta || !m.cfg.letra); onTriggered: { const v = Math.min(1, Math.pow(Math.max(0, Number(oido.volume) || 0), 0.7) * 1.25); m.pulso = v > m.pulso ? v : m.pulso * 0.80 + v * 0.20; m.golpe++ } }
    onSuenaChanged: if (!suena) { pulso = 0; golpe++ }
    component Barras: Row {
        id: bs
        property int cuantas: 34
        property real tope: 200
        spacing: 5
        Repeater { model: bs.cuantas
            Rectangle { required property int index; readonly property real cen: 1 - Math.abs(index / (bs.cuantas - 1) - 0.5) * 0.9; anchors.verticalCenter: parent.verticalCenter; width: Math.max(3, (bs.width - 5 * (bs.cuantas - 1)) / bs.cuantas); radius: width / 2
                height: Math.max(width, bs.tope * (m.golpe, m.pulso) * cen * (0.42 + 0.58 * Math.abs(Math.sin(m.golpe * (0.21 + (index * 7 % 11) * 0.031) + index * 1.7)))); color: N.Tema.mez(N.Tema.acento, "#dfe6ee", Math.max(0, index / bs.cuantas - 0.35) * 1.1)
                Behavior on height { NumberAnimation { duration: 75 } } } }
    }
    component Disco: Item {
        id: d
        property real lado: 220
        width: lado + (m.suena ? lado * 0.42 : 0); height: lado
        Behavior on width { NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
        Item { x: d.width - d.lado * 0.94; anchors.verticalCenter: parent.verticalCenter; width: d.lado * 0.94; height: width; visible: d.width > d.lado + 2
            Item { anchors.fill: parent
                RotationAnimation on rotation { running: m.suena; from: 0; to: 360; duration: 7000; loops: Animation.Infinite }
                Rectangle { anchors.fill: parent; radius: width / 2; color: "#0d0d0f" }
                Repeater { model: 5; Rectangle { required property int index; anchors.centerIn: parent; width: parent.width * (0.93 - index * 0.10); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: "#26ffffff" } }
                Shape { anchors.fill: parent; opacity: 0.16; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillColor: "#ffffff"; PathAngleArc { centerX: d.lado * 0.47; centerY: d.lado * 0.47; radiusX: d.lado * 0.45; radiusY: d.lado * 0.45; startAngle: -58; sweepAngle: 24 } PathLine { x: d.lado * 0.47; y: d.lado * 0.47 } }
                    ShapePath { strokeWidth: 0; strokeColor: "transparent"; fillColor: "#ffffff"; PathAngleArc { centerX: d.lado * 0.47; centerY: d.lado * 0.47; radiusX: d.lado * 0.45; radiusY: d.lado * 0.45; startAngle: 122; sweepAngle: 24 } PathLine { x: d.lado * 0.47; y: d.lado * 0.47 } } }
                N.Portadilla { anchors.centerIn: parent; width: parent.width * 0.40; height: width; radio: width / 2; source: m.hay ? (m.rep.artUrl ?? "") : "" }
                Rectangle { anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: N.Tema.panel } } }
        Rectangle { width: d.lado; height: d.lado; radius: 15; color: N.Tema.alta; N.Icono { anchors.centerIn: parent; nombre: "album"; tam: d.lado * 0.5; color: N.Tema.acento; visible: car.status !== Image.Ready } }
        N.Portadilla { id: car; width: d.lado; height: d.lado; radio: 15; source: m.hay ? (m.rep.artUrl ?? "") : "" }
    }
    // ---- letra (solo si se activa; se pide a lrclib.net con el título y el artista)
    property var versos: []
    property string notaLetra: ""
    property string pedida: ""
    readonly property int verso: { let k = -1; for (let i = 0; i < versos.length; ++i) if (versos[i].t <= pos / 1000000 + 0.3) k = i; else break; return k }
    function limpio(s) { return s.replace(/\([^)]*\)|\[[^\]]*\]/g, "").replace(/\b(official|video|audio|lyrics?|oficial|letra|hd|4k)\b/gi, "").replace(/\s+/g, " ").trim() }
    function pedir() {
        const k = titulo + "|" + artista; if (!cfg.letra || !hay || pedida === k) return; pedida = k; versos = []; notaLetra = "Buscando la letra…"
        let t = limpio(titulo), a = limpio(artista).replace(/ - Topic$/i, ""); const g = t.split(" - "); if (g.length === 2) { a = g[0]; t = g[1] }
        const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState !== XMLHttpRequest.DONE || m.pedida !== k) return
            let r = null; try { r = JSON.parse(x.responseText) } catch (e) { }
            const o = (Array.isArray(r) ? r : []).filter(z => z.syncedLyrics).sort((p, q) => Math.abs(p.duration - m.largo / 1e6) - Math.abs(q.duration - m.largo / 1e6))[0]
            if (!o) { m.notaLetra = "No encontré la letra de esta canción"; return }
            m.versos = o.syncedLyrics.split("\n").map(l => { const y = /^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/.exec(l); return y ? { t: Number(y[1]) * 60 + Number(y[2]), s: y[3] || "♪" } : null }).filter(l => l); m.notaLetra = "" }
        x.open("GET", "https://lrclib.net/api/search?track_name=" + encodeURIComponent(t) + "&artist_name=" + encodeURIComponent(a)); x.send()
    }
    onTituloChanged: pedir()
    Component.onCompleted: pedir()
    // ---------------- con música
    Item {
        anchors.fill: parent; visible: m.hay
        // normal
        Item { width: parent.width; height: parent.height - 76; visible: !m.cfg.compacta
            Column { x: 4; anchors { verticalCenter: parent.verticalCenter; verticalCenterOffset: 10 } spacing: 10
                Disco { lado: 212 }
                Column { width: 212; spacing: 1; N.Texto { width: parent.width; height: 24; horizontalAlignment: Text.AlignHCenter; text: m.titulo; font.family: N.Tema.serifa; font.pixelSize: 16; font.weight: Font.Bold } N.Texto { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: m.artista + (m.rep?.album ? "  ·  " + m.rep.album : ""); font.pixelSize: 11 } } }
            Item { anchors { left: parent.left; leftMargin: 334; right: parent.right; top: parent.top; topMargin: 44; bottom: parent.bottom } clip: true
                Barras { visible: !m.cfg.letra; anchors.centerIn: parent; width: parent.width - 12; height: 200; cuantas: 22; tope: 200 }
                ListView { id: lt; anchors.fill: parent; visible: m.cfg.letra && m.versos.length > 0; model: m.versos; spacing: 10; currentIndex: m.verso; highlightRangeMode: ListView.ApplyRange; preferredHighlightBegin: height * 0.36; preferredHighlightEnd: height * 0.54; highlightMoveDuration: 380
                    delegate: N.Texto { required property var modelData; required property int index; readonly property bool es: index === m.verso; width: ListView.view.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; elide: Text.ElideNone; text: modelData.s; font.pixelSize: es ? 17 : 12; font.weight: es ? Font.Bold : Font.Medium; color: N.Tema.texto; opacity: es ? 1 : Math.max(0.12, 0.62 - Math.abs(index - m.verso) * 0.12) } }
                N.Texto { anchors.centerIn: parent; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; visible: m.cfg.letra && m.versos.length === 0; text: m.notaLetra; color: N.Tema.tenue } }
        }
        // compacto
        Item { width: parent.width; height: parent.height - 76; visible: m.cfg.compacta
            Barras { anchors { centerIn: parent; verticalCenterOffset: -18 } width: parent.width - 30; height: 300; cuantas: 34; tope: 300; opacity: 0.92 }
            Column { anchors { centerIn: parent; verticalCenterOffset: 6 } spacing: 8
                Disco { anchors.horizontalCenter: parent.horizontalCenter; lado: 262 }
                N.Texto { width: 420; height: 22; anchors.horizontalCenter: parent.horizontalCenter; horizontalAlignment: Text.AlignHCenter; text: m.titulo; font.family: N.Tema.serifa; font.pixelSize: 16; font.weight: Font.Bold }
                N.Texto { width: 420; anchors.horizontalCenter: parent.horizontalCenter; horizontalAlignment: Text.AlignHCenter; text: m.artista + (m.rep?.album ? "  ·  " + m.rep.album : ""); font.pixelSize: 11; color: N.Tema.tenue } } }
        Row { anchors.right: parent.right; spacing: 6
            N.Boton { visible: !m.cfg.compacta; width: le.implicitWidth + 20; height: 26; radio: 13; base: m.cfg.letra ? N.Tema.acento : Qt.alpha(N.Tema.texto, 0.08); ayuda: m.cfg.letra ? "Quitar la letra" : "Busca la letra en lrclib.net; solo se envían el título y el artista"; onPulsado: { m.cfg.letra = !m.cfg.letra; m.pedida = ""; m.versos = []; m.pedir() }
                Row { id: le; anchors.centerIn: parent; spacing: 5; N.Icono { nombre: "chat"; tam: 13; color: m.cfg.letra ? N.Tema.sobreAcento : N.Tema.gris } N.Texto { height: 13; text: "Letra"; font.pixelSize: 11; font.weight: Font.Bold; color: m.cfg.letra ? N.Tema.sobreAcento : N.Tema.texto } } }
            N.Boton { width: 26; height: 26; radio: 13; base: Qt.alpha(N.Tema.texto, 0.08); ayuda: m.cfg.compacta ? "Vista normal" : "Vista compacta"; onPulsado: m.cfg.compacta = !m.cfg.compacta; N.Icono { anchors.centerIn: parent; nombre: m.cfg.compacta ? "fullscreen_exit" : "fullscreen"; tam: 16; color: N.Tema.gris } } }
        Rectangle {
            anchors.bottom: parent.bottom; width: parent.width; height: 64; radius: 18; color: Qt.alpha(N.Tema.tarjeta, 0.72)
            RowLayout { anchors { fill: parent; leftMargin: 17; rightMargin: 14 } spacing: 8
                N.Texto { text: m.mmss(m.pos); font.pixelSize: 10; Layout.preferredWidth: 30 }
                Item { id: via; Layout.fillWidth: true; Layout.preferredHeight: 28; readonly property real v: m.largo > 0 ? Math.min(1, m.pos / m.largo) : 0
                    Rectangle { x: parent.width * via.v; anchors.verticalCenter: parent.verticalCenter; width: parent.width - x; height: 2; radius: 1; color: Qt.alpha(N.Tema.texto, 0.16) }
                    Shape { width: parent.width; height: 28; preferredRendererType: Shape.CurveRenderer
                        ShapePath { strokeWidth: 2.4; strokeColor: N.Tema.acento; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathSvg { path: { const w = Math.round(via.width * via.v), a = m.suena ? 3 : 0; let s = "M0 14", x = 0; while (x + 14 <= w) { s += `q3.5 ${-a * 1.7} 7 0t7 0`; x += 14 } return s + `L${Math.max(x, w)} 14` } } } }
                    Rectangle { x: parent.width * via.v - 1.5; anchors.verticalCenter: parent.verticalCenter; width: 3; height: 14; radius: 2; color: N.Tema.acento }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; enabled: m.largo > 0; onClicked: e => { const p = Math.round(m.largo * e.x / width); m.rep.position = p; m.pos = p } } }
                N.Texto { text: m.largo > 0 ? m.mmss(m.largo) : ""; font.pixelSize: 10; Layout.rightMargin: 6 }
                N.Boton { Layout.preferredWidth: 26; Layout.preferredHeight: 26; radio: 13; ayuda: "Mezclar"; onPulsado: m.rep.shuffle = m.rep.shuffle === Mpris.ShuffleStatus.On ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On; N.Icono { anchors.centerIn: parent; nombre: "shuffle"; tam: 15; color: m.rep?.shuffle === Mpris.ShuffleStatus.On ? N.Tema.acento : N.Tema.gris } }
                N.Boton { Layout.preferredWidth: 30; Layout.preferredHeight: 30; radio: 15; ayuda: "Anterior"; onPulsado: m.rep.Previous(); N.Icono { anchors.centerIn: parent; nombre: "skip_previous"; tam: 20 } }
                N.Boton { Layout.preferredWidth: 40; Layout.preferredHeight: 40; radio: 20; base: N.Tema.acento; ayuda: m.suena ? "Pausar" : "Reproducir"; onPulsado: m.rep.PlayPause(); N.Icono { anchors.centerIn: parent; nombre: m.suena ? "pause" : "play_arrow"; tam: 22; color: N.Tema.sobreAcento } }
                N.Boton { Layout.preferredWidth: 30; Layout.preferredHeight: 30; radio: 15; ayuda: "Siguiente"; onPulsado: m.rep.Next(); N.Icono { anchors.centerIn: parent; nombre: "skip_next"; tam: 20 } }
                N.Boton { Layout.preferredWidth: 26; Layout.preferredHeight: 26; radio: 13; ayuda: "Repetir"; onPulsado: m.rep.loopStatus = m.rep.loopStatus === Mpris.LoopStatus.None ? Mpris.LoopStatus.Playlist : m.rep.loopStatus === Mpris.LoopStatus.Playlist ? Mpris.LoopStatus.Track : Mpris.LoopStatus.None
                    N.Icono { anchors.centerIn: parent; nombre: m.rep?.loopStatus === Mpris.LoopStatus.Track ? "repeat_one" : "repeat"; tam: 15; color: (m.rep?.loopStatus ?? Mpris.LoopStatus.None) > Mpris.LoopStatus.None ? N.Tema.acento : N.Tema.gris } }
            }
        }
    }
    // ---------------- sin música
    Column {
        anchors.centerIn: parent; visible: !m.hay; spacing: 14; width: 420
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 104; height: 104; radius: 52; color: N.Tema.tarjeta; N.Icono { anchors.centerIn: parent; nombre: "headphones"; tam: 52; color: N.Tema.acento } }
        N.Texto { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: "¿Ponemos música?"; font.pixelSize: 18; font.weight: Font.Bold }
        N.Texto { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: "Lo que suene en el navegador o en Elisa aparecerá aquí, con su carátula y sus controles."; color: N.Tema.tenue }
        Row { anchors.horizontalCenter: parent.horizontalCenter; topPadding: 8; spacing: 10
            Repeater { model: [["library_music", "Mi música", "gtk-launch org.kde.elisa"], ["smart_display", "YouTube", "xdg-open https://www.youtube.com"]]
                N.Boton { required property var modelData; required property int index; width: 150; height: 44; radio: 14; base: index ? N.Tema.tarjeta : N.Tema.acento; ayuda: ""; Accessible.name: "Abrir " + modelData[1]; onPulsado: raiz.lanzar(modelData[2])
                    Row { anchors.centerIn: parent; spacing: 9; N.Icono { nombre: modelData[0]; tam: 20; color: index ? N.Tema.rojo : N.Tema.sobreAcento } N.Texto { height: 20; text: modelData[1]; font.pixelSize: 13; font.weight: Font.Bold; color: index ? N.Tema.texto : N.Tema.sobreAcento } } } } }
    }
}
