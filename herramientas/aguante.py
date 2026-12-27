# aguante.py SEGUNDOS (con sudo): prueba de calor larga; 4 hilos a tope, corte a 80 grados y 90 s de enfriado. La corta es arte/arranque/senal/calor.py
import subprocess as sp, time, glob, sys
Z=[z for z in glob.glob('/sys/class/thermal/thermal_zone*') if open(z+'/type').read().strip()=='x86_pkg_temp'][0]+'/temp'
T=lambda:int(open(Z).read())/1000
J=lambda:int(open('/sys/class/powercap/intel-rapl:0/energy_uj').read())/1e6
F=lambda:sum(int(open(f).read()) for f in glob.glob('/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq'))/4e3
fr=lambda:sum(int(open(f).read()) for f in glob.glob('/sys/devices/system/cpu/cpu*/thermal_throttle/*throttle_count'))
S,TOPE,ENFRIA=int(sys.argv[1]),80,90
fr0=fr(); D=[]; t0=time.time(); j=J(); a=t0
def paso(fase):
    global j,a
    time.sleep(1); b=time.time(); k=J(); D.append((fase,b-t1,T(),(k-j)/(b-a),F())); j,a=k,b
t1=time.time()
for _ in range(10): paso('reposo')
P=[sp.Popen(['sha256sum','/dev/zero'],stdout=sp.DEVNULL) for _ in range(4)]
t1=time.time(); corte=False
try:
    while time.time()-t1<S:
        paso('tope')
        if D[-1][2]>=TOPE: corte=True; break
finally:
    for p in P: p.kill(); p.wait()
fin=time.time()-t1; t1=time.time()
for _ in range(ENFRIA): paso('frio')
m=lambda f,x,y,i:(lambda v:sum(v)/len(v) if v else float('nan'))([d[i] for d in D if d[0]==f and x<=d[1]<=y])
print('reposo: %.0f grados con %.1f W'%(m('reposo',0,99,2),m('reposo',0,99,3)))
for s in (5,10,20,30,45,60,90,120,150,180):
    if s<=fin+1: print('  a tope %3d s: %.1f grados | %.1f W | %.0f MHz'%(s,m('tope',s-3,s+.6,2),m('tope',s-3,s+.6,3),m('tope',s-3,s+.6,4)))
print('maximo: %.0f grados | duro %.0f s%s | frenadas por calor: %d'%(max(d[2] for d in D if d[0]=='tope'),fin,' (CORTADA en %d)'%TOPE if corte else '',fr()-fr0))
for s in (5,15,30,60,90): print('  %2d s despues: %.0f grados con %.1f W'%(s,m('frio',s-3,s+.6,2),m('frio',s-3,s+.6,3)))
