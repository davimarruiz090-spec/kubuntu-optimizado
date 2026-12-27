#!/usr/bin/env python3
"""Reloj de oro: un astrolabio que gira despacio y da la hora. Dibujo original hecho por código.
uso: reloj.py CARPETA [K]    foto.png (fondo y esfera fija), capas.png (los aros que giran, vistos de frente) y agujas"""
from base import *
D = sys.argv[1]; K = float(sys.argv[2]) if len(sys.argv) > 2 else 2.0; os.makedirs(D, exist_ok=True); CX, CY = 960., 540.; R = Ruido(3); G = np.random.default_rng(8)
ORO = [(0, '#5a3a16'), (.22, '#c08a3e'), (.42, '#ffe3a0'), (.55, '#e0a850'), (.78, '#7d5421'), (1, '#4a2f12')]
def oro(x0, y0, x1, y1, al=1.0): g = QLinearGradient(x0, y0, x1, y1); [g.setColorAt(a, qc(b, al)) for a, b in ORO]; return QBrush(g)
def oroc(al=1.0, giro=35): g = QConicalGradient(QPointF(0, 0), giro); [g.setColorAt(a, qc(b, al)) for a, b in ((0, '#ffe7ae'), (.10, '#c18b3f'), (.24, '#6b4519'), (.38, '#d9a24c'), (.50, '#fff0c4'), (.60, '#c08a3e'), (.75, '#5e3c16'), (.88, '#cf9846'), (1, '#ffe7ae'))]; return QBrush(g)
def aro(p, r, w, al=1.0): p.setBrush(Qt.BrushStyle.NoBrush); p.setPen(QPen(oroc(al), w)); p.drawEllipse(QPointF(0, 0), r, r); p.setPen(Qt.PenStyle.NoPen)
def polar(r, a): a = math.radians(a-90); return QPointF(r*math.cos(a), r*math.sin(a))
def estrella4(p, x, y, r, col='#ffe2a2', f=.16, al=1.0): t = QPainterPath(); [(t.moveTo if i == 0 else t.lineTo)(QPointF(x + (r if i % 2 == 0 else r*f)*math.cos(i*math.pi/4), y + (r if i % 2 == 0 else r*f)*math.sin(i*math.pi/4))) for i in range(8)]; t.closeSubpath(); p.setBrush(qc(col, al)); p.drawPath(t)
# ---------- fondo: noche azul casi negra con polvo de oro y constelaciones
W, H = int(1920*K*.75), int(1080*K*.75); k = K*.75; yy, xx = (a/k for a in np.mgrid[0:H, 0:W].astype(f4)); r = np.hypot(xx-CX, yy-CY)
C = mez(hx('#0a0d18'), hx('#040509'), ss(120, 980, r)); n = R.fbm(xx/360, yy/360, 6); C += (ss(-.1, .7, n)*np.exp(-r/760)*.10)[..., None]*hx('#5a4a8a') + (np.exp(-((r-470)/150)**2)*.050)[..., None]*hx('#ffb75a')
est = np.zeros((H, W), f4); m = 1500; ex, ey = G.random(m)*W, G.random(m)*H
for a, b, c in zip(ex.astype(int), ey.astype(int), G.random(m)**5*1.5+.10): est[b, a] += c
C += (est + desenfoque(est, 1.0*k)*2.0)[..., None]*np.array([1, .90, .72], f4)
c = Lienzo(k); p = c.p
CON = [[(118, 250), (205, 176), (300, 214), (352, 318), (262, 372), (300, 214)], [(150, 760), (232, 838), (344, 812), (420, 905), (232, 838), (190, 940)], [(1510, 170), (1602, 236), (1712, 190), (1802, 262), (1728, 352), (1602, 236)], [(1545, 905), (1640, 832), (1748, 868), (1822, 770), (1748, 868), (1770, 962)]]
for l in CON:
    p.setPen(QPen(qc('#d8a860', .24), 1.2)); [p.drawLine(QPointF(*a), QPointF(*b)) for a, b in zip(l, l[1:])]; p.setPen(Qt.PenStyle.NoPen)
    for i, (x, y) in enumerate(l): p.setBrush(qc('#ffe6b4', .92)); p.drawEllipse(QPointF(x, y), 2.3, 2.3); p.setBrush(qc('#ffcf80', .14)); p.drawEllipse(QPointF(x, y), 8, 8)
