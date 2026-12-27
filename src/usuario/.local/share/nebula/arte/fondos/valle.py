#!/usr/bin/env python3
"""Valle: paisaje original generado por código (terreno 3D, pinos, lago y cabaña) con acabado de pintura.
uso: valle.py VARIANTE ANCHO SALIDA.png [supermuestreo]   variantes: amanecer dia atardecer noche
con VIVA=1 deja fuera lo que se mueve (aurora y luciérnagas) y guarda además SALIDA.capas.png: rojo cielo, verde agua, azul luz de la cabaña"""
import sys, math, os, time
import numpy as np
from PIL import Image, ImageFilter, ImageChops
os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')
from PyQt6.QtGui import QImage, QPainter, QColor, QPolygonF, QBrush, QPen, QLinearGradient, QRadialGradient, QPainterPath, QGuiApplication
from PyQt6.QtCore import QPointF, QRectF, Qt
app = QGuiApplication(sys.argv[:1])
VAR, OW, OUT = sys.argv[1], int(sys.argv[2]), sys.argv[3]
SS = float(sys.argv[4]) if len(sys.argv) > 4 else 1.5
OH = OW * 9 // 16; W = int(OW * SS); H = int(OH * SS); K = W / 1920      # K: píxeles por píxel de diseño
F = 0.832 * W; HY = 0.605 * H; CAM = 1.55; ZN, ZF, NZ = 4.0, 170.0, 1100
f4 = np.float32
def dsf(a, s):
    a = np.asarray(a, f4); r = max(1, int(round(s*.98)))
    for ax in (0, 1):
        for _ in range(3 if s > 1.2 else 1):
            q = np.pad(a, [(r+1, r) if i == ax else (0, 0) for i in range(a.ndim)], mode='edge'); c = np.cumsum(q, axis=ax, dtype=np.float64); n = 2*r+1
            a = ((np.take(c, range(n, c.shape[ax]), ax) - np.take(c, range(0, c.shape[ax]-n), ax))/n).astype(f4)
    return a
def hx(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], f4) / 255
V = {
 'atardecer': dict(cielo=[(0,'#1d2258'),(.30,'#553a86'),(.56,'#b14b85'),(.78,'#f4746b'),(.92,'#ffa968'),(1,'#ffd08a')], astro=(.345,.105,'#fff0c4',34), luz=(1.55,.86,.50), amb=(.30,.27,.52), bruma='#f39a86', densidad=.66,
   roca='#8a6a80', nieve='#fff1ea', prado='#6b5a5e', arbol=('#1d1b42','#c0625a','#e79a80'), agua='#33285f', nube=('#6b4590','#ff9a74','#ffd9a6'), nubes=.47, halo=1.0, ventana=1.0, estrellas=.22, aurora=0, brillo='#ffbf80', primer='#120f2c', neblina=.55),
 'noche': dict(cielo=[(0,'#050922'),(.35,'#0b1640'),(.65,'#143363'),(.88,'#1f5a80'),(1,'#3c8296')], astro=(.345,.335,'#f4f8ff',27), luz=(.60,.80,1.12), amb=(.12,.19,.36), bruma='#2b6a88', densidad=.60,
   roca='#5b6f90', nieve='#dcebff', prado='#33506a', arbol=('#040c1f','#1f4c66','#2f7180'), agua='#08152f', nube=('#13294d','#31597d','#6f9bb5'), nubes=.60, halo=.55, ventana=1.5, estrellas=1.0, aurora=1, brillo='#bfe6ff', primer='#030817', neblina=.45),
 'dia': dict(cielo=[(0,'#1f6fd0'),(.40,'#4b9fe8'),(.75,'#9ad2f6'),(1,'#e4f5ff')], astro=(.345,.47,'#ffffff',30), luz=(1.42,1.34,1.14), amb=(.40,.52,.70), bruma='#c3e2f4', densidad=.50,
   roca='#8b93a3', nieve='#ffffff', prado='#7fae5c', arbol=('#12382f','#4f9a55','#86c46a'), agua='#1b6f8e', nube=('#a9c8e4','#ffffff','#ffffff'), nubes=.47, halo=.75, ventana=.25, estrellas=0, aurora=0, brillo='#ffffff', primer='#0b2a26', neblina=.35),
 'amanecer': dict(cielo=[(0,'#5a72c4'),(.35,'#9d93d6'),(.62,'#e0a8cc'),(.84,'#ffc3b2'),(1,'#ffe9c6')], astro=(.345,.085,'#fff8e2',30), luz=(1.40,1.02,.84), amb=(.46,.44,.66), bruma='#f5cdca', densidad=.98,
   roca='#8f86a6', nieve='#fff6f4', prado='#8a8a86', arbol=('#2f3a62','#a8848f','#d9b0a4'), agua='#6f74ae', nube=('#a995cf','#ffd2c4','#fff0dc'), nubes=.53, halo=.9, ventana=.85, estrellas=0, aurora=0, brillo='#ffe0c8', primer='#1c2148', neblina=1.0),
}[VAR]
VIVA = os.environ.get("VIVA") == "1"
if VIVA: V["aurora"] = 0
t0 = time.time()
def paso(s): print(f'{time.time()-t0:5.1f}s {s}', flush=True)
rng = np.random.default_rng(11)
PM = np.tile(rng.permutation(256), 3).astype(np.int32); AN = rng.random(256) * 2 * np.pi; GX = np.cos(AN).astype(f4); GY = np.sin(AN).astype(f4)
def pn(x, y):
    x = np.asarray(x, f4); y = np.asarray(y, f4); xi = np.floor(x); yi = np.floor(y); a = x - xi; b = y - yi; xi = xi.astype(np.int32) & 255; yi = yi.astype(np.int32) & 255
    u = a*a*a*(a*(a*6-15)+10); v = b*b*b*(b*(b*6-15)+10)
    def g(ix, iy, dx, dy): h = PM[PM[ix] + iy]; return GX[h]*dx + GY[h]*dy
    p = g(xi, yi, a, b); q = g(xi+1, yi, a-1, b); r = g(xi, yi+1, a, b-1); s = g(xi+1, yi+1, a-1, b-1)
    p = p + (q-p)*u; r = r + (s-r)*u; return p + (r-p)*v
