#!/usr/bin/env python3
"""Luna roja: un gato sentado en un torii delante de una luna enorme. Dibujo original hecho por código.
uso: gato.py SALIDA.png [K]   (guarda también SALIDA.capas.png: rojo cielo visible, verde luces, azul lo que se mece)"""
from base import *
SAL = sys.argv[1]; K = float(sys.argv[2]) if len(sys.argv) > 2 else 1.5
W, H = int(1920*K), int(1080*K); yy, xx = (a/K for a in np.mgrid[0:H, 0:W].astype(f4)); R = Ruido(7); MX, MY, MR = 960., 428., 306.
r = np.hypot(xx-MX, yy-MY)
# ---------- cielo
P = [(0, '#050409'), (.28, '#0b060c'), (.50, '#1a0a12'), (.66, '#331019'), (.80, '#47171e'), (1, '#14070b')]; C = np.stack([np.interp(yy/1080, [p[0] for p in P], [hx(p[1])[c] for p in P]) for c in range(3)], -1).astype(f4)
w1 = R.fbm(xx/420, yy/170, 4); nub = R.fbm(xx/330 + w1*.9, yy/62 + w1*.5, 5); lz = np.exp(-r/430); C += (ss(-.05, .55, nub)*(.030 + .24*lz))[..., None]*hx('#c8414a'); C *= (1 - .42*ss(.0, .5, -nub)*ss(1, .2, yy/760))[..., None]
est = np.zeros((H, W), f4); g = np.random.default_rng(3)
for i in range(420): x, y = g.random()*W, (g.random()**1.3)*H*.50; est[int(y), int(x)] += g.random()**4*2.6 + .25
C += (est + desenfoque(est, 1.1*K)*2.2)[..., None]*np.array([1, .82, .78], f4)*ss(1.05, 1.5, r/MR)[..., None]
C += (np.exp(-np.maximum(r-MR, 0)/46)*.46 + np.exp(-np.maximum(r-MR, 0)/210)*.25)[..., None]*hx('#ff4a43')*(r > MR-3)[..., None]
# ---------- luna
nx, ny = (xx-MX)/MR, (yy-MY)/MR; bor = ss(MR+1.0, MR-1.0, r + 1.6*R.pn(xx/9, yy/9)); mar = R.fbm(nx*1.35+3.1, ny*1.35+1.2, 5); mar2 = R.fbm(nx*4.6+9, ny*4.6, 4); L = mez(hx('#ff9a78'), hx('#e5383f'), ss(-.9, 1.05, nx*.55 + ny*.85)); L = mez(L, hx('#a81f33'), ss(-.02, .46, mar + .34*mar2)*.62); L = mez(L, hx('#ffb995'), ss(.12, .60, -mar + .30*mar2)*.60); L *= (1 + .10*R.fbm(nx*15, ny*15, 4))[..., None]
cr = np.zeros((H, W), f4)
for i in range(60):
    a, d = g.random()*6.283, math.sqrt(g.random())*.93; q = (.008 + .040*g.random()**3.0)*MR; cx, cy = MX + math.cos(a)*d*MR, MY + math.sin(a)*d*MR; x0, x1, y0, y1 = (int(max(0, v)) for v in ((cx-q*2)*K, (cx+q*2)*K, (cy-q*2)*K, (cy+q*2)*K)); u, v = xx[y0:y1, x0:x1]-cx, yy[y0:y1, x0:x1]-cy; e = np.hypot(u, v)/q; som = (u*.5 + v*.86)/q; cr[y0:y1, x0:x1] += np.where(e < 1, som*.30*e, 0) + np.exp(-((e-1.02)/.17)**2)*(.05 - .15*som)
