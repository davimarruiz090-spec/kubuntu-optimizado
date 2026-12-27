#!/usr/bin/env python3
"""ratón y teclado del ensayo: raton.py ORDEN... ; órdenes: mover X Y | clic X Y | derecho X Y | rueda N | tecla COD | escribir TXT | espera S | foto RUTA [x y w h]"""
import socket, struct, sys, os, time, threading
R = os.environ['XDG_RUNTIME_DIR']; s = socket.socket(socket.AF_UNIX); s.connect(R + '/' + os.environ.get('WAYLAND_DISPLAY', 'wayland-9'))
def env(o, op, d=b''): s.sendall(struct.pack('<II', o, ((8+len(d)) << 16) | op) + d)
def cad(t): b = t.encode()+b'\0'; return struct.pack('<I', len(b)) + b + b'\0'*(-len(b) % 4)
fx = lambda v: struct.pack('<i', int(round(v*256)))
env(1, 1, struct.pack('<I', 2)); env(1, 0, struct.pack('<I', 3)); buf = b''; glob = {}; fin = False
while not fin:
    buf += s.recv(65536)
    while len(buf) >= 8:
        o, x = struct.unpack('<II', buf[:8]); n = x >> 16; op = x & 0xffff
        if len(buf) < n: break
        d = buf[8:n]; buf = buf[n:]
        if o == 2 and op == 0: nm, l = struct.unpack('<II', d[:8]); i = d[8:8+l-1].decode(); v = struct.unpack('<I', d[8+((l+3)//4)*4:][:4])[0]; glob[i] = (nm, v)
        if o == 3: fin = True
nm, v = glob['org_kde_kwin_fake_input']; v = min(v, 4); env(2, 0, struct.pack('<I', nm) + cad('org_kde_kwin_fake_input') + struct.pack('<II', v, 4)); env(4, 0, cad('ensayo') + cad('prueba'))
threading.Thread(target=lambda: [None for _ in iter(lambda: s.recv(65536), b'')], daemon=True).start()
def mover(x, y): env(4, 9, fx(x) + fx(y)); time.sleep(.03)
def boton(b): env(4, 2, struct.pack('<II', b, 1)); time.sleep(.06); env(4, 2, struct.pack('<II', b, 0)); time.sleep(.05)
def tecla(k): env(4, 10, struct.pack('<II', k, 1)); time.sleep(.02); env(4, 10, struct.pack('<II', k, 0)); time.sleep(.02)
K = {c: k for f, k0 in (('1234567890', 2), ('qwertyuiop', 16), ('asdfghjkl', 30), ('zxcvbnm', 44)) for k, c in enumerate(f, k0)}; K[' '] = 57
def foto(f, r=None):
    import dbus; from PIL import Image
    b = dbus.SessionBus(); o = dbus.Interface(b.get_object('org.kde.KWin', '/org/kde/KWin/ScreenShot2'), 'org.kde.KWin.ScreenShot2'); a, w = os.pipe(); t = []
    h = threading.Thread(target=lambda: t.append(b''.join(iter(lambda: os.read(a, 1 << 20), b'')))); h.start()
    m = o.CaptureWorkspace(dbus.Dictionary({'include-cursor': dbus.Boolean(False)}, signature='sv'), dbus.types.UnixFd(w)); os.close(w); h.join(8); W, H, st, fm = (int(m[k]) for k in ('width', 'height', 'stride', 'format'))
    im = Image.frombuffer('RGBA', (W, H), t[0], 'raw', 'RGBA' if fm in (16, 17, 18) else 'BGRA', st, 1).convert('RGB'); im = im.crop((r[0], r[1], r[0]+r[2], r[1]+r[3])) if r else im; im.save(f); print(f, im.size)
a = sys.argv[1:]; i = 0
def nums(n): 
    global i; r = [float(x) for x in a[i:i+n]]; i += n; return r
while i < len(a):
    c = a[i]; i += 1
    if c == 'mover': mover(*nums(2))
    elif c in ('clic', 'derecho'): p = nums(2); mover(p[0]-3, p[1]-2); mover(*p); time.sleep(.12); boton(0x110 if c == 'clic' else 0x111)
    elif c == 'arrastra':
        p = nums(4); mover(p[0], p[1]); time.sleep(.1); env(4, 2, struct.pack('<II', 0x110, 1)); time.sleep(.08)
        for k in range(1, 13): mover(p[0]+(p[2]-p[0])*k/12, p[1]+(p[3]-p[1])*k/12)
        env(4, 2, struct.pack('<II', 0x110, 0)); time.sleep(.1)
    elif c == 'rueda': n = int(nums(1)[0]); [(env(4, 3, struct.pack('<I', 0) + fx(15 if n > 0 else -15)), time.sleep(.09)) for _ in range(abs(n))]
    elif c == 'tecla': tecla(int(nums(1)[0]))
    elif c == 'escribir': [tecla(K[x]) for x in a[i].lower()]; i += 1
    elif c == 'espera': time.sleep(nums(1)[0])
    elif c == 'foto':
        f = a[i]; i += 1; r = None
        if i+3 < len(a)+0 and all(x.lstrip('-').isdigit() for x in a[i:i+4]) and len(a[i:i+4]) == 4: r = [int(x) for x in a[i:i+4]]; i += 4
        foto(f, r)
time.sleep(.05)