def fbm(x, y, n=5, k=.5): 
    s = 0; a = 1; f = 1
    for o in range(n): s = s + a*pn(x*f + o*17.3, y*f + o*9.7); a *= k; f *= 2.02
    return s
def ss(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def mez(a, b, t): t = np.asarray(t, f4)[..., None]; return a*(1-t) + b*t
# ---------- terreno sobre una malla en perspectiva
PAD = int(W*.16); XC = (np.arange(-PAD, W+PAD, dtype=f4) - W/2) / F; Z = np.geomspace(ZN, ZF, NZ).astype(f4)[:, None]; X = XC[None, :] * Z
def lago(x, z): 
    c = 1.5*np.sin(z*.07) + .02*z; w = 7.5 + .36*z - 26*ss(34, 60, z); return np.abs(x-c) - w
def altura(x, z):
    wx = x + 2.6*pn(x*.085, z*.085); wz = z + 2.6*pn(x*.085+40, z*.085+17); h = 0; a = 1; f = .036; w = 1
    for o in range(8):
        n = np.clip(1 - np.abs(pn(wx*f+o*13.7, wz*f+o*7.1))*2.0, 0, 1)**2; h = h + n*a*w; w = np.clip(n*1.5, 0, 1); a *= .5; f *= 2.05
    hs = 0; a = 1; f = .0165; w = 1
    for o in range(9):
        n = np.clip(1 - np.abs(pn(wx*f+o*11.3+3.1, wz*f*1.1+o*5.9+1.7))*1.85, 0, 1)**1.55; hs = hs + n*a*w; w = np.clip(n*1.3, 0, 1); a *= .46; f *= 2.07
    s = lago(x, z) + 3.4*pn(x*.13, z*.13) + 1.1*pn(x*.5, z*.5)
    orilla = ss(0, 13, s); suelo = -.55 + 1.0*ss(-3, 2.2, s) + orilla*(1.6 + 2.6*(pn(x*.11+9, z*.11)+.35))
    lomas = orilla * ss(14, 46, z) * (2.2 + 2.6*h)
    pico = .80 + .62*np.exp(-((x-25)/20)**2) + .30*np.exp(-((x+42)/21)**2) - .25*np.exp(-((x+9)/10)**2)
    def cumbre(x0, z0, R, A): d = np.hypot(wx-x0, (wz-z0)*.8); an = np.arctan2(wz-z0, wx-x0); return A*np.clip(1 - d/R*(1 + .30*pn(an*1.9+x0, d*.05) + .16*pn(an*4.3, d*.13+x0)), 0, 1)**(1.18 if x0 > 0 else .92)
    sierra = ss(50, 100, z) * (1.2 + 8.6*hs) * pico + ss(46, 80, z)*(cumbre(27, 92, 30, 20.5) + cumbre(-46, 96, 34, 9.5) + cumbre(52, 104, 24, 12))*(.80 + .30*hs)
    pen = 1.85*np.exp(-(((x+11.2)/7.8)**2 + ((z-19.6)/3.1)**2)) + .55*np.exp(-(((x-17)/5)**2 + ((z-33)/2.2)**2))
    return suelo + lomas + sierra + .9*pen
HT = altura(X, Z).astype(f4); AG = HT <= 0; HT = np.maximum(HT, 0); paso('terreno')
dx = Z / F; Hx = np.gradient(HT, axis=1) / dx; Hz = np.gradient(HT, axis=0) / np.gradient(Z[:, 0])[:, None] - Hx*XC[None, :]
nl = 1/np.sqrt(1 + Hx*Hx + Hz*Hz); sol = np.array([-.80, .46 if VAR in ('atardecer','amanecer') else .72, .38]); sol /= np.linalg.norm(sol)
dif = np.clip((-Hx*sol[0] + sol[1] - Hz*sol[2])*nl, 0, 1)
tg = sol[1]/abs(sol[0])*.62; q = HT + tg*X; cm = np.maximum.accumulate(q, axis=1); som = 1 - ss(.02, .9, cm - q); dif = dif*(.22 + .78*som)
det = fbm(X*.9, Z*.9, 4); fino = pn(X*4.1, Z*4.1)
nieve = ss(8.0, 13.5, HT + 5.5*det) * ss(.30, .56, nl + .16*fino + .10*det); bosque = ss(.05, .5, HT) * (1 - ss(7.5, 12.5, HT + 3.5*det)) * ss(.45, .7, nl)
base = mez(hx(V['roca'])*np.ones(HT.shape+(3,), f4)*(0.86+.32*det[..., None]), hx(V['prado']), bosque*.85); base = mez(base, hx(V['nieve']), nieve)
LUZ = np.array(V['luz'], f4); AMB = np.array(V['amb'], f4); col = base*(AMB*(.60+.55*nl[..., None]) + LUZ*dif[..., None])
BR = hx(V['bruma']); z1 = np.broadcast_to(Z, HT.shape); neb = 1 - np.exp(-(z1/118*V['densidad'])**1.35); neb = np.clip(neb + V['neblina']*.55*np.exp(-HT/2.6)*ss(24, 80, z1), 0, .97); col = mez(col, BR, neb); paso('luz y bruma')
# ---------- cielo
yy, xx = np.mgrid[0:H, 0:W].astype(f4); sx, sy = V['astro'][0]*W, HY - V['astro'][1]*H
def cielo():
    t = np.clip(yy/HY, 0, 1); C = np.zeros((H, W, 3), f4); P = V['cielo']; xs = [p[0] for p in P]; cs = np.array([hx(p[1]) for p in P])
    for c in range(3): C[..., c] = np.interp(t, xs, cs[:, c])
    e = np.clip((HY-yy)/F, 0, None) + .045; u = (xx-W/2)/F/e; v = 1/e
    if V['estrellas']:
        r = np.random.default_rng(5); n = int(1500*V['estrellas']); E = np.zeros((H, W), f4); ex = r.integers(2, W-2, n); ey = (r.random(n)**1.15*HY*.97).astype(int); b = r.random(n)**5*1.1 + .16
        for a, bb, m in zip(ex, ey, b): E[bb, a] += m; E[bb, a+1] += m*.35; E[bb+1, a] += m*.35
        via = np.exp(-(((yy-HY*.42) + (xx-W*.62)*.42)/(150*K))**2) * (.45 + .9*fbm(xx/(150*K), yy/(90*K), 4)); C += np.clip(via, 0, 1)[..., None]*np.array([.16, .17, .30], f4)*V['estrellas']; g = E + dsf(E, 1.3*K)*1.6; global EST; EST = g
    if V['aurora']:
        for (y0, amp, fr, ph, c1, c2, fu, al) in ((.43, .10, 1.25, .3, '#37f0a4', '#6a5cff', .95, .34), (.30, .08, 1.7, 2.1, '#2fd9d0', '#b15cff', .55, .26)):
            s = xx/W; yb = HY*(y0 + amp*np.sin(s*fr*2*np.pi+ph) + .05*np.sin(s*7.1+ph*2) + .035*pn(s*9, 0*s+ph)); d = (yb-yy)/(HY*al); ry = .50 + .8*np.clip(pn(s*46+ph*5 + .3*pn(s*14, d*2), d*.35)+.32, 0, 1) + .35*pn(s*130, d*.2)
            cor = np.where(d > 0, np.exp(-d*2.5), np.exp(d*8.5)) * np.clip(ry, 0, 1.4) * (.5 + .7*np.clip(pn(s*3.1+ph, 0*s+3)+.45, 0, 1)); k = np.clip(d, 0, 1)[..., None]; C += cor[..., None]*(hx(c1)*(1-k) + hx(c2)*k)*fu*.86
    r = np.hypot(xx-sx, yy-sy)/(H); ast = hx(V['astro'][2]); hb = hx(V['brillo'])
    C += V['halo']*(np.exp(-r*3.4)[..., None]*hb*.36 + np.exp(-r*11)[..., None]*hb*.42)
    rad = V['astro'][3]*K; dd = np.hypot(xx-sx, yy-sy); dsc = 1 - ss(rad-1.2*K, rad+1.2*K, dd); mk = 1 if VAR != 'noche' else (1 - .13*np.clip(fbm((xx-sx)/(15*K), (yy-sy)/(15*K), 3)+.25, 0, 1)); C = mez(C, ast*np.asarray(mk)[..., None] if VAR == 'noche' else ast, dsc) if VAR != 'dia' else C + (np.exp(-dd/(26*K))*1.0)[..., None]
    n1, n2, n3 = (hx(c) for c in V['nube']); um = V['nubes']
    if VAR == 'dia': a = xx/(330*K); b = yy/(150*K); d0 = fbm(a, b, 6)*.62 + .5; d1 = fbm(a-.16, b-.17, 6)*.62 + .5; m = ss(um+.03, um+.19, d0 - .22*ss(.0, .25, .30-yy/HY) - .10*ss(.85, 1, yy/HY)); lz = np.clip(.62 + (d0-d1)*3.4, 0, 1)
    else: d0 = fbm(u*.34+3, v*.80, 6)*.66 + .5; d1 = fbm(u*.34+3-.05, v*.80+.12, 5)*.66 + .5; m = ss(um, um+.26, d0)*ss(.045, .13, e)*.94; lz = np.clip(.42 + (d0-d1)*3.0 + .55*np.exp(-r*2.6), 0, 1)
    nb = mez(mez(np.broadcast_to(n1, C.shape), n2, np.clip(lz*1.6, 0, 1)), n3, np.clip(lz*1.7-.85, 0, 1)); C = mez(C, nb, m*(.90 if VAR != 'noche' else .55)); return mez(C, BR*.6 + np.array(hx(V['cielo'][-1][1]))*.4, .65*np.exp(-(HY-yy)/(58*K))*(yy < HY+2)) if VAR != 'x' else C
EST = None; SK = cielo(); paso('cielo')
# ---------- pinos
def qc(c, a=1.0): c = np.clip(c, 0, 1); return QColor.fromRgbF(float(c[0]), float(c[1]), float(c[2]), a)
PH = 300; NF, NB = 7, 11; a0, a1, a2 = (hx(c) for c in V['arbol'])
def pino(sem, niebla, luz=1.0):
    r = np.random.default_rng(sem); im = QImage(int(PH*.62), PH, QImage.Format.Format_ARGB32_Premultiplied); im.fill(0); p = QPainter(im); p.setRenderHint(QPainter.RenderHint.Antialiasing); p.setPen(Qt.PenStyle.NoPen); cx = im.width()/2; an = r.uniform(.20, .27)
    m = lambda c: c*(1-niebla) + BR*niebla
    p.setBrush(qc(m(a0*.8))); p.drawRect(QRectF(cx-4, PH*.86, 8, PH*.14)); n = int(r.integers(13, 17))
    for i in range(n-1, -1, -1):
        t = (i+1)/n; y = PH*(.03 + .89*t); w = PH*an*(t**.82)*r.uniform(.86, 1.12); al = PH*.89/n*2.1; sh = m(a0*(1.05-.25*t) + a1*.10*(1-t))
        izq = [(-w*k + r.uniform(-3, 3), y + al*.16*k + (al*.13 if j % 2 else -al*.02)) for j, k in enumerate(np.linspace(1, .12, 9))]; der = [(-a, b) for a, b in reversed([(-w*k*r.uniform(.94, 1.04) + r.uniform(-3, 3), y + al*.16*k + (al*.13 if j % 2 else -al*.02)) for j, k in enumerate(np.linspace(1, .12, 9))])]
        p.setBrush(qc(sh)); p.drawPolygon(QPolygonF([QPointF(cx, y-al)] + [QPointF(cx+a, b) for a, b in izq] + [QPointF(cx+a, b) for a, b in der]))
        lz = m(a0*(1-.72*luz) + a1*.72*luz); p.setBrush(qc(lz, .92)); p.drawPolygon(QPolygonF([QPointF(cx-1, y-al*.94)] + [QPointF(cx+a*.97, b-al*.05) for a, b in izq[:7]] + [QPointF(cx-w*.20, y-al*.22)]))
        p.setBrush(qc(m(a1*.35+a2*.65), .55*luz)); p.drawPolygon(QPolygonF([QPointF(cx-w*.10, y-al*.80), QPointF(cx-w*.92, y+al*.10), QPointF(cx-w*.52, y-al*.10)]))
    p.end(); return im
NL = 4; SPR = [[[pino(100+s, b/(NB-1)*.93, (.10, .42, .78, 1.12)[l]*(1 - .25*b/(NB-1))) for l in range(NL)] for b in range(NB)] for s in range(NF)]; paso('pinos')
def bil(M, i, j): i = np.clip(i, 0, M.shape[0]-1.01); j = np.clip(j, 0, M.shape[1]-1.01); a = i.astype(int); b = j.astype(int); u = i-a; v = j-b; return (M[a, b]*(1-v)+M[a, b+1]*v)*(1-u) + (M[a+1, b]*(1-v)+M[a+1, b+1]*v)*u
r = np.random.default_rng(21); n = 60000; tz = np.sqrt(r.random(n)*(108**2-9.5**2) + 9.5**2).astype(f4); tx = ((r.random(n)-.5)*1.42*tz).astype(f4)
ti = np.log(tz/ZN)/math.log(ZF/ZN)*(NZ-1); tj = tx/tz*F + W/2 + PAD; th = bil(HT, ti, tj); dn = pn(tx*.21, tz*.21) + .5*pn(tx*.9, tz*.9)
ok = (th > .16) & (th < 9.5 + 3*dn) & (dn > -.30 - .25*(tz > 40)) & (bil(nl, ti, tj) > .50) & (r.random(n) < np.where(tz < 34, .50, np.where(tz < 60, .60, .40))); ok &= ~((tx > -8.1) & (tx < -3.2) & (tz > 12) & (tz < 20.3)); ok &= ~((tx > -8.6) & (tx < -4.4) & (tz > 12) & (tz < 18.8))
tz, tx, th, ti, tj = (a[ok] for a in (tz, tx, th, ti, tj)); o = np.argsort(-tz); tz, tx, th, ti, tj = (a[o] for a in (tz, tx, th, ti, tj)); talla = (.75 + 1.15*r.random(len(tz))**1.6 + .55*pn(tx*.30+5, tz*.30))*(1 + .30*(tz > 45)); talla = np.maximum(talla, .55); lt = bil(dif, ti, tj)*1.05 + .38*pn(tx*.16+31, tz*.16) + r.uniform(-.16, .16, len(tz)); nluz = np.clip((lt*NL).astype(int), 0, NL-1); forma = r.integers(0, NF, len(tz)); bajo = bil(neb, ti, tj)
def a_q(C): a = (np.clip(C, 0, 1)*255+.5).astype(np.uint8); b = np.empty(a.shape[:2]+(4,), np.uint8); b[..., 0] = a[..., 2]; b[..., 1] = a[..., 1]; b[..., 2] = a[..., 0]; b[..., 3] = 255; q = QImage(b.data, b.shape[1], b.shape[0], b.shape[1]*4, QImage.Format.Format_RGB32).copy(); return q
def de_q(q): q = q.convertToFormat(QImage.Format.Format_RGB32); p = q.constBits(); p.setsize(q.sizeInBytes()); a = np.frombuffer(p, np.uint8).reshape(q.height(), q.bytesPerLine()//4, 4)[:, :q.width()]; return a[..., 2::-1].astype(f4)/255
def cabana(p, bx, by, u):
    """cabaña en A de cristal; (bx,by) centro de la base del frente, u = píxeles por unidad"""
    w, h, lx, ly = 1.02*u, 1.95*u, 1.05*u, -.20*u; P = lambda x, y: QPointF(bx+x, by+y); osc = hx(V['primer']); mad = osc*.55 + a1*.28; te = osc*.72 + a0*.35; vv = V['ventana']
    p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(te)); p.drawPolygon(QPolygonF([P(0, -h), P(lx, -h+ly), P(w+lx+.10*u, ly+.04*u), P(w+.08*u, .03*u)]))
    p.setPen(QPen(qc(te*.7), max(1, .022*u)))
    for k in np.linspace(.12, .92, 9): p.drawLine(P(w*k, -h+h*k), P(w*k+lx, -h+h*k+ly))
    p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(te*.9 + a1*.10)); p.drawPolygon(QPolygonF([P(.42*u, -h*.80), P(.42*u, -h-.02*u), P(.62*u, -h-.05*u), P(.62*u, -h*.70)]))
    p.setBrush(qc(mad)); p.drawPolygon(QPolygonF([P(0, -h-.05*u), P(-w-.12*u, .03*u), P(w+.12*u, .03*u)]))
    c1, c2 = np.array([1, .86, .52]), np.array([1, .60, .26]); d = hx(V['cielo'][2][1])*.55 + .12; lit = min(1, vv); g = QLinearGradient(P(0, -h), P(0, 0)); g.setColorAt(0, qc(d*(1-lit)+c2*lit)); g.setColorAt(.75, qc(d*(1-lit)+c1*lit)); g.setColorAt(1, qc(d*(1-lit)+(c1*.6+c2*.4)*lit)); p.setBrush(QBrush(g)); p.drawPolygon(QPolygonF([P(0, -h*.88), P(-w*.86, -.03*u), P(w*.86, -.03*u)]))
    p.setPen(QPen(qc(mad*.8), .055*u)); p.drawLine(P(-w*.60, -h*.31), P(w*.60, -h*.31)); p.drawLine(P(-w*.31, -h*.60), P(w*.31, -h*.60)); [p.drawLine(P(k*w, -h*(1-abs(k))*.90), P(k*w, 0)) for k in (-.46, 0, .46)]
    p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(mad*.7, .85)); p.drawRect(QRectF(bx-.20*u, by-.56*u, .15*u, .30*u)); p.setBrush(qc(mad*1.05+.04)); p.drawPolygon(QPolygonF([P(-1.5*u, .03*u), P(1.45*u, .03*u), P(1.7*u, .20*u), P(-1.8*u, .20*u)]))
