#!/usr/bin/env python3
"""Nébula: dibuja el puntero de cristal líquido y lo guarda como tema de cursores (formato Xcursor).
  puntero.py DESTINO              crea el tema completo
  puntero.py --muestra PNG [FONDO] hoja de muestra sobre blanco, claro, un fondo real y oscuro
Todo se dibuja en un lienzo de 32 unidades (tamaño nominal 24) a partir de distancias con signo: negativa = dentro."""
import math, os, struct, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor

TAM = (18, 24, 30, 36, 42, 48, 60, 72, 96)
BREEZE = '/usr/share/icons/breeze_cursors/cursors'
MELOCOTON, ROSA, LILA, CIELO = (255, 170, 120), (255, 140, 176), (178, 160, 255), (150, 205, 255)
CORAL, VERDE, AZUL, HUMO = (255, 84, 100), (64, 200, 130), (92, 150, 255), (70, 62, 100)

# ---------- formas
def seg(X, Y, a, b):
    px, py, dx, dy = X-a[0], Y-a[1], b[0]-a[0], b[1]-a[1]; L = dx*dx+dy*dy
    h = np.clip((px*dx+py*dy)/L, 0, 1) if L else 0
    return np.hypot(px-dx*h, py-dy*h)
def caps(a, b, r): return lambda X, Y: seg(X, Y, a, b)-r
def linea(P, r): return lambda X, Y: np.minimum.reduce([seg(X, Y, P[i], P[i+1]) for i in range(len(P)-1)])-r
def circ(c, r): return lambda X, Y: np.hypot(X-c[0], Y-c[1])-r
def aro(c, R, w): return lambda X, Y: np.abs(np.hypot(X-c[0], Y-c[1])-R)-w
def caja(c, w, h, r):
    def f(X, Y):
        qx, qy = np.abs(X-c[0])-w+r, np.abs(Y-c[1])-h+r
        return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0))+np.minimum(np.maximum(qx, qy), 0)-r
    return f
def poli(P, r):
    def f(X, Y):
        d = (X-P[0][0])**2+(Y-P[0][1])**2; s = np.ones(X.shape, np.float32)
        for i in range(len(P)):
            (ax, ay), (bx, by) = P[i], P[i-1]; ex, ey, wx, wy = bx-ax, by-ay, X-ax, Y-ay
            t = np.clip((wx*ex+wy*ey)/(ex*ex+ey*ey), 0, 1); d = np.minimum(d, (wx-ex*t)**2+(wy-ey*t)**2)
            a, b, c = Y >= ay, Y < by, ex*wy > ey*wx
            s = np.where((a & b & c) | (~a & ~b & ~c), -s, s)
        return s*np.sqrt(d)-r
    return f
def funde(k, *F):
    """unión suave: las piezas se juntan como gotas"""
    def f(X, Y):
        d = F[0](X, Y)
        for g in F[1:]:
            e = g(X, Y); h = np.clip(.5+.5*(e-d)/k, 0, 1); d = e*(1-h)+d*h-k*h*(1-h)
        return d
    return f
def gira(F, g, c=(16, 16)):
    s, k = math.sin(math.radians(g)), math.cos(math.radians(g))
    return lambda X, Y: F(c[0]+(X-c[0])*k+(Y-c[1])*s, c[1]-(X-c[0])*s+(Y-c[1])*k)
def mueve(F, x, y): return lambda X, Y: F(X-x, Y-y)
def espejo(F): return lambda X, Y: F(32-X, Y)

# ---------- cristal
def sua(a, b, v): t = np.clip((v-a)/(b-a), 0, 1); return t*t*(3-2*t)
def edt(m, R):
    """distancia exacta, en subpíxeles, de cada punto de la máscara hasta su borde (como mucho R)"""
    i = np.arange(m.shape[1], dtype=np.float32); iz = np.maximum.accumulate(np.where(m, -1e4, i), 1); de = np.minimum.accumulate(np.where(m, 1e4, i)[:, ::-1], 1)[:, ::-1]
    g = np.minimum(np.minimum(i-iz, de-i), R+1).astype(np.float32)**2; d = g.copy()
    for k in range(1, int(R)+2): np.minimum(d[k:], g[:-k]+k*k, out=d[k:]); np.minimum(d[:-k], g[k:]+k*k, out=d[:-k])
    return np.sqrt(d)
