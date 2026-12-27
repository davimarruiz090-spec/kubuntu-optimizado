"""Herramientas de dibujo comunes a los fondos de Nébula (numpy + QPainter)."""
import sys, math, os, time
import numpy as np
from PIL import Image, ImageFilter
os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')
from PyQt6.QtGui import QImage, QPainter, QColor, QPolygonF, QBrush, QPen, QLinearGradient, QRadialGradient, QConicalGradient, QPainterPath, QGuiApplication, QFont, QTransform, QFontDatabase
from PyQt6.QtCore import QPointF, QRectF, Qt
app = QGuiApplication(sys.argv[:1]); f4 = np.float32
def hx(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], f4) / 255
def qc(c, a=1.0): c = np.clip(hx(c) if isinstance(c, str) else c, 0, 1); return QColor.fromRgbF(float(c[0]), float(c[1]), float(c[2]), float(a))
def ss(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def mez(a, b, t): t = np.asarray(t, f4); t = t[..., None] if t.ndim else t; return a*(1-t) + b*t
class Ruido:
    def __init__(s, sem=11): r = np.random.default_rng(sem); s.PM = np.tile(r.permutation(256), 3).astype(np.int32); a = r.random(256)*2*np.pi; s.GX = np.cos(a).astype(f4); s.GY = np.sin(a).astype(f4)
    def pn(s, x, y):
        x = np.asarray(x, f4); y = np.asarray(y, f4); xi = np.floor(x); yi = np.floor(y); a = x-xi; b = y-yi; xi = xi.astype(np.int32) & 255; yi = yi.astype(np.int32) & 255; u = a*a*a*(a*(a*6-15)+10); v = b*b*b*(b*(b*6-15)+10)
        g = lambda ix, iy, dx, dy: (lambda h: s.GX[h]*dx + s.GY[h]*dy)(s.PM[s.PM[ix] + iy]); p = g(xi, yi, a, b); q = g(xi+1, yi, a-1, b); r = g(xi, yi+1, a, b-1); w = g(xi+1, yi+1, a-1, b-1); p = p+(q-p)*u; r = r+(w-r)*u; return p+(r-p)*v
    def fbm(s, x, y, n=5, k=.5):
        t = 0; a = 1; f = 1
        for o in range(n): t = t + a*s.pn(x*f + o*17.3, y*f + o*9.7); a *= k; f *= 2.02
        return t
class Lienzo:
    """capa transparente para pintar con QPainter en coordenadas de 1920x1080"""
    def __init__(s, K, W=1920, H=1080): s.K = K; s.q = QImage(int(W*K), int(H*K), QImage.Format.Format_ARGB32_Premultiplied); s.q.fill(0); s.p = QPainter(s.q); s.p.setRenderHints(QPainter.RenderHint.Antialiasing | QPainter.RenderHint.TextAntialiasing | QPainter.RenderHint.SmoothPixmapTransform); s.p.scale(K, K); s.p.setPen(Qt.PenStyle.NoPen)
    def fin(s): s.p.end(); b = s.q.constBits(); b.setsize(s.q.sizeInBytes()); a = np.frombuffer(b, np.uint8).reshape(s.q.height(), s.q.bytesPerLine()//4, 4)[:, :s.q.width()].astype(f4)/255; return a[..., [2, 1, 0, 3]].copy()      # RGBA premultiplicado
def sobre(C, capa, k=1.0): a = capa[..., 3:4]*k; return C*(1-a) + capa[..., :3]*k
def desenfoque(a, r):
    a = np.asarray(a, f4); q = [a] if a.ndim == 2 else [a[..., i] for i in range(a.shape[2])]; m = max(1e-6, float(a.max())); o = []
    f = 4 if r > 24 else 2 if r > 8 else 1
    for c in q:
        I = Image.fromarray(c); w, h = I.size
        if f > 1: I = I.resize((w//f, h//f), Image.BOX)
        x = np.asarray(I, f4)
        for ax in (0, 1):
            s = max(.3, r/f); n = int(s*3)+1; k = np.exp(-.5*(np.arange(-n, n+1)/s)**2).astype(f4); k /= k.sum(); pad = [(n, n) if i == ax else (0, 0) for i in (0, 1)]; y = np.pad(x, pad, mode='edge'); L = y.shape[ax]
            z = np.fft.irfft(np.fft.rfft(y, n=L+2*n, axis=ax) * (np.fft.rfft(k, n=L+2*n)[:, None] if ax == 0 else np.fft.rfft(k, n=L+2*n)[None, :]), n=L+2*n, axis=ax); x = np.take(z, range(2*n, 2*n + a.shape[ax]//f if f > 1 else 2*n + a.shape[ax]), axis=ax).astype(f4)
        if f > 1: x = np.asarray(Image.fromarray(x).resize((w, h), Image.BICUBIC), f4)
        o.append(x)
    return o[0] if a.ndim == 2 else np.stack(o, -1)
def caja(a, r): s = np.cumsum(np.cumsum(np.pad(a, ((1, 0), (1, 0))).astype(np.float64), 0), 1); n = r+1; return ((s[n:, n:] - s[:-n, n:] - s[n:, :-n] + s[:-n, :-n])/(n*n)).astype(f4)
def pintura(C, r, k=.7):
    """acabado de pincel (Kuwahara)"""
    Q = np.pad(C, ((r, r), (r, r), (0, 0)), mode='edge'); g = Q @ np.array([.3, .59, .11], f4); m = caja(g, r); v = caja(g*g, r) - m*m; mc = np.stack([caja(Q[..., c], r) for c in range(3)], -1); best = None
    for dy in (0, r):
        for dx in (0, r):
            w = v[dy:dy+C.shape[0], dx:dx+C.shape[1]]; c = mc[dy:dy+C.shape[0], dx:dx+C.shape[1]]
            if best is None: best, res = w.copy(), c.copy()
            else: q = w < best; best[q] = w[q]; res[q] = c[q]
    return C*(1-k) + res*k
def camino(pts, cerrado=True, k=1/6):
    """curva suave que pasa por todos los puntos (Catmull-Rom); un punto con tercer valor 1 es esquina"""
    P = [(p[0], p[1]) for p in pts]; E = [len(p) > 2 and bool(p[2]) for p in pts]; n = len(P); c = QPainterPath(QPointF(*P[0]))
    for i in range(n if cerrado else n-1):
        j = (i+1) % n; a, b, d, e = (P[(i-1) % n], P[i], P[j], P[(i+2) % n]) if cerrado else (P[max(i-1, 0)], P[i], P[j], P[min(i+2, n-1)])
        c1 = (b[0] + (d[0]-b[0])*.33, b[1] + (d[1]-b[1])*.33) if E[i] else (b[0] + (d[0]-a[0])*k, b[1] + (d[1]-a[1])*k); c2 = (d[0] - (d[0]-b[0])*.33, d[1] - (d[1]-b[1])*.33) if E[j] else (d[0] - (e[0]-b[0])*k, d[1] - (e[1]-b[1])*k); c.cubicTo(QPointF(*c1), QPointF(*c2), QPointF(*d))
    if cerrado: c.closeSubpath()
    return c
def acabado(C, sal, OW=1920, OH=1080, brillo=.34, vin=.30, grano=.0055, sat=1.06, r=20):
    I = np.stack([np.asarray(Image.fromarray(C[..., c]).resize((OW, OH), Image.LANCZOS), f4) for c in range(3)], -1); I = np.clip(I, 0, 1.4)
    bl = desenfoque(np.clip(I - .62, 0, 1)*1.6, r); I = 1 - (1 - np.clip(I, 0, 1))*(1 - np.clip(bl, 0, 1)*brillo); y, x = np.mgrid[0:OH, 0:OW].astype(f4); I *= (1 - vin*np.clip(np.hypot((x/OW-.5)*1.15, (y/OH-.48)*1.05)*1.35 - .32, 0, 1)**1.4)[..., None]
    g = I @ np.array([.3, .59, .11], f4); I = np.clip(g[..., None] + (I-g[..., None])*sat, 0, 1); I = I*.88 + I*I*(3-2*I)*.12; I += np.random.default_rng(1).normal(0, grano, I.shape[:2])[..., None]
    Image.fromarray((np.clip(I, 0, 1)*255+.5).astype(np.uint8)).save(sal)
# ---------- el gato: sentado, visto de frente; la base está en (0,0) y mide unos 250 de alto
def espejo(der): return der + [(-p[0], *p[1:]) for p in reversed(der) if abs(p[0]) > .01]
def cabeza_gato():
    c = camino(espejo([(0, -31), (13, -31.5), (30, -26), (43, -10), (45, 6), (36, 21), (19, 30), (0, 33)]))
    for s in (-1, 1):
        o = QPainterPath(QPointF(s*7, -27)); o.cubicTo(QPointF(s*14, -40), QPointF(s*24, -58), QPointF(s*33.5, -68.5)); o.quadTo(QPointF(s*36.5, -71), QPointF(s*38.2, -67)); o.cubicTo(QPointF(s*44, -50), QPointF(s*47, -24), QPointF(s*43.5, -4)); o.closeSubpath(); c = c.united(o)
    return c
def cuerpo_gato():
    c = camino(espejo([(0, -172), (20, -166), (27, -148), (34, -128), (43, -104), (50, -78), (58, -52), (64, -28), (61, -9), (46, 0)]) , True)
    for s in (-1, 1): o = QPainterPath(); o.addEllipse(QPointF(s*15, -3), 15.5, 8.5); c = c.united(o)
    return c
def gato(giro=-5):
    m = QTransform(); m.translate(-2, -184); m.rotate(giro); return cuerpo_gato().united(m.map(cabeza_gato()))
def cola(L=170):
    """cola colgando: nace en (0,0) y baja; se engrosa un poco y acaba en una punta redonda y curvada"""
    e = [(0, -8, 8.5), (0, L*.14, 8.5), (-3, L*.32, 9), (-7, L*.50, 9.8), (-8, L*.66, 10.6), (-3, L*.80, 10.8), (7, L*.91, 9.4), (17, L*.975, 6.6)]; iz, de = [], []
    for i, (x, y, r) in enumerate(e): a = e[max(i-1, 0)]; b = e[min(i+1, len(e)-1)]; dx, dy = b[0]-a[0], b[1]-a[1]; n = math.hypot(dx, dy); iz.append((x - dy/n*r, y + dx/n*r)); de.append((x + dy/n*r, y - dx/n*r))
    return camino(iz + [(23, L*1.0)] + de[::-1])