L = L*(1 + .55*np.clip(cr, -.4, .4))[..., None]; L *= (1.06 - .38*np.clip(np.hypot(nx, ny), 0, 1)**5)[..., None]; L += (np.exp(-np.maximum(MR-r, 0)/16)*.16)[..., None]*hx('#ffb09a'); C = mez(C, L, bor)
CIELO = np.ones((H, W), f4)
# ---------- montañas con neblina
def cerro(y0, amp, esc, sem, col, neb, k_neb):
    global C, CIELO
    q = Ruido(sem); x = np.arange(W, dtype=f4)/K; h = y0 - amp*(np.abs(q.fbm(x/esc, 0*x+.5, 6, .52))*1.7 + .55*q.fbm(x/(esc*2.2)+7, 0*x+2.5, 2)) + 3.2*q.fbm(x/16, 0*x+4.4, 3); a = ss(-.7, .7, yy - h[None, :]); d = (yy - h[None, :])/170
    tono = mez(hx(col), hx(neb), np.clip(d, 0, 1)**.8*k_neb); tono = tono*(1 + .16*q.fbm(xx/70, yy/38, 4))[..., None]; bri = np.exp(-np.abs(yy-h[None, :])/2.2)*.34*np.exp(-np.abs(xx-MX)/420); C = mez(C, tono + bri[..., None]*hx('#ff6a58'), a); CIELO *= 1-a
cerro(716, 150, 350, 21, '#3a111a', '#5b2026', .85); cerro(776, 120, 260, 33, '#220a11', '#4a181f', .85)
def niebla(y, al, k, s): 
    global C
    n = np.exp(-((yy-y)/al)**2)*np.clip(.55 + 1.3*R.fbm(xx/310+s, yy/46+s, 4), 0, 1)*k; C = mez(C, hx('#6b272b'), np.clip(n, 0, .9))
niebla(770, 40, .75, 3)
# ---------- pagoda y pinos lejanos
c = Lienzo(K); p = c.p; tinta = qc('#14070b'); p.setBrush(tinta)
def tejado(x, y, w, h, vu=.30): t = QPainterPath(QPointF(x-w, y)); t.quadTo(QPointF(x-w*.62, y-h*vu), QPointF(x-w*.36, y-h)); t.lineTo(QPointF(x+w*.36, y-h)); t.quadTo(QPointF(x+w*.62, y-h*vu), QPointF(x+w, y)); t.quadTo(QPointF(x, y-h*.24), QPointF(x-w, y)); p.drawPath(t)
def pagoda(x, y, e):
    for i in range(5): a = 1 - i*.125; yb = y - i*43*e; p.setBrush(tinta); p.drawRect(QRectF(x-26*a*e, yb-34*e, 52*a*e, 36*e)); [(p.setBrush(qc('#ff9d57', .85)), p.drawRect(QRectF(x+k*e*a-3.2*e, yb-22*e, 6.4*e, 12*e))) for k in (-13, 0, 13)]; p.setBrush(tinta); tejado(x, yb-29*e, 58*a*e, 25*e)
    y -= 5*43*e + 6*e; p.drawRect(QRectF(x-1.7*e, y-54*e, 3.4*e, 66*e)); [p.drawEllipse(QPointF(x, y-10*e-k*8*e), (6.6-k*.7)*e, 1.9*e) for k in range(5)]; p.drawEllipse(QPointF(x, y-56*e), 3*e, 4.4*e)
pagoda(322, 822, 1.05); G = np.random.default_rng(12)
def pino(x, y, h, col='#1a0910'):
    p.setBrush(qc(col)); p.drawRect(QRectF(x-h*.018, y-h*.2, h*.036, h*.24)); n = 11
    for i in range(n): t = (i+1)/n; yb = y - h*(1-t)*.93 - h*.07; w = h*.235*t**.85*G.uniform(.85, 1.15); pts = [(x, yb-h*.13, 1)] + [(x+w*f*G.uniform(.92, 1.06), yb + h*(.030 if j % 2 else -.006), 1) for j, f in enumerate((.45, .62, .78, 1.0, .55))] + [(x-w*f*G.uniform(.92, 1.06), yb + h*(.030 if j % 2 else -.006), 1) for j, f in enumerate((.55, 1.0, .78, .62, .45))]; p.drawPath(camino(pts))
