"""El ritmo de la animación, en un solo sitio. Lo usan el vídeo de muestra, el arranque (Plymouth) y la entrada (KSplash)."""
APARECE, QUIETA = .70, .55                 # la K aparece en el centro y se queda un momento
MUEVE = 1.30                               # se desliza hacia la izquierda
EMPIEZA = APARECE + QUIETA + .55           # cuándo empieza a salir la «u», con la K todavía en camino
PASO, SALE = .15, .85                     # cada letra sale un poco después que la anterior y tarda esto
FIN = EMPIEZA + PASO*5 + SALE              # palabra completa
OLA, CADA, FONDO = 1.9, 3.1, .50           # después: una sombra suave recorre la palabra mientras termina de cargar
def frena(x): x = max(0., min(1., x)); y = 1 - x; return 1 - y*y*y*y                  # sale rápido y frena suave
def vaiven(x): x = max(0., min(1., x)); return 8*x*x*x*x if x < .5 else 1 - 8*(1-x)*(1-x)*(1-x)*(1-x)
def campana(u): u = 1 - (u/1.7)*(u/1.7); return u*u if u > 0 else 0.
def estado(t):
    """(opacidad de la K, avance de la K 0-1, [cuánto asoma cada letra 0-1], [brillo de las 7 letras])"""
    k = frena(t/APARECE); m = vaiven((t - APARECE - QUIETA)/MUEVE); s = [1.] + [frena((t - EMPIEZA - PASO*i)/SALE) for i in range(6)]
    u = t - FIN - .5; b = [1.]*7
    if u > 0: f = (u % CADA)/OLA*10.4 - 2.; b = [1 - FONDO*campana(f - i) for i in range(7)]
    return k, m, s, b