C = sobre(C, c.fin())
# ---------- esfera fija: borde con minutos y las doce horas en kanji
c = Lienzo(k); p = c.p; p.translate(CX, CY); g = QRadialGradient(QPointF(0, 0), 470); [g.setColorAt(a, qc(b, al)) for a, b, al in ((0, '#0c1020', .96), (.62, '#0a0d1a', .92), (.93, '#0d0f18', .96), (1, '#1a1510', .98))]; p.setBrush(QBrush(g)); p.drawEllipse(QPointF(0, 0), 470, 470)
aro(p, 468, 5); aro(p, 458, 1.3, .8); aro(p, 424, 1.6, .9); aro(p, 356, 2.6); aro(p, 349, .9, .7)
for i in range(60):
    a = i*6; gr = i % 5 == 0; p.save(); p.rotate(a); p.setBrush(oroc(1, 35-a)); p.drawRect(QRectF(-(2.4 if gr else .85), -452, 4.8 if gr else 1.7, 24 if gr else 13)); p.restore()
for i in range(12):
    q = polar(441, i*30+15); p.save(); p.translate(q); p.rotate(45 + i*30+15); p.setBrush(qc('#e8b766', .9)); p.drawRect(QRectF(-2.6, -2.6, 5.2, 5.2)); p.restore()