def difumina(a, r):
    for eje in (0, 1, 0, 1):
        c = np.cumsum(np.pad(a, [(r+1, r) if e == eje else (0, 0) for e in (0, 1)], mode='edge'), eje, dtype=np.float64); n = a.shape[eje]
        a = ((np.take(c, np.arange(n)+2*r+1, eje)-np.take(c, np.arange(n), eje))/(2*r+1)).astype(np.float32)
    return a
class Lienzo:
    def __init__(s, n):
        s.n, s.k = n, max(4, round(480/n)); g = n*s.k; e = (np.arange(g, dtype=np.float32)+.5)*32/g; s.X, s.Y = np.meshgrid(e, e); s.P = np.zeros((g, g, 3), np.float32); s.A = np.zeros((g, g), np.float32); s.px = 32/n; s.u = g/32
    def copia(s): o = object.__new__(Lienzo); o.__dict__.update(s.__dict__); o.P, o.A = s.P.copy(), s.A.copy(); return o
    def pon(s, rgb, a):
        a = np.clip(a, 0, 1).astype(np.float32)[..., None]; c = np.asarray(rgb, np.float32)/255; s.P = c*a+s.P*(1-a); s.A = a[..., 0]+s.A*(1-a[..., 0])
    def plano(s, F, rgb, a=1.): s.pon(rgb, (F(s.X, s.Y) < 0)*a)
    def cristal(s, F, tinte=None, cuerpo=.20, sombra=1., liquido=0., hueco=False):
        """liquido: radio con que se redondean también los rincones hacia dentro"""
        u, fino = s.u, max(.92, s.px); m = F(s.X, s.Y) < liquido
        if liquido: m = edt(m, liquido*u+1) > liquido*u
        t = np.where(m, edt(m, 4.2*u)-.5, 0)/u; f = np.where(m, 0, edt(~m, 4.2*u)-.5)/u; d = f-t                         # t: hondura dentro; f: distancia fuera
        gy, gx = np.gradient(difumina(d, max(1, round(.22*u))), 1/u); luz = np.clip(-(gx*.60+gy*.80), -1, 1)                  # 1 cara arriba-izquierda, -1 abajo-derecha
        dx, dy = round(.35*u), round(1.25*u); ds = np.pad(d, ((dy, 0), (dx, 0)), mode='edge')[:d.shape[0], :d.shape[1]]
        s.pon((16, 8, 36), .50*sombra*sua(2.9, -.9, ds)*(1 if hueco else ~m))                                                 # sombra, solo por fuera
        s.pon((30, 18, 56), .66*(~m)*sua(.92*fino, .10, f))                                                                   # contorno: se distingue sobre blanco
        q = 1-np.clip(t/3.2, 0, 1); v = np.clip((s.X*.42+s.Y*.58-6)/19, 0, 1)[..., None]
        if tinte is None: col = np.array((255, 255, 255))*(1-v)+np.array((206, 190, 246))*v; al = cuerpo+.26*q*q+.10*v[..., 0]
        else: c = np.array(tinte, np.float32); col = (c*.74+255*.26)*(1-v)+c*.90*v; al = .74+.16*q
        a = (np.clip(al, 0, 1)*m).astype(np.float32)[..., None]; s.P = (col/255).astype(np.float32)*a+s.P*(1-a); s.A = a[..., 0]+s.A*(1-a[..., 0])
        b = np.exp(-((t-(1.15*fino+.95))/.80)**2)*m; k = 1. if tinte is None else .45                                          # franja donde el cristal descompone la luz
        s.pon((150, 214, 255), .62*k*b*np.clip(luz, 0, 1)**1.2); s.pon((255, 158, 128), .66*k*b*np.clip(-luz, 0, 1)**1.2); s.pon((190, 156, 255), .40*k*b*(1-np.abs(luz))**1.5)
        s.pon((58, 38, 112), .30*m*np.exp(-((t-1.28*fino)/(.36*fino))**2))                                                    # pliegue bajo el filo
        s.pon((255, 255, 255), m*np.exp(-((t-.48*fino)/(.44*fino))**2)*(.66+.34*np.abs(luz)))                                  # filo brillante
        s.pon((255, 255, 255), .92*m*np.exp(-((t-(1.2*fino+1.15))/.50)**2)*np.clip((luz-.62)/.30, 0, 1))                       # reflejo de la luz
    def imagen(s):
        n, k = s.n, s.k; f = np.dstack((s.P, s.A)).reshape(n, k, n, k, 4).mean((1, 3)); return np.clip(f, 0, 1)

