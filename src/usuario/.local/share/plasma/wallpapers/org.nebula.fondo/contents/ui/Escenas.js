.pragma library
// Fondos que saben moverse. Los que no están aquí (tus fotos, los de KDE) llevan solo motas de luz flotando.
// valle: a = [aurora, altura del horizonte, niebla, brillo del agua]
var lista = {
    "luna-roja": { efecto: "gato", luz: "#ff8a5c", brio: 0.46, mira: true },
    "reloj-de-oro": { efecto: "reloj", luz: "#ffcf7a", brio: 0.46, extra: "agujas" },
    "planeta": { efecto: "planeta", luz: "#bfe4ff", brio: 0.3, suelo: true },
    "valle-noche": { efecto: "valle", luz: "#ffd98a", bruma: "#3f7f9e", brio: 0.42, a: [1.0, 0.605, 0.30, 0.55] },
    "valle-atardecer": { efecto: "valle", luz: "#ffc982", bruma: "#f09a86", brio: 0.36, a: [0, 0.605, 0.34, 0.9] },
    "valle-amanecer": { efecto: "valle", luz: "#fff0d2", bruma: "#fbdcd6", brio: 0.26, a: [0, 0.605, 0.80, 0.6] },
    "valle-dia": { efecto: "valle", luz: "#ffffff", bruma: "#dcf0fb", brio: 0.20, a: [0, 0.605, 0.20, 0.7] }
}
// edad de la luna: 0 nueva, 0.5 llena
function luna(ms) { var d = (ms / 86400000 - 10962.7597) / 29.530588853; return d - Math.floor(d) }
