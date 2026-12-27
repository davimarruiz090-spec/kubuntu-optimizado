#!/usr/bin/env python3
"""Letras de «Kubuntu» para el arranque: Inter Display Black, con sus esquinas rectas (así la eligió la persona). Guarda una imagen por letra (blanco sobre transparente)
y medidas.json con su sitio.   uso: letras.py CARPETA ALTO_DE_LA_K [suavizado 0-1]"""
import os, sys, json; os.environ['QT_QPA_PLATFORM'] = 'offscreen'
import numpy as np
from PIL import Image, ImageFilter
from PyQt6.QtGui import QGuiApplication, QImage, QPainter, QFont, QPainterPath, QColor, QTransform, QFontMetricsF
from PyQt6.QtCore import QPointF, Qt
app = QGuiApplication(sys.argv[:1])
def letras(alto, suave=.5, ss=6, aire=.018):
    """[(letra, imagen L, x, y)] con el origen en la esquina superior izquierda de la K"""
    f = QFont('Inter Display'); f.setWeight(QFont.Weight.Black); f.setPixelSize(1000); f.setHintingPreference(QFont.HintingPreference.PreferNoHinting); fm = QFontMetricsF(f); cam = []; x = 0
    for i, c in enumerate('Kubuntu'):
        p = QPainterPath(); p.addText(QPointF(0, 0), f, c); b = p.boundingRect(); cam.append((c, p, b))
    H = cam[0][2].height(); k = alto*ss/H; out = []; pos = 0; prev = None
    T = 'Kubuntu'
    for i, (c, p, b) in enumerate(cam):
        if i: pos += fm.horizontalAdvance(T[:i+1]) - fm.horizontalAdvance(T[:i]) if False else 0
        x0 = fm.horizontalAdvance(T[:i]) + aire*1000*i; m = int(alto*ss*.12); w, h = int(b.width()*k) + 2*m, int(b.height()*k) + 2*m; im = QImage(w, h, QImage.Format.Format_Grayscale8); im.fill(0); q = QPainter(im); q.setRenderHint(QPainter.RenderHint.Antialiasing); q.setPen(Qt.PenStyle.NoPen); q.setBrush(QColor('white')); t = QTransform(); t.translate(m, m); t.scale(k, k); t.translate(-b.left(), -b.top()); q.drawPath(t.map(p)); q.end()
        g = Image.frombuffer('L', (w, h), im.constBits().asstring(im.sizeInBytes()), 'raw', 'L', im.bytesPerLine(), 1)
        if suave > 0: r = alto*ss*.045*suave; a = np.asarray(g.filter(ImageFilter.GaussianBlur(r)), np.float32)/255; g = Image.fromarray((np.clip((a-.5)*14+.5, 0, 1)*255).astype(np.uint8))      # difuminar y volver a cortar redondea las esquinas
        X, Y = ((x0 + b.left())*k - m)/ss, ((b.top() - cam[0][2].top())*k - m)/ss; fx, fy = X - np.floor(X), Y - np.floor(Y); L = Image.new('L', (int(np.ceil(w/ss + 1))*ss, int(np.ceil(h/ss + 1))*ss)); L.paste(g, (int(round(fx*ss)), int(round(fy*ss)))); out.append((c, L.resize((L.width//ss, L.height//ss), Image.LANCZOS), int(np.floor(X)), int(np.floor(Y))))
    x0 = out[0][2] + (np.asarray(out[0][1]) > 8).any(0).argmax(); y0 = out[0][3] + (np.asarray(out[0][1]) > 8).any(1).argmax(); return [(c, i, x-x0, y-y0) for c, i, x, y in out]
if __name__ == '__main__':
    D, A = sys.argv[1], int(sys.argv[2]); s = float(sys.argv[3]) if len(sys.argv) > 3 else .5; os.makedirs(D, exist_ok=True); L = letras(A, s); M = []
    for n, (c, i, x, y) in enumerate(L): bb = i.getbbox(); i = i.crop(bb); Image.merge('RGBA', [Image.new('L', i.size, 255)]*3 + [i]).save(f'{D}/l{n}.png', optimize=True); M.append(dict(letra=c, x=int(x+bb[0]), y=int(y+bb[1]), w=i.width, h=i.height))
    json.dump(M, open(D + '/medidas.json', 'w')); print(M[0], 'ancho total', M[-1]['x'] + M[-1]['w'])