# ---------- piezas
def flecha(hx=4., hy=4., g=36., r=2.35):
    k, s = math.cos(math.radians(g)), math.sin(math.radians(g)); ox, oy = hx+r*s, hy+r*k
    return poli([(ox+x*k+y*s, oy-x*s+y*k) for x, y in ((0, 0), (6.9, 16.4), (0, 12.9), (-6.9, 16.4))], r)
def punta(x, y, g, t=4.4, r=1.25):
    """cabeza de flecha con la punta en (x,y); g: 0 arriba, 90 derecha"""
    a = math.radians(g); ux, uy = math.sin(a), -math.cos(a); vx, vy = -uy, ux; px, py = x-ux*r, y-uy*r; b = t*.98
    return poli([(px, py), (px-ux*b+vx*t, py-uy*b+vy*t), (px-ux*b-vx*t, py-uy*b-vy*t)], r)
C = (16, 15.5)
def doble(g):
    a = math.radians(g); ux, uy = math.sin(a), -math.cos(a); p = lambda k: (C[0]+ux*k, C[1]+uy*k)
    return funde(1.5, punta(*p(11.6), g), punta(*p(-11.6), g+180), caps(p(7), p(-7), 1.45))
def abanico(): return funde(1.4, *[punta(16+12*math.sin(math.radians(g)), 15.5-12*math.cos(math.radians(g)), g, 3.7, 1.2) for g in (0, 90, 180, 270)], caps((16, 7.5), (16, 23.5), 1.35), caps((8, 15.5), (24, 15.5), 1.35))
def separa(g): return funde(1.1, gira(funde(1.3, punta(27.6, 15.5, 90, 3.8, 1.2), caps((20.8, 15.5), (24.4, 15.5), 1.25)), g, C), gira(funde(1.3, punta(4.4, 15.5, 270, 3.8, 1.2), caps((11.2, 15.5), (7.6, 15.5), 1.25)), g, C)), gira(caps((16, 8.2), (16, 22.8), 1.45), g, C)
def borde(g): return gira(caps((8.4, 5.7), (23.6, 5.7), 1.6), g, C), gira(funde(1.3, punta(16, 10.2, 0, 4.1, 1.2), caps((16, 14), (16, 23.6), 1.4)), g, C)
def esquina(g): return gira(linea([(5.8, 16.6), (5.8, 5.8), (16.6, 5.8)], 1.6), g, (16, 16)), gira(funde(1.3, punta(10.4, 10.4, 315, 4.1, 1.2), caps((13.4, 13.4), (21.6, 21.6), 1.4)), g, (16, 16))
def simple(g): return gira(funde(1.5, punta(16, 4.2, 0, 5.4, 1.5), caps((16, 10), (16, 25.4), 1.8)), g, C)
MANO = funde(.75, caps((12.7, 7.05), (12.7, 19), 2.25), caps((17.1, 13.5), (17.1, 19), 1.95), caps((21.1, 14.3), (21.1, 20), 1.9), caps((24.8, 15.9), (24.8, 21), 1.75), caja((18.5, 21.8), 8.0, 4.9, 4.2), caja((18.8, 25.1), 5.7, 3.5, 3.1), caps((7.9, 18.2), (12.6, 24.0), 2.15))
ABIERTA = funde(.75, caps((10.2, 9.4), (11.8, 18), 1.9), caps((14.9, 6.9), (15.2, 18), 1.95), caps((19.5, 7.8), (19.1, 18), 1.9), caps((23.8, 11.0), (22.6, 19), 1.72), caja((17.0, 21.0), 7.3, 5.4, 4.6), caps((6.7, 16.9), (12.0, 23.0), 2.0))
CERRADA = funde(.75, caps((10.7, 13.5), (10.9, 18), 2.0), caps((14.9, 12.3), (14.9, 18), 2.0), caps((19.1, 12.6), (19.1, 18), 1.97), caps((23.0, 14.1), (23.0, 18.5), 1.8), caja((16.8, 19.8), 7.8, 5.6, 4.8), caps((8.2, 18.4), (11.6, 21.6), 2.05))
IBEAM = funde(.9, caps((16, 6.2), (16, 24.8), 1.12), caps((12.9, 6.0), (19.1, 6.0), 1.02), caps((12.9, 25.0), (19.1, 25.0), 1.02))
B = (23.6, 23.0)   # centro de la insignia que acompaña a la flecha
def dedos(L, P): [(L.plano(caps(a, b, .30), (52, 34, 92), .34), L.plano(mueve(caps(a, b, .24), .5, 0), (255, 255, 255), .38)) for a, b in P]
def signo(L, P, r=.95): [L.plano(linea(p, r) if len(p) > 1 else circ(p[0], r*1.15), (255, 255, 255), .98) for p in P]
def giro(L, c, R, w, f):
    """estela que da vueltas sobre un aro de cristal ya dibujado (f de 0 a 1)"""
    ang = (np.arctan2(L.X-c[0], -(L.Y-c[1]))/(2*math.pi)-f) % 1; est = np.clip((ang-.30)/.70, 0, 1)**1.7; den = aro(c, R, w*.80)(L.X, L.Y) < 0
    t = est[..., None]; col = np.array(LILA)*(1-t)+np.array(MELOCOTON)*t; a = (.97*est*den).astype(np.float32)
    L.P = (col/255)*a[..., None]+L.P*(1-a[..., None]); L.A = a+L.A*(1-a); g = 2*math.pi*f
    L.plano(circ((c[0]+R*math.sin(g), c[1]-R*math.cos(g)), w*.80), MELOCOTON, .97); L.plano(circ((c[0]+R*math.sin(g)-w*.18, c[1]-R*math.cos(g)-w*.22), w*.34), (255, 255, 255), .9)