for x in np.linspace(-20, 1940, 46): d = abs(x-960)/960; pino(x + G.uniform(-18, 18), 868 + G.uniform(-6, 26) - 30*d, (60 + 120*d**1.4)*G.uniform(.7, 1.2), '#16070c')
capa = c.fin(); C = sobre(C, capa); CIELO *= 1-capa[..., 3]; niebla(858, 38, .55, 11)
# ---------- terreno y escalera
c = Lienzo(K); p = c.p; p.setBrush(qc('#12070c')); p.drawPath(camino([(-60, 900, 1), (180, 884), (420, 905), (620, 918), (960, 922), (1300, 918), (1500, 903), (1740, 882), (1980, 898, 1), (1980, 1140, 1), (-60, 1140, 1)]))
N = 10; ys = [922 + (1112-922)*(i/N)**1.32 for i in range(N+1)]; an = lambda y: 268 + (y-922)*1.62
for i in range(N):
    a, b = ys[i], ys[i+1]; m = a + (b-a)*.40
    for y0, y1, c0, c1 in ((a, m, '#2a1215', '#331619'), (m, b, '#130709', '#0a0406')): g_ = QLinearGradient(0, y0, 0, y1); g_.setColorAt(0, qc(c0)); g_.setColorAt(1, qc(c1)); p.setBrush(QBrush(g_)); p.drawPolygon(QPolygonF([QPointF(960-an(y0), y0), QPointF(960+an(y0), y0), QPointF(960+an(y1), y1), QPointF(960-an(y1), y1)]))
    g_ = QLinearGradient(960-an(m), 0, 960+an(m), 0); [g_.setColorAt(u, qc('#d9704f', w)) for u, w in ((0, .60), (.28, .16), (.5, .07), (.72, .16), (1, .60))]; p.setBrush(QBrush(g_)); p.drawRect(QRectF(960-an(m), m-.7, 2*an(m), 1.4))
for s in (-1, 1): p.setBrush(qc('#1a0a0f')); p.drawPolygon(QPolygonF([QPointF(960+s*(an(y)+o), y) for y, o in ((916, -4), (916, 26), (1120, 74), (1120, -6))])); p.setBrush(qc('#7a2f2c', .35)); p.drawPolygon(QPolygonF([QPointF(960+s*(an(y)+o), y) for y, o in ((916, -4), (916, 0), (1120, 4), (1120, -6))]))
capa = c.fin(); gra = 1 + .20*R.fbm(xx/7, yy/4, 3) + .16*R.fbm(xx/60, yy/18, 3); capa[..., :3] *= gra[..., None]; C = sobre(C, capa); CIELO *= 1-capa[..., 3]
# ---------- torii
c = Lienzo(K); p = c.p
def pal(g0): q = QLinearGradient(0, 560, 0, 930); [q.setColorAt(a, qc(b)) for a, b in g0]; return QBrush(q)
viga = pal([(0, '#1c0a0f'), (.30, '#2c0d12'), (1, '#7b211f')]); BY = 566
for s in (-1, 1):
    X = lambda x: 960 + s*x
    p.setBrush(viga); p.drawPolygon(QPolygonF([QPointF(X(252), 590), QPointF(X(288), 590), QPointF(X(316), 936), QPointF(X(270), 936)])); g_ = QLinearGradient(X(252), 0, X(312), 0); g_.setColorAt(0, qc('#ff8a5a', .20)); g_.setColorAt(.35, qc('#000000', 0)); g_.setColorAt(1, qc('#000000', .45)); p.setBrush(QBrush(g_)); p.drawPolygon(QPolygonF([QPointF(X(252), 590), QPointF(X(288), 590), QPointF(X(316), 936), QPointF(X(270), 936)]))
    p.setBrush(qc('#0d0609')); p.drawPolygon(QPolygonF([QPointF(X(264), 868), QPointF(X(314), 868), QPointF(X(320), 936), QPointF(X(266), 936)])); p.setBrush(qc('#241015')); p.drawRoundedRect(QRectF(X(292)-46, 922, 92, 26), 9, 9)
