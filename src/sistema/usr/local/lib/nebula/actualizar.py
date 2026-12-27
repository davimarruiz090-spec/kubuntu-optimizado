#!/usr/bin/python3
"""Actualizador automático de Nébula: sistema (apt), aplicaciones de Discover (flatpak) y snaps.
  actualizar.py            lo llama el reloj cada 20 minutos; solo trabaja una vez al día y cuando no molesta
  actualizar.py --ahora    lo pide la persona con el botón «Buscar ahora»
Nunca toca el núcleo ni desinstala nada: esta PC arranca desde una USB y el núcleo se lee de su parte fija."""
import fcntl, glob, json, os, pwd, re, signal, subprocess, sys, time
DIR = '/var/lib/nebula-actualizar'; EST = DIR + '/estado.json'; PED = DIR + '/pedidos'; AHORA = '--ahora' in sys.argv
CADA = 20 * 3600; SIN_FALTA = 72 * 3600; DURMIENDO = 120
try: YO = pwd.getpwuid(1000)
except KeyError: YO = None
hijo = None; parar = False
def leer():
    try: return json.load(open(EST))
    except Exception: return {}
E = leer(); ARR = open('/proc/sys/kernel/random/boot_id').read().strip()
def guardar(**k):
    E.update(k); E['pausa'] = os.path.lexists(PED + '/pausa'); t = EST + '.tmp'
    with open(t, 'w') as f: json.dump(E, f, ensure_ascii=False, indent=1)
    os.chmod(t, 0o644); os.replace(t, EST)
