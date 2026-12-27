#!/usr/bin/env python3
"""aprende.py LISTA.txt SALIDA : (con sudo) de los archivos de LISTA.txt (una ruta por línea, tal como los abre el programa) anota qué trozos hay ahora en memoria.
Modo de uso: abrir las apps, recoger sus rutas con «strace -f -e trace=openat,execve» y correr esto. La salida es ~/.local/share/nebula/precarga.lista"""
import ctypes, os, sys
L = ctypes.CDLL(None); L.mmap.restype = ctypes.c_void_p; L.mmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_long]
L.mincore.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_char_p]; L.munmap.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
sal = []; tot = 0
for r in dict.fromkeys(l.rstrip('\n') for l in open(sys.argv[1])):
    try: f = os.open(r, os.O_RDONLY)
    except OSError: continue
    n = os.fstat(f).st_size; k = (n + 4095) // 4096
    if n:
        a = L.mmap(None, n, 1, 1, f, 0); v = ctypes.create_string_buffer(k); L.mincore(a, n, v); L.munmap(a, n); b = [x & 1 for x in v.raw[:k]]; i = 0; t = []
        while i < k:
            if b[i]:
                j = i
                while j < k and any(b[j:j + 32]): j += 1          # junta trozos cercanos: se descomprimen de 128 KB en 128 KB
                t.append((i, j)); i = j
            else: i += 1
        if t: sal.append('%s\t%d\t%s' % (r, n, ','.join('%d-%d' % x for x in t))); tot += sum(y - x for x, y in t) * 4096
    os.close(f)
open(sys.argv[2], 'w').write('\n'.join(sal) + '\n'); print('%d archivos, %.0f MB' % (len(sal), tot / 1e6))
