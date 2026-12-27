#!/usr/bin/env python3
"""Vídeo de muestra: muestra.py SALIDA.mp4 SEGUNDOS [ANCHO ALTO]"""
import sys, json, subprocess; import numpy as np; from PIL import Image; import ritmo as r
W, H = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (1920, 1080); A = min((100, 125, 150, 200), key=lambda a: abs(a - H*.139)); D = f'letras/{A}/'; M = json.load(open(D+'medidas.json')); L = [np.asarray(Image.open(f'{D}l{i}.png').split()[3], np.float32)/255 for i in range(7)]; tot = M[-1]['x'] + M[-1]['w']; Y0 = round((H - M[0]['h'])/2)
def cuadro(t):
    C = np.zeros((H, W), np.float32); k, m, s, b = r.estado(t); x0 = round((W - M[0]['w'])/2 + ((W - tot)/2 - (W - M[0]['w'])/2)*m)
    x = x0 + M[0]['x']      # cada letra asoma desde detrás de la anterior y empuja a las siguientes: la palabra se despliega sin huecos
    for i, a in enumerate(L):
        w = a.shape[1]; v = int(round(w*s[i])) if i else w; sig = (M[i+1]['x'] - M[i]['x']) if i < 6 else 0
        if v >= 1: q = a[:, w-v:]*b[i]*(k if i == 0 else 1); y = Y0 + M[i]['y']; xi = int(round(x)); C[y:y+q.shape[0], xi:xi+v] = np.maximum(C[y:y+q.shape[0], xi:xi+v], q)
        x += sig*s[i]
    return (C*255+.5).astype(np.uint8)
if __name__ == '__main__':
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'gray', '-s', f'{W}x{H}', '-r', '50', '-i', '-', '-c:v', 'libx264', '-crf', '16', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', sys.argv[1]], stdin=subprocess.PIPE)
    for n in range(int(float(sys.argv[2])*50)): p.stdin.write(cuadro(n/50).tobytes())
    p.stdin.close(); p.wait(); print('palabra completa a los', round(r.FIN, 2), 's')