CX, CZ = -5.9, 18.9; ci = np.array([math.log(CZ/ZN)/math.log(ZF/ZN)*(NZ-1)]); CHt = float(bil(HT, ci, np.array([CX/CZ*F + W/2 + PAD]))[0])
def vista(cam, fondo):
    Y = np.where(AG, 1e6, HY - (HT - cam)/Z*F) if cam < 0 else HY - (HT - cam)/Z*F; cmn = np.minimum.accumulate(Y, axis=0); nX = W+2*PAD; filas = -np.arange(H, dtype=f4); idx = np.empty((H, W), np.int32)
    for j in range(W): idx[:, j] = np.searchsorted(-cmn[:, j+PAD], filas)
    tierra = idx < NZ; ii = np.minimum(idx, NZ-1); jj = np.arange(PAD, W+PAD)[None, :]; i0 = np.maximum(ii-1, 0); y1 = cmn[i0, jj]; y0 = cmn[ii, jj]; tt = np.clip((y1 - np.arange(H, dtype=f4)[:, None])/np.maximum(y1-y0, 1e-3), 0, 1); tt = np.where(Y[i0, jj] <= y1 + .01, tt, 1)[..., None]; C = np.where(tierra[..., None], col[i0, jj]*(1-tt) + col[ii, jj]*tt, fondo); agua = tierra & AG[ii, jj]
    base_ = C; q = a_q(C); p = QPainter(q); p.setRenderHint(QPainter.RenderHint.SmoothPixmapTransform); p.setRenderHint(QPainter.RenderHint.Antialiasing); by = HY - (th - cam)/tz*F; bx = tx/tz*F + W/2; al = talla/tz*F; kk = np.clip((ti-3).astype(int), 0, NZ-1); jk = np.clip(tj.astype(int), 0, nX-1); vis = (by <= cmn[kk, jk] + 2.5*K) & (bx > -140*K) & (bx < W+140*K); hecho = False
    for m in np.nonzero(vis)[0]:
        if tz[m] < CZ and not hecho: cabana(p, CX/CZ*F + W/2, HY - (CHt - cam)/CZ*F, F/CZ); hecho = True
        s = SPR[forma[m]][int(round(min(1, bajo[m]/.93)*(NB-1)))][nluz[m]]; h = al[m]; w = h*.62; p.drawImage(QRectF(bx[m]-w/2, by[m]-h*.97, w, h), s)
    if not hecho: cabana(p, CX/CZ*F + W/2, HY - (CHt - cam)/CZ*F, F/CZ)
    p.end(); return de_q(q), agua, base_
