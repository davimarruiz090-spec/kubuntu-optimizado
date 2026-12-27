.pragma library
// Frases escritas para este escritorio
var F = ["Hoy también cuenta, aunque avances poquito.", "Descansar es parte del trabajo.", "Lo simple bien hecho siempre se nota.", "Cada experto empezó tocando todos los botones.", "Respira. Casi todo tiene arreglo.", "Un paso, y luego otro. Así se llega.",
    "Guarda tu trabajo y tu buen humor.", "La curiosidad es tu mejor herramienta.", "No compares tu inicio con la meta de otro.", "Hazlo con calma, pero hazlo.", "Equivocarse también es aprender dónde no es.", "Lo que cuidas, dura.",
    "Si algo se atasca, da una vuelta y vuelve.", "Una buena canción arregla media tarde.", "Pide ayuda: también es ser listo.", "Tu ritmo es el correcto.", "Haz sitio para lo que te gusta.", "Hoy es buen día para terminar algo pequeño.",
    "Las ideas llegan cuando las esperas ocupado.", "Menos ruido, más ganas.", "Jugar también es descansar la cabeza.", "Lo difícil de hoy será costumbre mañana.", "Empieza por lo que te da menos pereza.", "Nadie ve tus ensayos, solo tu función."]
function de(d) { const n = Math.floor((d - new Date(d.getFullYear(), 0, 0)) / 86400000); return F[n % F.length] }
