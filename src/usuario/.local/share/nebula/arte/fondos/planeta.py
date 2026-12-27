#!/usr/bin/env python3
"""Planeta: un mundo azul que gira sobre el horizonte de la Luna, mirado por un gato astronauta. Dibujo original hecho por código.
uso: planeta.py CARPETA [K]   foto.png (cielo, suelo y gato), capas.png (mitad de arriba: mapa del planeta; abajo: rojo nubes, verde ciudades), suelo.png (recorte del suelo)"""
from base import *
D = sys.argv[1]; K = float(sys.argv[2]) if len(sys.argv) > 2 else 1.5; os.makedirs(D, exist_ok=True); rng = np.random.default_rng(23)
# ---------- ruido en 3D para que el mapa cierre sin costuras
PM = np.tile(rng.permutation(256), 4).astype(np.int32); g3 = rng.normal(size=(256, 3)).astype(f4); g3 /= np.linalg.norm(g3, axis=1, keepdims=True)
def pn3(x, y, z):
    xi, yi, zi = (np.floor(a).astype(np.int32) for a in (x, y, z)); a, b, c = x-xi, y-yi, z-zi; xi &= 255; yi &= 255; zi &= 255; f = lambda t: t*t*t*(t*(t*6-15)+10); u, v, w = f(a), f(b), f(c); r = 0
    for i in (0, 1):
        for j in (0, 1):
            for k in (0, 1): h = PM[PM[PM[xi+i] + yi+j] + zi+k]; g = g3[h]; r = r + (g[..., 0]*(a-i) + g[..., 1]*(b-j) + g[..., 2]*(c-k))*(u if i else 1-u)*(v if j else 1-v)*(w if k else 1-w)
    return r.astype(f4)
def fb3(P, f, n=5, k=.5, o=0.):
    t = 0; a = 1
    for i in range(n): t = t + a*pn3(P[0]*f+o+i*7.3, P[1]*f+o*1.7+i*3.1, P[2]*f-o+i*5.9); a *= k; f *= 2.03
    return t