R, _, _ = vista(-CAM, SK); paso('reflejo'); C, agua, BS = vista(CAM, SK); DESP = np.abs(C-SK).sum(-1) < .012; paso('vista')
# ---------- agua
prof = np.clip((yy-HY)/(H-HY), .002, 1); zp = CAM*F/np.maximum(yy-HY, 1); xp = (xx-W/2)/F*zp
on = pn(xp*1.5, zp*5.2) + .55*pn(xp*3.4+9, zp*11) + .3*pn(xp*9, zp*26); am = (1.5 + 26*prof)*K; ry = np.clip(2*HY - yy - 2 + on*am, 0, H-1).astype(int); rx = np.clip(xx + on*am*.35, 0, W-1).astype(int); RF = R[ry, rx]; ag = hx(V['agua']); fr = np.clip(.95 - .30*prof**.9, 0, 1); A = mez(np.broadcast_to(ag, RF.shape)*(1-.35*prof[..., None]), RF*.94, fr)
des = np.exp(-((xx-sx)/((26 + 190*prof)*K))**2)*ss(.05, .5, on+.18)*(1-.55*prof); A += des[..., None]*hx(V['brillo'])*(.85 if VAR != 'dia' else .35); A += (ss(.55, .95, on)*(.03 if VAR == 'dia' else .07)*(1-prof))[..., None]*hx(V['cielo'][-1][1]); A = mez(A, BR, V['neblina']*.55*np.exp(-prof*9)); aw = np.asarray(Image.fromarray((agua*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.7*K)), f4)/255; m = agua[..., None]*np.minimum(1, aw*1.0)[..., None]; arb = np.abs(C - np.clip(BS, 0, 1)).sum(-1) > .02; C = np.where((agua & ~arb)[..., None], A, C); LAGO = (agua & ~arb).astype(f4); paso('agua')
np.savez(OUT + '.npz', agua=agua) if False else None
# ---------- primer plano en capa aparte: pinos grandes, hierba, flores
q = QImage(W, H, QImage.Format.Format_ARGB32_Premultiplied); q.fill(0); p = QPainter(q); p.setRenderHint(QPainter.RenderHint.Antialiasing); r = np.random.default_rng(33); os_ = hx(V['primer'])
def pinote(x, y, h, sem, luz):
    r = np.random.default_rng(sem); x *= W; y *= H; h *= K; p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(os_*.8)); p.drawPolygon(QPolygonF([QPointF(x-h*.012, y), QPointF(x-h*.001, y-h), QPointF(x+h*.001, y-h), QPointF(x+h*.012, y)])); n = 54
    for i in range(n):
        t = 1 - i/n; y0 = y - h*(1-t)*.985 - h*.045*t; w = h*(.225*t**.88 + .004)
        for s in (1, -1, 1, -1, 1, -1):
            L = w*r.uniform(.55, 1.08); dy = L*r.uniform(.16, .40); yb = y0 + r.uniform(-.008, .008)*h; a, b = [], []; g0 = h*r.uniform(.011, .017)*(.35+.65*t)
            for k, v in enumerate(np.linspace(0, 1, 13)): X_ = x + s*L*v; Y_ = yb + dy*v**1.25 - .13*L*math.sin(v*3.1); g = g0*(1-v)**.55 + h*.0012; a.append(QPointF(X_, Y_ - g*.4)); b.append(QPointF(X_ + r.uniform(-.0035, .0035)*h, Y_ + g*(1.5 if k % 2 else .45)))
            c = os_*r.uniform(.80, 1.12) + a1*luz*(.62 if s < 0 else .13)*r.uniform(.25, 1)*(.45+.55*(1-t)); p.setBrush(qc(c)); p.drawPolygon(QPolygonF(a + b[::-1]))
