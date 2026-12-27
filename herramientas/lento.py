import sys, runpy, time, threading
S='/tmp/nebula-ensayo/'
lado, pos, n = sys.argv[1], float(sys.argv[2]), int(sys.argv[3])
sys.argv = ['raton.py', 'mover', '960', '500']; g = runpy.run_path(S+'raton.py'); foto = g['foto']
def ya(a, b): g['env'](4, 9, g['fx'](a) + g['fx'](b)); time.sleep(.01)
P = (lambda d: (pos, 1079-d)) if lado == 'abajo' else (lambda d: (pos, d))
time.sleep(4)
for d in range(200, 0, -14): ya(*P(d))
fin = False
def empuja():
    k = 0
    while not fin: k += 1; x, y = P(0); ya(x + k % 3, y)
h = threading.Thread(target=empuja); h.start(); t = time.time()
for i in range(n): foto(f'{S}l{i}.png'); print(round((time.time()-t)*1000), 'ms')
fin = True; h.join()
for d in range(0, 300, 14): ya(*P(d))
ya(960, 500); t = time.time()
for i in range(n): foto(f'{S}m{i}.png'); print('fuera', round((time.time()-t)*1000), 'ms'); time.sleep(.15)
time.sleep(1)