MW, MH = 1536, 768; la = (np.arange(MH, dtype=f4)+.5)/MH*np.pi - np.pi/2; lo = np.arange(MW, dtype=f4)/(MW-1)*2*np.pi; lo, la = np.meshgrid(lo, la); P = (np.cos(la)*np.sin(lo), np.sin(la), np.cos(la)*np.cos(lo))
q = tuple(P[i] + .22*fb3(P, 1.7, 3, .5, 11+i*9) for i in range(3)); h = fb3(q, 1.25, 7, .54, 2.) + .04; cost = ss(-.012, .012, h); mont = fb3(q, 4.6, 5, .55, 31.); hum = fb3(P, 2.1, 4, .5, 57.); lat = np.abs(np.sin(la))
mar = mez(hx('#051a36'), hx('#0d5c7e'), ss(-.34, -.01, h)); mar = mez(mar, hx('#37a7ad'), ss(-.045, .0, h)*.75)
seco = ss(-.10, .30, -hum - .22*(lat > .62) + .55*np.exp(-((lat-.36)/.17)**2) - .25); tie = mez(hx('#25573f'), hx('#b08a55'), seco); tie = mez(tie, hx('#3d4a3c'), ss(.10, .38, h + .35*mont)*.65); tie = mez(tie, hx('#8d7f74'), ss(.24, .48, h + .45*mont)); tie *= (1 + .55*mont)[..., None]
M = mez(mar, tie, cost); hielo = ss(.925, .975, lat + .07*mont + .05*hum); M = mez(M, hx('#e9f2f8'), np.clip(hielo + ss(.42, .60, h + .5*mont)*.8, 0, 1))
w = tuple(P[i] + .42*fb3(P, 2.3, 4, .5, 71+i*13) for i in range(3)); nu = fb3((w[0], w[1]*1.9, w[2]), 2.3, 6, .56, 90.); nu = ss(.07, .52, nu + .16*np.exp(-((np.abs(la)-.85)/.25)**2) + .10*np.exp(-(la/.12)**2))
ci = ss(-.12, .34, fb3(P, 7.5, 3, .6, 121.))*ss(-.004, .02, h)*np.exp(-np.maximum(h-.05, 0)*5)*(1-hielo); r = np.random.default_rng(6); pt = np.zeros((MH, MW), f4); n = 26000; py = np.arccos(1-2*r.random(n))/np.pi*MH; px = r.random(n)*MW; pb = r.random(n)**2.5
for a, b, c in zip(px.astype(int), np.clip(py, 1, MH-2).astype(int), pb): v = ci[b, a]; v > .18 and pt.__setitem__((b, a), pt[b, a] + v*(c*1.6+.25))
ci = np.clip(desenfoque(pt, .75)*2.3 + desenfoque(pt, 2.6)*1.5 + ci*ss(.05, .5, desenfoque(pt, 7)*3)*.10, 0, 1)
u8 = lambda a: (np.clip(a, 0, 1)*255+.5).astype(np.uint8); Image.fromarray(np.vstack([u8(M), np.dstack([u8(nu), u8(ci), u8(nu*0)])])).save(D + '/capas.png'); print('planeta')
# ---------- cielo
W, H = int(1920*K), int(1080*K); yy, xx = (a/K for a in np.mgrid[0:H, 0:W].astype(f4)); R = Ruido(19); C = mez(hx('#04050c'), hx('#070a18'), ss(0, 1080, yy)); b = ((yy-250) + (xx-520)*.42)/250; via = np.exp(-b*b)*(.35 + 1.1*np.clip(R.fbm(xx/260, yy/200, 6)+.22, 0, 1)); pol = np.clip(R.fbm(xx/190+9, yy/150+4, 6)+.05, 0, 1)*np.exp(-(b/.62)**2)
C += (via*.17)[..., None]*hx('#5a6cc8') + (via*np.clip(R.fbm(xx/420+3, yy/330, 4)+.2, 0, 1)*.24)[..., None]*hx('#a04a9a'); C *= (1-.75*pol)[..., None]; est = np.zeros((H, W), f4); n = 5200; ex, ey = rng.random(n)*W, rng.random(n)*H
for a, b_, c in zip(ex.astype(int), ey.astype(int), rng.random(n)**7*2.4+.10): est[b_, a] += c*(.55 + .9*via[b_, a])
C += (est + desenfoque(est, 1.05*K)*2.1)[..., None]*np.array([.86, .93, 1], f4)
c = Lienzo(K); p = c.p
for x, y, s, col in ((214, 168, 15, '#bcd8ff'), (742, 118, 11, '#ffe6c8'), (1666, 214, 13, '#cfe4ff'), (436, 402, 9, '#ffd9d0'), (1102, 92, 8, '#cfe4ff')):
    for w_, al in ((s, .9), (s*.55, .9)): t = QPainterPath(); [(t.moveTo if i == 0 else t.lineTo)(QPointF(x + (w_ if i % 2 == 0 else w_*.10)*math.cos(i*math.pi/4), y + (w_ if i % 2 == 0 else w_*.10)*math.sin(i*math.pi/4))) for i in range(8)]; t.closeSubpath(); p.setBrush(qc(col, al)); p.drawPath(t)
C = sobre(C, c.fin())
# ---------- suelo lunar: lomas con cráteres, iluminadas desde el planeta (derecha) y desde el sol (izquierda, rasante)
x1 = np.arange(W, dtype=f4)/K; suelo = np.zeros((H, W), f4)
def loma(y0, amp, esc, sem, base, luz, det):
    global C, suelo
    q = Ruido(sem); cr = y0 + amp*q.fbm(x1/esc, 0*x1+.3, 5, .52) + 5*q.fbm(x1/46, 0*x1+2.7, 4); a = ss(-.7, .7, yy - cr[None, :]); d = np.maximum(yy - cr[None, :], 0); per = 1 + d/42; pr = np.log1p(np.maximum(yy - y0 + amp, 0)/70); al = 1.05*q.fbm(xx/120+sem, pr*4.6+sem, 4, .48) + .20*q.fbm(xx/21+3, pr*21+sem*2, 4, .55) + .045*q.fbm(xx/5+9, pr*70+sem, 2, .6)
    for i in range(int(26*det)):      # cráteres en perspectiva
        rr = np.random.default_rng(sem*100+i); cx = rr.uniform(-20, 1940); dd = rr.random()**1.3*235+5; cy = float(np.interp(cx, x1, cr)) + dd; ra = (7 + dd*.36)*(.35 + 1.5*rr.random()**2.2); e = np.hypot((xx-cx)/ra, (yy-cy)/(ra*.31)) + .10*q.fbm((xx-cx)/ra*1.6+i, (yy-cy)/ra*4, 3); s = (xx-cx)/ra; al += np.where(e < 1, -1.5*np.clip(1-e*e, 0, 1)**.8, 0)*ra/60 + np.exp(-((e-1.08)/.20)**2)*.42*ra/60
    gx = np.gradient(al, axis=1)*K*30; gy = np.gradient(al, axis=0)*K*11; l1 = np.clip(.40 + gx*.95 + gy*.55, .02, 1.7); l2 = np.clip(.24 - gx*.9 + gy*.5, 0, 1.6)
    t = hx(base)*(l1*1.0)[..., None] + hx(luz)*(l2*.42*np.exp(-((xx-1230)/760)**2))[..., None]; t *= (.40 + .60*np.exp(-d/150))[..., None]; bo = np.exp(-d/2.4)*.55; t += bo[..., None]*hx(luz)*(np.exp(-((xx-1230)/620)**2))[..., None]; C = mez(C, t, a); suelo = np.maximum(suelo, a)
