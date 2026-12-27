#!/usr/bin/env python3
"""Retrato del gato de «Luna roja» con la luna detrás, para la tarjeta personal del panel. uso: avatar.py SALIDA.png"""
from base import *
SAL = sys.argv[1]; N = 768; k = N/512; yy, xx = (a/k for a in np.mgrid[0:N, 0:N].astype(f4)); R = Ruido(7); MX, MY, MR = 256., 226., 196.; r = np.hypot(xx-MX, yy-MY)
C = mez(hx('#3a101a'), hx('#0b0509'), ss(150, 360, np.hypot(xx-256, yy-256))); C += (np.exp(-np.maximum(r-MR, 0)/16)*.55 + np.exp(-np.maximum(r-MR, 0)/60)*.26)[..., None]*hx('#ff4a43')
nx, ny = (xx-MX)/MR, (yy-MY)/MR; mar = R.fbm(nx*1.35+3.1, ny*1.35+1.2, 5); mar2 = R.fbm(nx*4.6+9, ny*4.6, 4); L = mez(hx('#ffa27e'), hx('#ea4244'), ss(-.9, 1.05, nx*.55 + ny*.85)); L = mez(L, hx('#a81f33'), ss(-.02, .46, mar + .34*mar2)*.58); L = mez(L, hx('#ffc09c'), ss(.12, .60, -mar + .30*mar2)*.60); L *= (1.07 - .34*np.clip(np.hypot(nx, ny), 0, 1)**5)[..., None]; C = mez(C, L, ss(MR+.9, MR-.9, r))
E = 2.52; X, Y = 260., 256. + 184*E + 22      # la cabeza queda en el centro del círculo
def capa(f): c = Lienzo(k, 512, 512); c.p.translate(X, Y); c.p.scale(E, E); f(c.p); return c.fin()
def cuerpo(p): p.setBrush(qc('#0b0609')); p.drawPath(gato())
g = capa(cuerpo); a = g[..., 3]; rim = a*np.clip(desenfoque(1-a, 3.2*k)*2.1, 0, 1); g[..., :3] += (rim*.95)[..., None]*hx('#ff9478'); C = sobre(C, g)
def cara(p):
    p.translate(-2, -184); p.rotate(-5); p.setPen(QPen(qc('#ffb49c', .34), 1.0)); p.setBrush(Qt.BrushStyle.NoBrush); [p.drawPath(camino([(s*17, 15+j*3.4), (s*34, 12+j*5), (s*56, 9+j*8.5)], False)) for s in (-1, 1) for j in (0, 1, 2)]; p.setPen(Qt.PenStyle.NoPen)
    for s in (-1, 1):      # orejas por dentro y ojos (un poco más grandes que en el fondo: aquí se ven a 56 píxeles)
        p.setBrush(qc('#5c1a24', .55)); o = QPainterPath(QPointF(s*18, -30)); o.cubicTo(QPointF(s*22, -42), QPointF(s*28, -52), QPointF(s*33, -58)); o.cubicTo(QPointF(s*38, -44), QPointF(s*40, -30), QPointF(s*37, -20)); o.closeSubpath(); p.drawPath(o)
        p.save(); p.translate(s*18.6, 1.0); p.rotate(-s*14); w, h = 15.0, 10.4; gl = QRadialGradient(QPointF(0, 0), 26); gl.setColorAt(0, qc('#ffb040', .13)); gl.setColorAt(1, qc('#ffb040', 0)); p.setBrush(QBrush(gl)); p.drawEllipse(QPointF(0, 0), 26, 20)
        ojo = QPainterPath(QPointF(-w, 0)); ojo.quadTo(QPointF(0, -h*2), QPointF(w, 0)); ojo.quadTo(QPointF(0, h*1.7), QPointF(-w, 0)); q = QLinearGradient(0, -h, 0, h); q.setColorAt(0, qc('#fff0a8')); q.setColorAt(.55, qc('#ffc648')); q.setColorAt(1, qc('#f08a26')); p.setBrush(QBrush(q)); p.drawPath(ojo); p.setBrush(qc('#12060a')); p.drawEllipse(QPointF(0, .2), 2.5, 7.6); p.setBrush(qc('#ffffff', .95)); p.drawEllipse(QPointF(-3.0, -2.8), 1.7, 1.7); p.restore()
C = sobre(C, capa(cara)); C = np.clip(C, 0, 1.2); C = pintura(C, 2, .35); I = Image.fromarray((np.clip(C, 0, 1)*255+.5).astype(np.uint8)); I.resize((256, 256), Image.LANCZOS).save(SAL); print('listo')