for a in ((1.035, 1.13, 1010, 5, .30), (.965, 1.12, 760, 6, .36), (.895, 1.13, 520, 7, .34), (-.030, 1.13, 860, 8, .10), (.035, 1.14, 560, 9, .14)): pinote(*a)
def suelo(pts, c): 
    s = QPainterPath(QPointF(pts[0][0]*W, pts[0][1]*H)); [s.quadTo(QPointF(pts[i][0]*W, pts[i][1]*H), QPointF((pts[i][0]+pts[i+1][0])/2*W, (pts[i][1]+pts[i+1][1])/2*H)) for i in range(1, len(pts)-1)]; s.lineTo(W*1.05, H*1.05); s.lineTo(-W*.05, H*1.05); s.closeSubpath(); p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(c)); p.drawPath(s)
bordes = [(-.05, .925), (.06, .935), (.16, .968), (.30, .996), (.46, 1.008), (.60, .992), (.72, .962), (.84, .930), (1.06, .900), (1.1, .895)]; suelo(bordes, os_)
xs = np.array([b[0] for b in bordes]); ys = np.array([b[1] for b in bordes]); lz = os_*.55 + a1*.34
for i in range(5200):
    x = r.uniform(-.01, 1.01); y = np.interp(x, xs, ys) + r.uniform(.004, .06); h = r.uniform(10, 40)*K*(1+.6*abs(x-.5)); k = r.uniform(-.6, .6); g = QPainterPath(QPointF(x*W, y*H)); g.quadTo(QPointF(x*W + k*h*.25, y*H - h*.6), QPointF(x*W + k*h, y*H - h)); g.quadTo(QPointF(x*W + k*h*.2 + 1.9*K, y*H - h*.5), QPointF(x*W + 2.5*K, y*H)); p.setPen(Qt.PenStyle.NoPen); t = r.random()**2.2; p.setBrush(qc(os_*(1-t*.7) + lz*t*.7)); p.drawPath(g)