ft = QFont('Noto Serif CJK JP'); ft.setPixelSize(41); ft.setWeight(QFont.Weight.Bold)
for i, s in enumerate(('十二', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十', '十一')):
    q = polar(390, i*30); t = QPainterPath()
    if len(s) == 2: ft.setPixelSize(30); t.addText(QPointF(-15, -4), ft, s[0]); t.addText(QPointF(-15, 25), ft, s[1])
    else: ft.setPixelSize(41); t.addText(QPointF(-20.5, 15), ft, s)
    p.save(); p.translate(q); g = QLinearGradient(-20, -24, 20, 24); [g.setColorAt(a, qc(b)) for a, b in ((0, '#fff0c6'), (.5, '#e6b35c'), (1, '#a8742f'))]; p.setBrush(QBrush(g)); p.drawPath(t); p.restore()
# centro: luna de esmalte; la sombra de la fase la pone el efecto
p.setBrush(qc('#0b1024')); p.drawEllipse(QPointF(0, 0), 118, 118); aro(p, 120, 4); aro(p, 128, 1.1, .8); capa = c.fin(); sm = desenfoque(capa[..., 3], 26*k); C *= (1 - .55*np.clip(np.roll(sm, int(14*k), 0) - capa[..., 3], 0, 1))[..., None]; br = capa[..., :3].copy(); C = sobre(C, capa); lu = np.clip(br @ np.array([.3, .59, .11], f4) - .45, 0, 1); C += (desenfoque(lu, 10*k)*.55)[..., None]*hx('#ffb75a')
nx, ny = (xx-CX)/96, (yy-CY)/96; q = np.hypot(nx, ny); lun = mez(hx('#fff3d2'), hx('#e2bd7c'), ss(-.8, 1, nx*.5+ny*.8)); mar = R.fbm(nx*1.5+4, ny*1.5+8, 5); lun = mez(lun, hx('#b58a50'), ss(.02, .42, mar)*.62)*(1 + .10*R.fbm(nx*9, ny*9, 4))[..., None]; lun *= (1.05 - .30*np.clip(q, 0, 1)**4)[..., None]; C = mez(C, lun, ss(1.008, .992, q))
acabado(C, D + '/foto.png', brillo=.30, vin=.20, sat=1.05, r=16)
# ---------- aros que giran: se dibujan juntos porque cada uno ocupa su propia corona; el efecto los rueda a distinta velocidad
c = Lienzo(1024/720, 720, 720); p = c.p; p.translate(360, 360)
aro(p, 340, 3); aro(p, 333, .9, .8); aro(p, 268, 2.2); aro(p, 262, .8, .7)                                      # 1.ª corona (265-343): lunas y signos
for i in range(72): a = i*5; p.save(); p.rotate(a); p.setBrush(qc('#e8b766', .85)); p.drawRect(QRectF(-.7, -332, 1.4, 6 if i % 6 else 12)); p.restore()
for i in range(8):                                                                                                # las ocho fases de la luna
    a = i*45; s = polar(299, a); p.save(); p.translate(s); f = i/8; p.setBrush(qc('#11131f')); p.drawEllipse(QPointF(0, 0), 20, 20); lun = QPainterPath(); lun.moveTo(QPointF(0, -17)); sg = 1 if f <= .5 else -1; lun.arcTo(QRectF(-17, -17, 34, 34), 90, -180*sg); w = 17*math.cos(2*math.pi*f)*sg; e = QPainterPath(); lun.closeSubpath(); eli = QPainterPath(); eli.addEllipse(QPointF(0, 0), abs(w), 17); lun = QPainterPath() if f == 0 else lun if abs(w) < .5 else lun.subtracted(eli) if (w > 0) == (sg > 0) else lun.united(eli); g = QLinearGradient(-17, -17, 17, 17); g.setColorAt(0, qc('#fff2cb')); g.setColorAt(1, qc('#d09a4a')); p.setBrush(QBrush(g)); p.drawPath(lun); p.setBrush(Qt.BrushStyle.NoBrush); p.setPen(QPen(qc('#f0c477'), 1.5)); p.drawEllipse(QPointF(0, 0), 20.5, 20.5); p.setPen(Qt.PenStyle.NoPen); p.restore(); b = polar(299, a+22.5); estrella4(p, b.x(), b.y(), 15); [estrella4(p, *(lambda z: (z.x(), z.y()))(polar(299, a+22.5+d)), 5.5, al=.8) for d in (-9, 9)]
aro(p, 252, 2.4); aro(p, 246, .8, .7); aro(p, 146, 2.2); aro(p, 140, .8, .7)                                      # 2.ª corona (138-254): sol de rayos
for i in range(48):
    a = i*7.5; lar = i % 2 == 0; r1 = 238 if i % 4 == 0 else 214 if lar else 190; w = 3.3 if lar else 2.2; t = QPainterPath(polar(152, a-w)); 
    if i % 4 == 2: [t.cubicTo(polar(172, a-w*1.4+4), polar(196, a-w-3), polar(r1, a))]; t.cubicTo(polar(196, a+w-3), polar(172, a+w*1.0+4), polar(152, a+w))
    else: t.lineTo(polar(r1, a)); t.lineTo(polar(152, a+w))
    t.closeSubpath(); g = QLinearGradient(polar(152, a-w), polar(152, a+w)); g.setColorAt(0, qc('#fbe0a0')); g.setColorAt(.49, qc('#d39c48')); g.setColorAt(.51, qc('#7a5120')); g.setColorAt(1, qc('#9c6b2c')); p.setBrush(QBrush(g)); p.drawPath(t)
for i in range(24): b = polar(228, i*15+3.75 if False else i*15 + 7.5); p.setBrush(qc('#f3c878', .9)); p.drawEllipse(b, 2.1, 2.1)
q = c.q; c.p.end(); q.save(D + '/capas.png')
# ---------- agujas (se giran solas con la hora): apuntan hacia arriba, con el eje en su base
def aguja(nombre, w, h, f):
    c = Lienzo(1.5, w, h); f(c.p, w, h); a = c.fin(); s = desenfoque(np.roll(a[..., 3], (5, 3), (0, 1)), 4)*.55*(1-a[..., 3]); al = a[..., 3] + s; q = np.dstack([a[..., :3]/np.maximum(al, 1e-4)[..., None], al]); Image.fromarray((np.clip(q, 0, 1)*255+.5).astype(np.uint8), 'RGBA').save(f'{D}/{nombre}.png')
def horas(p, w, h):
    p.translate(w/2, h-30); p.setBrush(oro(-14, 0, 14, 0)); p.drawPath(camino([(-4.5, 22, 1), (4.5, 22, 1), (6.5, -60, 1), (4, -170, 1), (-4, -170, 1), (-6.5, -60, 1)])); p.translate(0, -196)
    for i in range(12): p.save(); p.rotate(i*30); p.setBrush(qc('#f6cd7e' if i % 2 == 0 else '#c08a3e')); p.drawPolygon(QPolygonF([QPointF(-4.6, -14), QPointF(0, -28 if i % 2 == 0 else -22), QPointF(4.6, -14)])); p.restore()
    p.setBrush(oro(-16, -16, 16, 16)); p.drawEllipse(QPointF(0, 0), 15, 15); p.setBrush(qc('#1a130c')); p.drawEllipse(QPointF(0, 0), 10.5, 10.5); p.setBrush(qc('#ffdf98')); p.drawEllipse(QPointF(0, 0), 5, 5)
def minutos(p, w, h): p.translate(w/2, h-30); p.setBrush(oro(-10, 0, 10, 0)); p.drawPath(camino([(-3.4, 24, 1), (3.4, 24, 1), (4.6, -90, 1), (1.6, -334, 1), (-1.6, -334, 1), (-4.6, -90, 1)])); estrella4(p, 0, -322, 25, '#ffe6ac', .20); p.setBrush(qc('#c08a3e')); p.drawEllipse(QPointF(0, -322), 4, 4); p.setBrush(qc('#e6b35c')); p.drawPath(camino([(0, 40), (8, 28), (0, 18), (-8, 28)]))
aguja('horas', 70, 262, horas); aguja('minutos', 60, 390, minutos); print('listo')