def con_insignia(tinte, trazos, r=.95):
    def f(L): L.cristal(flecha(), liquido=1.5); L.cristal(circ(B, 5.7), tinte, hueco=True); signo(L, trazos, r)
    return f
def uno(F, **k): return lambda L: L.cristal(F, **k)
def varios(Fs, **k): return lambda L: [L.cristal(F, **k) for F in Fs]
def lupa(mas):
    def f(L):
        L.cristal(caps((20.6, 20.6), (26.2, 26.2), 2.0)); L.cristal(circ((13.6, 13.6), 9.3), cuerpo=.20)
        for P in [[(9.8, 13.6), (17.4, 13.6)]]+([[(13.6, 9.8), (13.6, 17.4)]] if mas else []): L.plano(linea(P, 1.75), (40, 26, 74), .50); L.plano(linea(P, 1.05), (255, 255, 255), 1)
    return f
def lapiz(L):
    L.cristal(poli([(4.9, 27.1), (7.4, 20.2), (11.8, 24.6)], 1.1), MELOCOTON); L.cristal(caps((11.0, 21.0), (22.6, 9.4), 3.25)); L.cristal(caps((23.3, 8.7), (24.4, 7.6), 3.25), ROSA)
def gotero(L):
    L.cristal(funde(1.2, caps((17.6, 14.4), (9.0, 23.0), 2.1), caps((7.4, 24.6), (4.9, 27.1), 1.05))); L.cristal(caps((16.0, 10.6), (21.4, 16.0), 1.55), LILA); L.cristal(funde(1.5, circ((23.8, 8.2), 3.9), caps((20, 12), (22, 10), 2.0)))