p.setBrush(viga); p.drawRect(QRectF(960-352, 686, 704, 26)); [p.drawPolygon(QPolygonF([QPointF(960+s*a, y) for a, y in ((236, 680), (312, 680), (306, 718), (242, 718))])) for s in (-1, 1)]; p.setBrush(qc('#ff8a5a', .10)); p.drawRect(QRectF(960-352, 706, 704, 6))
def arco(m, y, al, sube, eng): t = QPainterPath(QPointF(960-m, y-sube)); t.quadTo(QPointF(960-m*.45, y+1), QPointF(960, y)); t.quadTo(QPointF(960+m*.45, y+1), QPointF(960+m, y-sube)); t.lineTo(QPointF(960+m-eng, y+al-sube*.62)); t.quadTo(QPointF(960+m*.42, y+al+1), QPointF(960, y+al)); t.quadTo(QPointF(960-m*.42, y+al+1), QPointF(960-m+eng, y+al-sube*.62)); t.closeSubpath(); return t
p.setBrush(viga); p.drawRect(QRectF(960-24, 596, 48, 94)); p.drawPath(arco(392, 588, 22, 20, 5)); p.setBrush(qc('#0f0709')); p.drawPath(arco(428, BY, 25, 30, 14))
p.setBrush(qc('#3a1512')); p.drawRoundedRect(QRectF(960-31, 611, 62, 72), 4, 4); p.setBrush(qc('#120709')); p.drawRoundedRect(QRectF(960-26, 616, 52, 62), 3, 3); p.setPen(QPen(qc('#d98a4a', .9), 1.4)); p.setBrush(Qt.BrushStyle.NoBrush); p.drawRoundedRect(QRectF(960-26, 616, 52, 62), 3, 3); ft = QFont('Noto Serif CJK JP'); ft.setPixelSize(41); ft.setWeight(QFont.Weight.Bold); p.setFont(ft); p.setPen(qc('#ffc27a')); p.drawText(QRectF(960-26, 614, 52, 62), Qt.AlignmentFlag.AlignCenter, '猫'); p.setPen(Qt.PenStyle.NoPen)
torii = c.fin()
# ---------- cuerda sagrada con papeles
c = Lienzo(K); p = c.p; cy = lambda x: 738 + 40*(1 - ((x-960)/262)**2); xs = np.linspace(700, 1220, 105)
for i, x in enumerate(xs): e = 1 - .45*abs(x-960)/262; p.save(); p.translate(x, cy(x)); p.rotate(-math.degrees(math.atan(80*(x-960)/262**2)) + 38); p.setBrush(qc(mez(hx('#5b2a1d'), hx('#d08a55'), .25 + .55*(i % 3 == 0) + .2*(i % 3 == 1)))); p.drawRoundedRect(QRectF(-9.4*e, -3.6, 18.8*e, 7.2), 3.4, 3.4); p.restore()
for x in (786, 902, 1018, 1134):      # papeles en zigzag
    y = cy(x) + 7; e = 1.0
    for k, (dx, dy) in enumerate(((0, 0), (11, 19), (0, 38), (11, 57))): p.setBrush(qc('#f3d9cf' if k % 2 == 0 else '#cfa59c')); p.drawPolygon(QPolygonF([QPointF(x-11+dx, y+dy), QPointF(x+9+dx, y+dy-4), QPointF(x+9+dx, y+dy+19), QPointF(x-11+dx, y+dy+23)]))
for x in (844, 960, 1076): y = cy(x)+5; p.setBrush(qc('#a5633c')); p.drawPath(camino([(x-5, y, 1), (x+5, y, 1), (x+9, y+40, 1), (x-9, y+40, 1)])); p.setBrush(qc('#5b2a1d')); p.drawRect(QRectF(x-6.5, y+8, 13, 4))
cuerda = c.fin()
def borde_luz(capa, k=1.0, col='#ff7f66', gr=2.1):
    a = capa[..., 3]; q = a*np.clip(desenfoque(1-a, gr*K)*2.1, 0, 1); d = np.exp(-np.maximum(r-MR*.75, 0)/240); capa[..., :3] += (q*d*k)[..., None]*hx(col)*a[..., None]; return capa