fl = {'atardecer': ('#ff8f7a', '#ffd08a'), 'noche': ('#7f9fe8', '#b79bf0'), 'dia': ('#ffffff', '#ffd95e'), 'amanecer': ('#ffb3c7', '#fff0c9')}[VAR]
for i in range(150):
    x = .985*r.random() if r.random() < .25 else (r.choice([.09, .20, .74, .83, .93]) + r.normal(0, .030)); s = r.uniform(1.3, 2.9)*K; y = np.interp(x, xs, ys) + r.uniform(-.020, .030); c = hx(fl[int(r.random() < .35)])*(.45 + .5*r.random()); tl = QPainterPath(QPointF(x*W, y*H)); tl.lineTo(QPointF(x*W + 2*K, y*H + 26*K)); p.setPen(QPen(qc(lz*.8), 1.1*K)); p.drawPath(tl); p.setPen(Qt.PenStyle.NoPen); p.setBrush(qc(c, .95)); [p.drawEllipse(QPointF(x*W + s*.9*math.cos(a), y*H + s*.75*math.sin(a)), s*.66, s*.56) for a in np.arange(5)*2*np.pi/5 + i]; p.setBrush(qc(hx(fl[1]))); p.drawEllipse(QPointF(x*W, y*H), s*.42, s*.38)