loma(846, 50, 520, 5, '#8c8f9c', '#4fa0c8', .9); loma(934, 62, 430, 14, '#62656f', '#3a86ac', 1.2)
# ---------- el gato astronauta, de espaldas, sentado en la loma
gx, gy = 560, float(np.interp(560, x1, 934 + 62*Ruido(14).fbm(x1/430, 0*x1+.3, 5, .52) + 5*Ruido(14).fbm(x1/46, 0*x1+2.7, 4))) + 7; e = .92
som = np.exp(-(((xx-(gx-46))/92)**2 + ((yy-(gy+5))/10)**2))*suelo; C *= (1-.55*som)[..., None]
c = Lienzo(K); p = c.p; p.translate(gx, gy); p.scale(e, e); p.setBrush(qc('#0a0c14')); p.drawPath(cuerpo_gato()); p.setBrush(qc('#12151f')); p.drawRoundedRect(QRectF(-27, -128, 54, 66), 13, 13); p.setBrush(qc('#1c2130')); p.drawRoundedRect(QRectF(-20, -120, 40, 22), 6, 6); p.setBrush(qc('#ff7a5c')); p.drawEllipse(QPointF(-11, -80), 3.4, 3.4); p.setBrush(qc('#63e0c8')); p.drawEllipse(QPointF(11, -80), 3.4, 3.4); p.save(); p.translate(-1, -190); p.rotate(7); p.setBrush(qc('#0a0c14')); p.drawPath(cabeza_gato()); p.restore(); p.setBrush(qc('#222838')); p.drawRoundedRect(QRectF(-37, -154, 74, 15), 7, 7); ga = c.fin()
a = ga[..., 3]; rim = a*np.clip(desenfoque(1-a, 2.0*K)*2.2, 0, 1); lado = np.clip((xx-gx+26)/70, 0, 1); ga[..., :3] += (rim*lado*.95)[..., None]*hx('#7fd4ff') + (rim*(1-lado)*.22)[..., None]*hx('#ffe2b8'); C = sobre(C, ga)
c = Lienzo(K); p = c.p; p.translate(gx-1*e, gy-199*e); p.scale(e, e); g = QRadialGradient(QPointF(0, 0), 82); [g.setColorAt(a_, qc(b_, al)) for a_, b_, al in ((0, '#8fd0ff', .02), (.80, '#8fd0ff', .06), (.95, '#a8dcff', .26), (1, '#d8f0ff', .60))]; p.setBrush(QBrush(g)); p.drawEllipse(QPointF(0, 0), 80, 78); p.setBrush(Qt.BrushStyle.NoBrush); p.setPen(QPen(qc('#d8f0ff', .75), 1.6)); p.drawEllipse(QPointF(0, 0), 80, 78); p.setPen(QPen(qc('#ffffff', .80), 4.6, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)); p.drawArc(QRectF(-67, -65, 134, 130), 22*16, 34*16); p.setPen(QPen(qc('#ffffff', .45), 3, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)); p.drawArc(QRectF(-67, -65, 134, 130), 8*16, 8*16); p.setPen(QPen(qc('#ffd9a8', .30), 3.4, Qt.PenStyle.SolidLine, Qt.PenCapStyle.RoundCap)); p.drawArc(QRectF(-66, -64, 132, 128), 150*16, 44*16); C = sobre(C, c.fin())
C = pintura(np.clip(C, 0, 1.3), max(2, int(round(1.5*K))), .35); acabado(C, D + '/foto.png', brillo=.34, vin=.22, sat=1.05, r=16)
al = np.maximum(suelo, np.maximum(a, 0)); casco = ss(1.02, .98, np.hypot((xx-gx+1*e)/(80*e), (yy-gy+199*e)/(78*e))); Image.merge('RGB', [Image.fromarray(u8(v)).resize((960, 540), Image.LANCZOS) for v in (al, np.maximum(al, casco*.25), al*0)]).save(D + '/suelo.png'); print('gato en', gx, round(gy, 1))