PROHIB = funde(.8, aro(C, 8.8, 1.85), caps((9.9, 9.4), (22.1, 21.6), 1.65))
EQUIS = funde(1.6, caps((9, 8.5), (23, 22.5), 2.3), caps((23, 8.5), (9, 22.5), 2.3))
INTERR = [[(21.5, 21.4), (21.8, 20.4), (22.7, 19.8), (23.7, 19.7), (24.8, 20.1), (25.4, 21.0), (25.1, 22.1), (24.2, 22.9), (23.6, 23.6), (23.6, 24.2)], [(23.6, 26.3)]]
CRUZ = funde(.6, *[caps(a, b, 1.05) for a, b in (((16, 4), (16, 12.4)), ((16, 19.6), (16, 28)), ((4, 16), (12.4, 16)), ((19.6, 16), (28, 16)))])
N = 24   # cuadros de las animaciones
D = {  # nombre: (dibujo, punto activo x, y, cuadros)
 'default': (uno(flecha(), liquido=1.5), 4, 4), 'right_ptr': (uno(espejo(flecha()), liquido=1.5), 28, 4), 'center_ptr': (uno(flecha(16, 4, 0), liquido=1.5), 16, 4),
 'pointer': (lambda L: (L.cristal(MANO), dedos(L, [((14.95, 17.2), (14.95, 20.0)), ((19.1, 17.4), (19.1, 20.4)), ((23.0, 18.4), (23.0, 21.0))])), 12.7, 4.8),
 'openhand': (lambda L: (L.cristal(ABIERTA), dedos(L, [((13.5, 16.4), (13.8, 19.4)), ((17.2, 16.4), (17.2, 19.4)), ((20.9, 17.0), (20.6, 19.8))])), 16, 16),
 'dnd-move': (lambda L: (L.cristal(CERRADA), dedos(L, [((13.0, 14.8), (13.0, 18.4)), ((17.1, 14.6), (17.1, 18.4)), ((21.0, 15.4), (21.0, 18.8))])), 16, 16),
 'text': (uno(IBEAM, cuerpo=.86), 16, 15.5), 'vertical-text': (uno(gira(IBEAM, 90, C), cuerpo=.86), 16, 15.5),
 'crosshair': (lambda L: (L.cristal(CRUZ, cuerpo=.88), L.cristal(circ((16, 16), 1.3), CORAL)), 16, 16),
 'cell': (uno(funde(1.8, caps((16, 7.5), (16, 24.5), 2.7), caps((7.5, 16), (24.5, 16), 2.7))), 16, 16),
 'size_ver': (uno(doble(0)), 16, 15.5), 'size_hor': (uno(doble(90)), 16, 15.5), 'size_fdiag': (uno(doble(315)), 16, 15.5), 'size_bdiag': (uno(doble(45)), 16, 15.5),
 'col-resize': (varios(separa(0)), 16, 15.5), 'row-resize': (varios(separa(90)), 16, 15.5), 'fleur': (uno(abanico()), 16, 15.5), 'all-scroll': (uno(abanico()), 16, 15.5),
 'top_side': (varios(borde(0)), 16, 4.3), 'right_side': (varios(borde(90)), 27.2, 15.5), 'bottom_side': (varios(borde(180)), 16, 26.7), 'left_side': (varios(borde(270)), 4.8, 15.5),
 'top_left_corner': (varios(esquina(0)), 4.4, 4.4), 'top_right_corner': (varios(esquina(90)), 27.6, 4.4), 'bottom_right_corner': (varios(esquina(180)), 27.6, 27.6), 'bottom_left_corner': (varios(esquina(270)), 4.4, 27.6),
 'up-arrow': (uno(simple(0)), 16, 4.3), 'right-arrow': (uno(simple(90)), 27.2, 15.5), 'down-arrow': (uno(simple(180)), 16, 26.7), 'left-arrow': (uno(simple(270)), 4.8, 15.5),
 'not-allowed': (uno(PROHIB, tinte=CORAL), 16, 15.5), 'dnd-no-drop': (uno(PROHIB, tinte=CORAL), 16, 15.5),
 'no-drop': (con_insignia(CORAL, [[(21.2, 20.6), (26.0, 25.4)]], 1.05), 4, 4), 'copy': (con_insignia(VERDE, [[(23.6, 20.2), (23.6, 25.8)], [(20.8, 23), (26.4, 23)]], 1.0), 4, 4),
 'alias': (con_insignia(AZUL, [[(21.2, 25.4), (25.7, 20.9)], [(22.3, 20.7), (25.9, 20.7), (25.9, 24.3)]], .9), 4, 4), 'context-menu': (con_insignia(HUMO, [[(21.3, 20.8), (25.9, 20.8)], [(21.3, 23), (25.9, 23)], [(21.3, 25.2), (25.9, 25.2)]], .62), 4, 4),
 'help': (con_insignia((140, 116, 246), INTERR, .85), 4, 4),
 'progress': (lambda L: (L.cristal(flecha(), liquido=1.5), L.cristal(aro(B, 4.7, 1.55), cuerpo=.45)), 4, 4, lambda L, f: giro(L, B, 4.7, 1.55, f)), 'wait': (uno(aro(C, 8.8, 2.3), cuerpo=.34), 16, 15.5, lambda L, f: giro(L, C, 8.8, 2.3, f)),
 'zoom-in': (lupa(True), 13.6, 13.6), 'zoom-out': (lupa(False), 13.6, 13.6), 'pencil': (lapiz, 4.2, 27.8), 'draft': (lapiz, 4.2, 27.8), 'color-picker': (gotero, 4.2, 27.8),
 'pirate': (uno(EQUIS, tinte=CORAL), 16, 15.5), 'x-cursor': (uno(EQUIS), 16, 15.5), 'wayland-cursor': (uno(circ((16, 16), 8.5)), 16, 16)}

def cuadros(nom, tam):
    """imágenes de un puntero a un tamaño: una, o N si se mueve"""
    L = Lienzo(round(32*tam/24)); base, _, _, *mov = D[nom]; base(L)
    if not mov: return [L.imagen()]
    r = []
    for k in range(N): o = L.copia(); mov[0](o, k/N); r.append(o.imagen())
    return r
