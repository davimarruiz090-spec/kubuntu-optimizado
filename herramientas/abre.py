#!/usr/bin/env python3
"""abre.py ETIQUETA ORDEN... : abre un programa en la pantalla de ensayo y mide hasta que queda quieto (ni procesador ni disco): segundos y trabajo del procesador"""
import sys,os,time,re,subprocess as sp
et,cmd=sys.argv[1],sys.argv[2:]; u='nebula-abre-%d'%os.getpid()
S='/tmp/nebula-ensayo/banco'
e={'HOME':os.environ['HOME'],'USER':os.environ['USER'],'PATH':os.environ['PATH'],'LANG':os.environ.get('LANG','C.UTF-8'),'XDG_RUNTIME_DIR':'/run/user/%d'%os.getuid(),'WAYLAND_DISPLAY':'wayland-9','QT_QPA_PLATFORM':'wayland','XDG_CONFIG_HOME':S+'/cfg','XDG_CACHE_HOME':S+'/cache','XDG_DATA_HOME':S+'/data','XDG_STATE_HOME':S+'/state','DBUS_SYSTEM_BUS_ADDRESS':'unix:path=/nonexistent','XDG_MENU_PREFIX':'plasma-','XDG_CURRENT_DESKTOP':'KDE','KDE_FULL_SESSION':'true','KDE_SESSION_VERSION':'6'}
d=[l for l in open(S+'/env').read().split('\0') if l.startswith('DBUS_SESSION')][0].split('=',1); e[d[0]]=d[1]
r=sp.run(['systemctl','--user','show','-P','ControlGroup','app.slice'],capture_output=True,text=True).stdout.strip(); C='/sys/fs/cgroup%s/%s.scope'%(r,u)
t0=time.time(); p=sp.Popen(['systemd-run','--user','--scope','-q','--slice=app.slice','--unit='+u,'env','-i']+['%s=%s'%x for x in e.items()]+cmd,stdout=sp.DEVNULL,stderr=sp.DEVNULL)
def m():
    try: return int(re.search(r'usage_usec (\d+)',open(C+'/cpu.stat').read())[1])/1e6, int(re.search(r'some.*total=(\d+)',open(C+'/io.pressure').read())[1])/1e6
    except (OSError,TypeError): return None
ult=t0; a=None; H=[]
while time.time()-t0<60:
    time.sleep(.1); x=m()
    if x is None: continue
    H.append((time.time(),)+x)
    if len(H)>10:
        o=H[-11]
        if x[0]-o[1]>.04 or x[1]-o[2]>.02: ult=time.time()
        elif time.time()-ult>1.6 and time.time()-t0>2.5: break
x=m() or (0,0); io=x[1]
print('%-34s %5.1f s hasta quedar listo | procesador %4.1f s | esperando al disco %4.1f s'%(et,ult-t0-1.0,x[0],io),flush=True)
sp.run(['systemctl','--user','stop',u+'.scope'],stderr=sp.DEVNULL)
