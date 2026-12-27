"""mira.py PREFIJO SEGUNDOS CADA : fotos de la máquina simulada; guarda las que cambian y dice si la palabra está centrada"""
import socket, sys, time, hashlib
from PIL import Image
V=__import__('os').environ['V']+'/'; pre, seg, cada = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]); s = socket.socket(socket.AF_UNIX)
T=lambda:int(open('/sys/class/thermal/thermal_zone2/temp').read())//1000
for i in range(80):
    try: s.connect(V+'mon.sock'); break
    except OSError: time.sleep(.25)
s.settimeout(8); s.recv(4096); t0 = time.time(); n = 0; ant = ''
while time.time()-t0 < seg:
    f = V+'p.ppm'; s.sendall(f'screendump {f}\n'.encode()); b = b''
    while b'(qemu)' not in b[-10:]: b += s.recv(4096)
    try: im = Image.open(f).convert('L'); im.load()
    except Exception: continue
    if T() >= 78: print('corte por calor', T()); break
    h = hashlib.md5(im.tobytes()).hexdigest()
    if h != ant:
        c = im.point(lambda v: 255 if v > 24 else 0).getbbox(); im.save(f'{V}{pre}{n:03}.png')
        print(f'{n:03} {time.time()-t0:6.1f}s {im.size} {c} ' + (f'centro {100*(c[0]+c[2])/2/im.size[0]:.1f} % x {100*(c[1]+c[3])/2/im.size[1]:.1f} %' if c else 'negro') + f'  {T()} grados', flush=True); n += 1; ant = h
    time.sleep(cada)
