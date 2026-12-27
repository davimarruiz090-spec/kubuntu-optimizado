pragma Singleton
import QtQuick
import QtCore
// Clima de Open-Meteo (gratuito, sin cuenta). Solo se envían las coordenadas de la ciudad elegida.
Item {
    id: c
    readonly property string ciudad: cfg.ciudad
    property var datos: null
    property bool cargando: false
    property bool fallo: false
    readonly property bool listo: datos !== null
    readonly property var ahora: listo ? datos.current : null
    readonly property int temperatura: listo ? Math.round(ahora.temperature_2m) : 0
    readonly property string estado: listo ? texto(ahora.weather_code, ahora.is_day) : (fallo ? "Sin conexión" : "Cargando…")
    readonly property string tipo: listo ? icono(ahora.weather_code, ahora.is_day) : "nublado"
    Settings { id: cfg; location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nebula.conf"; category: "clima"; property string ciudad: "Madrid"; property string lat: "40.4168"; property string lon: "-3.7038"; property string copia: ""; property string hora: "0" }
    Component.onCompleted: { try { if (cfg.copia) datos = JSON.parse(cfg.copia) } catch (e) { datos = null } }
    function refrescar() { if (!cargando && Date.now() - Number(cfg.hora) > 900000) actualizar() }      // lo llama el panel al abrirse
    function pedir(url, listo_) {
        const x = new XMLHttpRequest(); x.onreadystatechange = () => { if (x.readyState !== XMLHttpRequest.DONE) return; let r = null; try { if (x.status === 200) r = JSON.parse(x.responseText) } catch (e) { r = null } listo_(r) }
        x.open("GET", url); x.send()
    }
    function actualizar() {
        cargando = true
        pedir("https://api.open-meteo.com/v1/forecast?latitude=" + cfg.lat + "&longitude=" + cfg.lon + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m&hourly=temperature_2m,weather_code,precipitation_probability,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_probability_max&timezone=auto&forecast_days=7", r => { c.cargando = false; if (r && r.current) { c.datos = r; c.fallo = false; cfg.copia = JSON.stringify(r); cfg.hora = String(Date.now()) } else c.fallo = true })
    }
    function buscar(nombre, listo_) { pedir("https://geocoding-api.open-meteo.com/v1/search?count=6&language=es&format=json&name=" + encodeURIComponent(nombre), r => { const p = Qt.locale().name.split("_")[1]; listo_(r && r.results ? r.results.sort((x, y) => (y.country_code === p) - (x.country_code === p)) : []) }) }
    function elegir(lugar) { cfg.ciudad = lugar.name; cfg.lat = String(lugar.latitude); cfg.lon = String(lugar.longitude); actualizar() }
    function texto(k, dia) {
        if (k === 0) return dia ? "Soleado" : "Despejado"
        if (k === 1) return "Casi despejado"; if (k === 2) return "Algo nublado"; if (k === 3) return "Nublado"
        if (k === 45 || k === 48) return "Niebla"; if (k >= 51 && k <= 57) return "Llovizna"
        if (k === 61 || k === 66) return "Lluvia ligera"; if (k === 63) return "Lluvia"; if (k === 65 || k === 67) return "Lluvia fuerte"
        if (k >= 71 && k <= 77) return "Nieve"; if (k === 80 || k === 81) return "Chubascos"; if (k === 82) return "Aguacero"
        if (k === 85 || k === 86) return "Nevadas"; if (k >= 95) return "Tormenta"; return "—"
    }
    function icono(k, dia) {
        const s = dia ? "" : "-noche"
        if (k === 0) return "despejado" + s; if (k === 1 || k === 2) return "parcial" + s; if (k === 3) return "nublado"
        if (k === 45 || k === 48) return "niebla"; if (k >= 51 && k <= 57) return "llovizna"; if ((k >= 71 && k <= 77) || k === 85 || k === 86) return "nieve"
        if (k >= 95) return "tormenta"; return "lluvia"
    }
    function horas(n) {   // próximas n horas
        if (!listo) return []; const h = datos.hourly, t = datos.current.time; let i = h.time.findIndex(x => x > t); if (i < 0) i = 0; const r = []
        for (let k = i; k < Math.min(h.time.length, i + n); ++k) r.push({ hora: h.time[k], temp: Math.round(h.temperature_2m[k]), tipo: icono(h.weather_code[k], h.is_day[k]), lluvia: h.precipitation_probability[k] ?? 0 }); return r
    }
    function dias() {
        if (!listo) return []; const d = datos.daily, N = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"], L = ["Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"], r = []
        for (let k = 0; k < d.time.length; ++k) { const f = new Date(d.time[k] + "T12:00"); r.push({ dia: k === 0 ? "Hoy" : N[f.getDay()], largo: k === 0 ? "Hoy" : (k === 1 ? "Mañana" : L[f.getDay()]), tipo: icono(d.weather_code[k], 1), estado: texto(d.weather_code[k], 1), max: Math.round(d.temperature_2m_max[k]), min: Math.round(d.temperature_2m_min[k]), lluvia: d.precipitation_probability_max[k] ?? 0 }) } return r
    }
}