def dibuja(nom, tam): return cuadros(nom, tam)[0] if len(D[nom]) == 3 else cuadros(nom, tam)[4]
def archivo(a):
    nom, dst = a; hx, hy = D[nom][1:3]; trozos = []
    for t in TAM:
        for im in cuadros(nom, t):
            n = im.shape[0]; e = n/32; im = np.round(im*255).astype(np.uint8); trozos.append((t, struct.pack('<9I', 36, 0xfffd0002, t, 1, n, n, min(n-1, int(hx*e)), min(n-1, int(hy*e)), 42 if len(D[nom]) > 3 else 0)+im[..., [2, 1, 0, 3]].tobytes()))
    pos = 16+12*len(trozos); toc = b''; cuerpo = b''
    for t, b in trozos: toc += struct.pack('<3I', 0xfffd0002, t, pos+len(cuerpo)); cuerpo += b
    open(f'{dst}/{nom}', 'wb').write(b'Xcur'+struct.pack('<3I', 16, 0x10000, len(trozos))+toc+cuerpo); return nom
def tema(dst):
    cur = dst+'/cursors'; os.makedirs(cur, exist_ok=True)
    with ProcessPoolExecutor(3) as p: hechos = set(p.map(archivo, [(n, cur) for n in D]))
    propio = {'size-bdiag': 'size_bdiag', 'size-fdiag': 'size_fdiag', 'size-hor': 'size_hor', 'size-ver': 'size_ver', 'left_ptr': 'default', 'arrow': 'default'}; falta = []
    for n in sorted(os.listdir(BREEZE)):      # mismos nombres alternativos que el tema de KDE, para que ninguna app se quede sin dibujo
        if n in hechos: continue
        o = propio.get(n) or os.path.basename(os.path.realpath(f'{BREEZE}/{n}'))
        if o not in hechos: falta.append(n); continue
        if os.path.lexists(f'{cur}/{n}'): os.remove(f'{cur}/{n}')
        os.symlink(o, f'{cur}/{n}')
    open(dst+'/index.theme', 'w').write('[Icon Theme]\nName=Nébula Cristal\nComment=Puntero redondeado de cristal líquido\nExample=default\nInherits=breeze_cursors\n')
    print(len(hechos), 'dibujos,', len(os.listdir(cur)), 'nombres; sin cubrir:', falta or 'ninguno')
def muestra(png, fondo=None):
    from PIL import Image
    G = {n: dibuja(n, 30) for n in D}; Z = {n: dibuja(n, 144) for n in ('default', 'pointer', 'openhand')}; M = {n: dibuja(n, 72) for n in ('wait', 'progress', 'zoom-in', 'dnd-move', 'size_fdiag', 'not-allowed', 'text', 'help', 'copy')}
    W, H = 1600, 1060; hoja = Image.new('RGB', (W, H), (255, 255, 255)); hoja.paste((236, 200, 190), (400, 0, 800, H)); hoja.paste((22, 17, 34), (1200, 0, 1600, H))
    if fondo: hoja.paste(Image.open(fondo).convert('RGB').crop((900, 380, 1300, 380+H)), (800, 0))
    o = np.asarray(hoja).astype(np.float32)/255
    def pega(im, x, y): z = o[y:y+im.shape[0], x:x+im.shape[1]]; im = im[:z.shape[0], :z.shape[1]]; o[y:y+im.shape[0], x:x+im.shape[1]] = im[..., :3]+z*(1-im[..., 3:])
    for i in range(4):
        x = i*400; pega(np.kron(Z['default'][:170, :160], np.ones((1, 1, 1))), x+5, 0); pega(Z['pointer'], x+130, 0); pega(Z['openhand'], x+250, 0)
        for k, n in enumerate(D): pega(G[n], x+18+(k % 8)*47, 200+(k//8)*46)
        for k, n in enumerate(('default', 'pointer')): pega(np.kron(G[n], np.ones((5, 5, 1))), x+k*195, 480)
        for k, n in enumerate(M): pega(M[n], x+20+(k % 4)*95, 690+(k//4)*110)
    Image.fromarray(np.round(np.clip(o, 0, 1)*255).astype(np.uint8)).save(png)
if __name__ == '__main__':
    if len(sys.argv) in (3, 4) and sys.argv[1] == '--muestra': muestra(*sys.argv[2:])
    elif len(sys.argv) == 2 and not sys.argv[1].startswith('-'): tema(os.path.abspath(sys.argv[1]))
    else: print(__doc__)