p.end(); b_ = q.constBits(); b_.setsize(q.sizeInBytes()); PP = np.frombuffer(b_, np.uint8).reshape(H, W, 4).astype(f4)/255; paso('primer plano')
C += 0; ni = V['neblina']*sum(a*np.exp(-((yy-HY+o*K + 9*K*pn(xx/(210*K)+o, 0*xx+o))/(g*K))**2)*np.clip(.30 + 1.5*pn(xx/(l*K)+o, yy/(70*K)+o), 0, 1) for o, g, a, l in ((4, 11, .75, 300), (30, 17, .55, 420), (62, 24, .38, 520))); C = mez(C, BR, np.clip(ni, 0, .9))
# ---------- luz de la cabaña, luciérnagas
bx, by, u = CX/CZ*F + W/2, HY - (CHt - CAM)/CZ*F, F/CZ; vv = V['ventana']; cal = np.array([1, .62, .28], f4); LUCES = np.zeros((H, W), f4)
if vv > .3:
    d = np.hypot(xx-bx, (yy-(by-.6*u))*1.15)/u; C += (np.exp(-d*1.05)*.42*vv + np.exp(-d*3.2)*.25*vv)[..., None]*cal; re = np.exp(-((xx-bx)/(u*(.75+1.6*prof)))**2)*np.exp(-np.abs(yy-(2*HY-by+1.1*u))/(1.5*u))*agua*(.35+.8*np.clip(on+.35, 0, 1)); C += re[..., None]*cal*.34*vv; LUCES = np.clip(np.exp(-d*1.25) + re*1.2, 0, 1)
