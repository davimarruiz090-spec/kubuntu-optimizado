"""mov.py: como raton.py pero con movimientos naturales; ordenes: ir X Y MS | pulsa | derecho | espera S | foto RUTA x y w h | doble"""
import sys, os
sys.argv=[sys.argv[0]]+sys.argv[1:]; A=sys.argv[1:]; sys.argv=sys.argv[:1]
exec(open('/tmp/nebula-ensayo/raton.py').read())
P=[960.,500.]
def ir(x,y,ms):
    n=max(1,int(ms/12)); x0,y0=P
    for k in range(1,n+1): env(4,9,fx(x0+(x-x0)*k/n)+fx(y0+(y-y0)*k/n)); time.sleep(.012)
    P[:]=[x,y]
i=0
while i<len(A):
    c=A[i]; i+=1
    if c=='en': P[:]=[float(A[i]),float(A[i+1])]; i+=2
    elif c=='ir': ir(float(A[i]),float(A[i+1]),float(A[i+2])); i+=3
    elif c=='empuja':
        n=int(float(A[i])/10); i+=1
        for j in range(n): env(4,9,fx(P[0]+(j%3))+fx(P[1])); time.sleep(.01)
    elif c=='pulsa': boton(0x110)
    elif c=='derecho': boton(0x111)
    elif c=='doble': boton(0x110); boton(0x110)
    elif c=='espera': time.sleep(float(A[i])); i+=1
    elif c=='foto': foto(A[i],[int(v) for v in A[i+1:i+5]]); i+=5
time.sleep(.05)