torii = borde_luz(torii, .62); C = sobre(C, torii); C = sobre(C, borde_luz(cuerda, .16))
# ---------- el gato
c = Lienzo(K); p = c.p; p.translate(960, BY+2); p.setBrush(qc('#0b0609')); p.drawPath(gato()); michi = c.fin(); C = sobre(C, borde_luz(michi, .95, '#ff9478', 1.9))
c = Lienzo(K); p = c.p; p.translate(960, BY+2); p.setPen(QPen(qc('#ff8c72', .16), 1.3)); p.setBrush(Qt.BrushStyle.NoBrush); p.drawPath(camino([(-3, -60), (-1, -34), (-1, -8)], False)); [p.drawPath(camino([(s*31, -58), (s*41, -36), (s*36, -12)], False)) for s in (-1, 1)]; p.translate(-2, -184); p.rotate(-5); p.setPen(QPen(qc('#ffb49c', .30), .9)); [p.drawPath(camino([(s*17, 15+k*3.2), (s*34, 12+k*5), (s*55, 9+k*8.5)], False)) for s in (-1, 1) for k in (0, 1, 2)]; C = sobre(C, c.fin())
CIELO *= (1-torii[..., 3])*(1-cuerda[..., 3])*(1-michi[..., 3])
# ---------- faroles de piedra
c = Lienzo(K); p = c.p; LUZ = []
def farol(x, y, e):
    def t(pts, a, b): g_ = QLinearGradient(x-60*e, 0, x+60*e, 0); s = 1 if x < 960 else -1; g_.setColorAt(.0 if s > 0 else 1., qc(a)); g_.setColorAt(1. if s > 0 else 0., qc(b)); p.setBrush(QBrush(g_)); p.drawPath(camino([(x+u*e, y+v*e, k) for u, v, k in pts]))
    A, B = '#160a0e', '#3b1c1d'; t([(-52, 0, 1), (52, 0, 1), (44, -20, 1), (-44, -20, 1)], A, B); t([(-30, -20, 1), (30, -20, 1), (21, -34, 0), (17, -104, 0), (22, -120, 1), (-22, -120, 1), (-17, -104, 0), (-21, -34, 0)], A, B); t([(-46, -134, 1), (46, -134, 1), (34, -118, 1), (-34, -118, 1)], A, B)
    t([(-30, -134, 1), (30, -134, 1), (30, -184, 1), (-30, -184, 1)], A, B); g_ = QRadialGradient(QPointF(x, y-158*e), 30*e); g_.setColorAt(0, qc('#fff1c4')); g_.setColorAt(.55, qc('#ffc065')); g_.setColorAt(1, qc('#f07a35')); p.setBrush(QBrush(g_)); p.drawRoundedRect(QRectF(x-19*e, y-177*e, 38*e, 37*e), 5*e, 5*e); p.setBrush(qc('#1c0c0f')); p.drawRect(QRectF(x-1.6*e, y-177*e, 3.2*e, 37*e)); p.drawRect(QRectF(x-19*e, y-160*e, 38*e, 3*e))
    t([(-66, -186, 1), (-40, -196, 0), (-15, -218, 0), (0, -224, 0), (15, -218, 0), (40, -196, 0), (66, -186, 1), (56, -178, 1), (-56, -178, 1)], A, '#552622'); t([(-8, -222, 0), (0, -246, 1), (8, -222, 0)], A, B); LUZ.append((x, y-158*e, e))
farol(520, 1000, 1.02); farol(1400, 1000, 1.02); farol(622, 926, .52); farol(1298, 926, .52); capa = c.fin(); capa[..., :3] *= (1 + .22*R.fbm(xx/5, yy/5, 3))[..., None]; C = sobre(C, capa); CIELO *= 1-capa[..., 3]; LUCES = np.zeros((H, W), f4)
for x, y, e in LUZ: d = np.hypot(xx-x, (yy-y)*1.05)/(120*e); q = np.exp(-d*1.9); C += (q*.40 + np.exp(-d*6.5)*.34)[..., None]*hx('#ff9a4a'); s = np.exp(-np.hypot((xx-x)/(250*e), (yy-(y+176*e))/(36*e))*1.5)*(1-CIELO); C += (s*.30)[..., None]*hx('#ff8a45'); LUCES = np.maximum(LUCES, np.clip(q*1.15 + s*.8, 0, 1))
# ---------- hierba y ramas de cerezo en primer plano
c = Lienzo(K); p = c.p; G = np.random.default_rng(5)
for i in range(2600):
    x = G.uniform(-20, 1940); d = abs(x-960)
    if d < an(1080)+44: continue
    y = 1090; h = G.uniform(26, 96)*(1 + .5*max(0, d-560)/400); k = G.uniform(-.5, .5); t = QPainterPath(QPointF(x, y)); t.quadTo(QPointF(x+k*h*.2, y-h*.6), QPointF(x+k*h, y-h)); t.quadTo(QPointF(x+k*h*.2+2.6, y-h*.5), QPointF(x+3.6, y)); p.setBrush(qc(mez(hx('#0a0508'), hx('#5c2422'), G.random()**3*.7))); p.drawPath(t)