# ---------- pintura (Kuwahara), resplandor, viñeta
def caja(a, r): 
    s = np.cumsum(np.cumsum(np.pad(a, ((1, 0), (1, 0)), mode='constant').astype(np.float64), 0), 1); n = r+1; return ((s[n:, n:] - s[:-n, n:] - s[n:, :-n] + s[:-n, :-n])/(n*n)).astype(f4)
def kuwahara(C, r):
    Q = np.pad(C, ((r, r), (r, r), (0, 0)), mode='edge'); g = Q @ np.array([.3, .59, .11], f4); m = caja(g, r); v = caja(g*g, r) - m*m; mc = np.stack([caja(Q[..., c], r) for c in range(3)], -1); best = None
    for dy in (0, r):
        for dx_ in (0, r):
            vv_ = v[dy:dy+C.shape[0], dx_:dx_+C.shape[1]]; cc = mc[dy:dy+C.shape[0], dx_:dx_+C.shape[1]]
            if best is None: best, res = vv_.copy(), cc.copy()
            else: k = vv_ < best; best[k] = vv_[k]; res[k] = cc[k]
    return res
C = np.clip(C, 0, 1.25); C = C*.30 + kuwahara(C, max(2, int(round(2.6*K))))*.70
if EST is not None: C += (EST*DESP*np.clip(1.15 - 2.3*(SK @ np.array([.3, .59, .11], f4)), 0, 1))[..., None]*np.array([.92, .96, 1], f4)
C = C*(1-PP[..., 3:4]) + PP[..., 2::-1]
if VAR in ('noche', 'atardecer') and not VIVA:
    r = np.random.default_rng(8); L = np.zeros((H, W), f4); n = 95 if VAR == 'noche' else 45
    for i in range(n): x = r.uniform(.01, .99); y = np.interp(x, xs, ys) - abs(r.normal(0, .085)) - .004; a, b = int(x*W), int(np.clip(y, 0, .999)*H); s = max(1, int(1.6*K)); L[max(0, b-s):b+s, max(0, a-s):a+s] = r.uniform(.5, 1)
    g = lambda s: dsf(L, s*K); C += (g(.8)*1.0 + g(4)*2.6 + g(13)*5)[..., None]*np.array([1, .86, .42], f4)
if VIVA:
    libre = 1 - PP[..., 3]; ch = [np.clip(q*libre, 0, 1) for q in (DESP.astype(f4), LAGO, LUCES)]
    Image.merge('RGB', [Image.fromarray((q*255+.5).astype(np.uint8)).resize((OW//2, OH//2), Image.LANCZOS) for q in ch]).save(OUT[:-4] + '.capas.png'); print('horizonte', HY/H, 'cabaña', bx/W, by/H, 'chimenea', (bx + .52*u)/W, (by - 1.98*u)/H)
I = Image.fromarray((np.clip(C, 0, 1)*255+.5).astype(np.uint8)).resize((OW, OH), Image.LANCZOS); C = np.asarray(I, f4)/255; k = OW/1920
lum = np.clip(C - .66, 0, 1); bl = np.asarray(Image.fromarray((np.clip(lum*1.8, 0, 1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(20*k)), f4)/255; C = 1 - (1-C)*(1-bl*.34); y, x = np.mgrid[0:OH, 0:OW].astype(f4); C *= (1 - .30*np.clip(np.hypot((x/OW-.5)*1.15, (y/OH-.48)*1.05)*1.35 - .32, 0, 1)**1.4)[..., None]
g = C @ np.array([.3, .59, .11], f4); C = g[..., None] + (C-g[..., None])*1.10; C = np.clip(C, 0, 1); C = C*.86 + C*C*(3-2*C)*.14; C += np.random.default_rng(1).normal(0, .0058, C.shape[:2])[..., None]
Image.fromarray((np.clip(C, 0, 1)*255+.5).astype(np.uint8)).save(OUT); paso('listo ' + VAR)