def di(*a): print(*a, flush=True)
def corre(*c, tope=600, env=None):
    """ejecuta sin pasar por la consola; si apagan la PC a mitad, deja terminar lo que se esté instalando"""
    global hijo
    hijo = subprocess.Popen(c, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace', env={**os.environ, 'LC_ALL': 'C.UTF-8', 'DEBIAN_FRONTEND': 'noninteractive', **(env or {})})
    try: s, _ = hijo.communicate(timeout=tope); r = hijo.returncode
    except subprocess.TimeoutExpired: hijo.terminate(); s, _ = hijo.communicate(); r = 124
    hijo = None; return r, s
def fin(*_):
    global parar
    parar = True
    if hijo: hijo.terminate()            # unattended-upgrade, flatpak y snap cierran bien el paso en curso
signal.signal(signal.SIGTERM, fin)
def persona(*c, tope=60):
    if not YO: return 1, ''
    r = f'/run/user/{YO.pw_uid}'; return corre('runuser', '-u', YO.pw_name, '--', 'env', 'HOME=' + YO.pw_dir, 'XDG_RUNTIME_DIR=' + r, f'DBUS_SESSION_BUS_ADDRESS=unix:path={r}/bus', 'WAYLAND_DISPLAY=wayland-0', *c, tope=tope)
def aviso(titulo, texto): persona('notify-send', '-a', 'Actualizaciones', '-i', 'system-software-update', titulo, texto)
# ---------------- ¿es buen momento?
JUEGO = re.compile(r'steamapps/common/|SteamLaunch|net\.minecraft|mcpelauncher-client|gamescope|wine(64)?-preloader|retroarch')
def jugando():
    for p in glob.glob('/proc/[0-9]*/cmdline'):
        try:
            if os.stat(p).st_uid >= 1000 and JUEGO.search(open(p, 'rb').read().replace(b'\0', b' ').decode(errors='replace')): return True
        except OSError: pass
    return False
def viendo():
    """¿algún programa pide que no se apague la pantalla (un vídeo, una llamada)? Claude lo pide siempre que trabaja, así que no cuenta"""
    r, s = persona('busctl', '--user', 'call', 'org.kde.Solid.PowerManagement', '/org/kde/Solid/PowerManagement/PolicyAgent', 'org.kde.Solid.PowerManagement.PolicyAgent', 'ListInhibitions', tope=20)
    quien = re.findall(r'"((?:[^"\\]|\\.)*)"', s)[::2] if not r else []; return any('claude' not in q.lower() for q in quien)
def red():
    r, s = corre('nmcli', '-t', '-f', 'STATE,CONNECTIVITY', 'general', tope=20)
    if r or not re.match(r'connected.*:full', s): return 'Sin Internet'
    r, s = corre('busctl', 'get-property', 'org.freedesktop.NetworkManager', '/org/freedesktop/NetworkManager', 'org.freedesktop.NetworkManager', 'Metered', tope=20)
    return 'La conexión tiene datos limitados' if s.split()[-1:] in (['1'], ['3']) and not AHORA else ''
def espacio(): v = os.statvfs('/'); return v.f_bavail * v.f_frsize / 1e9
# ---------------- qué cambió, con nombres que se entiendan
def tabla(*c, campos=2):
    r, s = corre(*c, tope=120); d = {}
    for l in s.splitlines() if not r else []:
        x = l.split('\t') if '\t' in l else l.split()
        if len(x) >= campos: d[x[0]] = x[1:]
    return d
def debs(): return tabla('dpkg-query', '-W', '-f=${binary:Package}\t${Version}\n')
def flats(): return tabla('flatpak', 'list', '--system', '--columns=ref,active,name')
def nombre_deb(p):
    r, s = corre('dpkg', '-L', p, tope=20)
    for f in sorted(x for x in s.splitlines() if re.match(r'/usr/share/applications/[^/]+\.desktop$', x)):
        try: t = open(f, errors='replace').read().split('\n[Desktop Action')[0]
        except OSError: continue
        if re.search(r'^NoDisplay=true', t, re.M | re.I): continue
        m = re.search(r'^Name\[es\]=(.+)$', t, re.M) or re.search(r'^Name=(.+)$', t, re.M)
        if m: return m[1].strip()
    return None
def distintos(a, b): return [k for k in b if k in a and a[k][:1] != b[k][:1]] + [k for k in b if k not in a]
# ---------------- los tres pasos
def sistema():
    corre('dpkg', '--configure', '-a', tope=1800)                       # por si un apagón dejó algo a medias
    r, s = corre('apt-get', 'update', '-q', '-o', 'DPkg::Lock::Timeout=300', '-o', 'Acquire::Retries=3', tope=900); di(s[-600:])
    if r: raise RuntimeError('No pude revisar las novedades del sistema')
    a = debs(); guardar(fase='instalando', motivo='Sistema y programas')
    r, s = corre('unattended-upgrade', '-v', tope=3 * 3600, env={'APT_CONFIG': '/usr/local/lib/nebula/apt.conf'}); di(s[-3000:])
    if r and not parar: raise RuntimeError('El sistema no pudo terminar de actualizarse')
    n = distintos(a, debs()); apps = [x for x in dict.fromkeys(filter(None, map(nombre_deb, n[:150])))]
    fuerte = any(re.match(r'(plasma-|kwin|libkwin|libqt6(core|gui|qml|quick)|kf6-|libkf6|mesa-|libgl1-mesa|libc6|systemd|dbus|sddm|xwayland|firmware|linux-firmware)', p) for p in n)
    return apps, len(n), fuerte or os.path.exists('/run/reboot-required')
def tiendas():
    r, s = corre('flatpak', 'remote-ls', '--system', '--updates', '--columns=ref', tope=300)
    if r or not s.strip(): return [], 0
    a = flats(); guardar(fase='instalando', motivo='Aplicaciones de Discover')
    r, s = corre('flatpak', 'update', '--system', '-y', '--noninteractive', tope=2 * 3600); di(s[-1500:])
    b = flats(); n = distintos(a, b); return [b[k][1] for k in n if len(b[k]) > 1 and k.startswith('app/') or (len(b[k]) > 1 and not re.match(r'(org\.freedesktop|org\.kde\.(Platform|KStyle)|org\.gnome\.Platform|org\.gtk)', k))], len(n)
def instantaneas():
    r, s = corre('snap', 'refresh', '--list', tope=300); l = [x.split()[0] for x in s.splitlines()[1:] if x.split()] if not r and 'Name' in s.split('\n')[0] else []
    hechos, abiertos = [], []
    for x in l:
        if parar or (jugando() and not AHORA): break
        guardar(fase='instalando', motivo=x.replace('-', ' ').capitalize()); r, s = corre('snap', 'refresh', x, tope=3600); di(x, r, s[-300:])
        (abiertos if 'running' in s else hechos if not r else []).append(x)
    return [x.replace('-', ' ').capitalize() for x in hechos if not re.match(r'(core\d*|bare|snapd|gnome-|gtk-|icon-|mesa-|kf\d)', x)], len(hechos), [x.capitalize() for x in abiertos]
def main():
    if os.path.lexists(PED + '/ahora'): os.unlink(PED + '/ahora')
    cerrojo = open('/run/nebula-actualizar.lock', 'w')
    try: fcntl.flock(cerrojo, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError: return di('ya hay una revisión en marcha')
    if E.get('arranque') != ARR: guardar(arranque=ARR, reinicio=False, fase='reposo', intento=0)       # se encendió de nuevo: lo pendiente ya quedó aplicado
    elif E.get('fase') != 'reposo' or E.get('pausa') != os.path.lexists(PED + '/pausa'): guardar(fase='reposo')
    if not AHORA:
        if E['pausa']: return
        hace = time.time() - E.get('ultima', 0)
        if hace < CADA or time.time() - E.get('intento', 0) < 3 * 3600 or float(open('/proc/uptime').read().split()[0]) < 600: return
        if jugando(): return di('hay un juego abierto: otro momento')
    m = red() or ('Queda poco espacio en la USB' if espacio() < 4 else '')
    if m: di(m); return guardar(resultado='error', motivo=m) if AHORA or espacio() < 4 else None
    if not AHORA and hace < SIN_FALTA and (viendo() or persona('/usr/local/lib/nebula/quieto.py', str(DURMIENDO), tope=DURMIENDO + 30)[0]): return di('la PC está en uso: espero')
    guardar(fase='buscando', motivo='', intento=time.time()); nombres, n, rei, falla, abiertos = [], 0, False, '', []
    try:
        for paso in (sistema, tiendas, instantaneas):
            if parar or (jugando() and not AHORA): falla = falla or 'pausado'; break
            try:
                r = paso(); nombres += r[0]; n += r[1]
                if paso is sistema: rei = r[2]
                if paso is instantaneas: abiertos = r[2]
            except Exception as x: di('fallo:', x); falla = str(x)
            guardar(fase='buscando', motivo='')
        nombres = list(dict.fromkeys(nombres)); cambios = E.get('cambios', [])
        if n: cambios = ([{'fecha': time.time(), 'n': n, 'nombres': nombres[:6] or ['Piezas internas del sistema']}] + cambios)[:12]
        ok = not falla; guardar(cambios=cambios, reinicio=E.get('reinicio', False) or rei, resultado='ok' if ok else 'pospuesto' if falla == 'pausado' else 'error', motivo='' if ok or falla == 'pausado' else falla, fallos=0 if ok else E.get('fallos', 0) + (falla != 'pausado'), pendientes=abiertos, **({'ultima': time.time(), 'intento': 0} if ok else {}))
        di(f'actualizados: {n}; {nombres}; reinicio: {rei}; fallo: {falla or "no"}; abiertos: {abiertos}')
        if nombres or rei: aviso('Tu PC está al día', (', '.join(nombres[:4]) if nombres else 'Mejoras internas del sistema') + (' y más' if len(nombres) > 4 else '') + ('. Se termina de aplicar la próxima vez que enciendas.' if rei else '.'))
        elif falla and falla != 'pausado' and E['fallos'] == 3: aviso('No pude actualizar', falla + '. Lo seguiré intentando.')
    finally: guardar(fase='reposo')
main()
