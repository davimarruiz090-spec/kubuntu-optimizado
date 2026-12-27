#!/usr/bin/env python3
"""calor.py [SEGUNDOS]: cuanto y a que velocidad se calienta el procesador con un esfuerzo corto. Para solo si llega a 84 grados."""
import subprocess as sp, sys, time, glob
Z=[z for z in glob.glob('/sys/class/thermal/thermal_zone*') if open(z+'/type').read().strip()=='x86_pkg_temp'][0]+'/temp'
R='/sys/class/powercap/intel-rapl:0/energy_uj'
T=lambda:int(open(Z).read())/1000
J=lambda:int(open(R).read())/1e6
S=float(sys.argv[1]) if len(sys.argv)>1 else 8
D=[]; t0=time.time(); e0=J()
def mide(hasta,tope=None):
    while time.time()-t0<hasta:
        D.append((time.time()-t0,T(),J())); time.sleep(.1)
        if tope and D[-1][1]>=tope: return True
mide(5); P=[sp.Popen(['sha256sum','/dev/zero'],stdout=sp.DEVNULL) for _ in range(4)]
corte=mide(5+S,84); fin=time.time()-t0
for p in P: p.kill(); p.wait()
mide(fin+20)
def w(a,b):
    x=[d for d in D if a<=d[0]<=b]; return (x[-1][2]-x[0][2])/(x[-1][0]-x[0][0])
def en(t): return min(D,key=lambda d:abs(d[0]-t))[1]
rep=sum(d[1] for d in D if d[0]<4.9)/len([d for d in D if d[0]<4.9])
print('reposo: %.0f grados con %.1f W'%(rep,w(0,4.9))); print('esfuerzo: %.1f W%s'%(w(5.3,fin-.1),'  (cortado a 84 grados)' if corte else ''))
for s in (.3,.5,1,2,3,5,8):
    if 5+s<=fin: print('  a los %.1f s: %.0f grados (+%.0f)'%(s,en(5+s),en(5+s)-rep))
print('al parar (%.1f s de esfuerzo): %.0f grados'%(fin-5,en(fin-.05)))
for s in (.5,1,2,5,10,19): print('  %.1f s despues: %.0f grados'%(s,en(fin+s)))
print('salto rapido (1 s): %.2f grados por vatio'%((en(6)-rep)/(w(5.2,6.2)-w(0,4.9))))
