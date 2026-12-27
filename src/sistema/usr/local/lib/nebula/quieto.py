#!/usr/bin/python3
"""quieto.py SEGUNDOS: sale con 0 si nadie toca el ratón ni el teclado durante ese tiempo, y con 1 si alguien usa la PC.
Solo mira el ratón y el teclado; los programas que piden mantener la pantalla encendida los revisa actualizar.py."""
import os, select, socket, struct, sys, time
seg = int(sys.argv[1]); s = socket.socket(socket.AF_UNIX); R = os.environ.get('XDG_RUNTIME_DIR', '/run/user/%d' % os.getuid())
nombres = [os.environ.get('WAYLAND_DISPLAY', ''), 'wayland-0', 'wayland-1']
for n in nombres:
    try: s.connect(os.path.join(R, n)); break
    except OSError: continue
else: sys.exit(0)                                   # no hay escritorio abierto: nadie la está usando
def env(o, op, d=b''): s.sendall(struct.pack('<II', o, ((8 + len(d)) << 16) | op) + d)
def cad(t): b = t.encode() + b'\0'; return struct.pack('<I', len(b)) + b + b'\0' * (-len(b) % 4)
def mensajes(hasta):
    global buf
    while True:
        while len(buf) >= 8:
            o, x = struct.unpack('<II', buf[:8]); n = x >> 16
            if len(buf) < n: break
            d, buf = buf[8:n], buf[n:]; yield o, x & 0xffff, d
        falta = hasta - time.monotonic()
        if falta <= 0 or not select.select([s], [], [], falta)[0]: return
        t = s.recv(65536)
        if not t: return
        buf += t
buf = b''; g = {}; ver = {}
env(1, 1, struct.pack('<I', 2)); env(1, 0, struct.pack('<I', 3))
for o, op, d in mensajes(time.monotonic() + 5):
    if o == 2 and op == 0: nm, l = struct.unpack('<II', d[:8]); g[d[8:8 + l - 1].decode()] = nm; ver[d[8:8 + l - 1].decode()] = struct.unpack('<I', d[8 + ((l + 3) // 4) * 4:][:4])[0]
    if o == 3: break
if 'ext_idle_notifier_v1' not in g or 'wl_seat' not in g: sys.exit(1)
env(2, 0, struct.pack('<I', g['wl_seat']) + cad('wl_seat') + struct.pack('<II', 1, 4))
env(2, 0, struct.pack('<I', g['ext_idle_notifier_v1']) + cad('ext_idle_notifier_v1') + struct.pack('<II', min(2, ver['ext_idle_notifier_v1']), 5))
env(5, 2 if ver['ext_idle_notifier_v1'] >= 2 else 1, struct.pack('<III', 6, seg * 1000, 4))
for o, op, d in mensajes(time.monotonic() + seg + 5):
    if o == 6 and op == 0: sys.exit(0)
sys.exit(1)