hierba = c.fin()
def rama(sem, x, y, ang, L_, gros, esp):
    c = Lienzo(K); p = c.p; G = np.random.default_rng(sem); flores = []
    def crece(x, y, a, L, w, n):
        px, py = x, y; pasos = max(4, int(L/26)); pts = [(x, y)]
        for i in range(pasos):
            a += G.uniform(-.17, .17) + .025*esp; x1, y1 = px + math.cos(a)*L/pasos, py + math.sin(a)*L/pasos
            if math.hypot(x1-MX, y1-MY) < MR*.93 or y1 > 560: break      # las ramas se frenan antes de tapar la luna
            px, py = x1, y1; pts.append((px, py))
            if n > 0 and i > 0 and G.random() < .50: crece(px, py, a + G.choice([-1, 1])*G.uniform(.45, .95), L*G.uniform(.32, .55), w*(1-i/pasos)*.62, n-1)
            if n < 2 and G.random() < (.30 if n else .42): flores.append((px + G.uniform(-7, 7), py + G.uniform(-6, 9), G.uniform(.70, 1.15)))
        for i in range(len(pts)-1): q = w*(1 - i/len(pts)*.8); p.setPen(QPen(qc('#1c0b10'), max(1.5, q), Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)); p.drawLine(QPointF(*pts[i]), QPointF(*pts[i+1]))
        flores.append((px, py, 1.1))
    crece(x, y, ang, L_, gros, 2); p.setPen(Qt.PenStyle.NoPen)
    for fx, fy, e in flores:
        for m in range(int(G.integers(1, 5))):
            ox, oy = fx + G.normal(0, 8.5), fy + G.normal(0, 7.5); q = G.uniform(5.2, 9.5)*e; tono = mez(hx('#6e2436'), hx('#ffb4bd'), G.random()**1.15); a0 = G.uniform(0, 6.28); fl = G.uniform(.62, 1)
            for j in range(5): a = a0 + j*2*math.pi/5; p.save(); p.translate(ox + math.cos(a)*q*.62, oy + math.sin(a)*q*.62*fl); p.rotate(math.degrees(a)); p.setBrush(qc(tono*G.uniform(.86, 1.08), .96)); p.drawEllipse(QPointF(0, 0), q*.62, q*.46); p.restore()
            p.setBrush(qc('#ffe2b0', .9)); p.drawEllipse(QPointF(ox, oy), q*.17, q*.17)
    return c.fin()
r1 = rama(27, -30, 96, .20, 560, 19, .22); r2 = rama(44, 1956, 70, 2.96, 540, 17, -.30); r3 = rama(9, -20, 372, -.10, 230, 10, .5)
RA = [borde_luz(q, .20, '#ff9a88', 1.4) for q in (r1, r2, r3)]
for q in RA: C = sobre(C, q); CIELO *= 1-q[..., 3]
C = sobre(C, hierba); LUCES *= 1-hierba[..., 3]*.7
MECE = np.zeros((H, W), f4)
for q, f in ((r1, lambda: np.clip((xx+30)/600, 0, 1)), (r2, lambda: np.clip((1950-xx)/560, 0, 1)), (r3, lambda: np.clip((xx+20)/260, 0, 1))): MECE = np.maximum(MECE, np.clip(desenfoque(q[..., 3], 7*K)*2.2, 0, 1)*f()**1.3)
MECE = np.maximum(MECE, np.clip(desenfoque(hierba[..., 3], 5*K)*1.6, 0, 1)*np.clip((1080-yy)/90, 0, 1)*.8); pap = np.clip(desenfoque(cuerda[..., 3], 5*K)*2, 0, 1)*np.clip((yy-760)/80, 0, 1)*(np.abs(xx-960) < 262); MECE = np.maximum(MECE, pap*.9)
# ---------- acabado
C = np.clip(C, 0, 1.3); C = pintura(C, max(2, int(round(1.9*K))), .55)
v = sobre(np.zeros_like(C), michi); C = C*(1-.35*michi[..., 3:4]) + v*.35
acabado(C, SAL, brillo=.42, vin=.34, sat=1.08, r=22)
red = lambda a: Image.fromarray((np.clip(a, 0, 1)*255+.5).astype(np.uint8)).resize((960, 540), Image.LANCZOS)
Image.merge('RGB', [red(CIELO), red(LUCES), red(MECE)]).save(SAL[:-4] + '.capas.png'); print('listo')
