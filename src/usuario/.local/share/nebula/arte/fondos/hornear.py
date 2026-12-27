#!/usr/bin/env python3
"""Convierte un efecto de la tarjeta gráfica (.frag) en el formato que usa el escritorio (.qsb), con la biblioteca que ya trae Qt.
uso: hornear.py ENTRADA.frag SALIDA.qsb    («#incluir archivo» pega otro archivo)"""
import ctypes as C, os, re, sys
G = C.RTLD_GLOBAL; C.CDLL('libQt6Core.so.6', G); gui = C.CDLL('libQt6Gui.so.6', G); st = C.CDLL('libQt6ShaderTools.so.6', G)
class Arr(C.Structure): _fields_ = [('d', C.c_void_p), ('p', C.c_void_p), ('n', C.c_ssize_t)]      # así son por dentro QByteArray, QString y QList
VP = C.c_void_p
def f(lib, nombre, *args): x = getattr(lib, nombre); x.restype = None; x.argtypes = args; return x
nuevo = f(st, '_ZN12QShaderBakerC1Ev', VP); fuente = f(st, '_ZN12QShaderBaker15setSourceStringERK10QByteArrayN7QShader5StageERK7QString', VP, VP, C.c_int, VP)
gen = f(st, '_ZN12QShaderBaker19setGeneratedShadersERK5QListISt4pairIN7QShader6SourceE14QShaderVersionEE', VP, VP); var = f(st, '_ZN12QShaderBaker26setGeneratedShaderVariantsERK5QListIN7QShader7VariantEE', VP, VP)
hornea = f(st, '_ZN12QShaderBaker4bakeEv', VP, VP); error = f(st, '_ZNK12QShaderBaker12errorMessageEv', VP, VP); serie = f(gui, '_ZNK7QShader10serializedENS_23SerializedFormatVersionE', VP, VP, C.c_int)
def leer(ruta):
    d = os.path.dirname(os.path.abspath(ruta)); return re.sub(r'(?m)^#incluir (\S+)\s*$', lambda m: leer(os.path.join(d, m[1])), open(ruta).read())
def hornear(ent, sal, etapa=4):
    src = leer(ent).encode(); b = C.create_string_buffer(src, len(src)); a = Arr(None, C.addressof(b), len(src)); vacio = Arr(None, None, 0)
    yo = C.create_string_buffer(64); nuevo(yo); fuente(yo, C.byref(a), etapa, C.byref(vacio))
    vs = [(1, 100, 1), (1, 120, 0), (1, 150, 0), (1, 300, 1), (1, 330, 0)]; datos = (C.c_int * (3 * len(vs)))(*[x for v in vs for x in v]); l = Arr(None, C.addressof(datos), len(vs)); gen(yo, C.byref(l))
    uno = (C.c_int * 1)(0); lv = Arr(None, C.addressof(uno), 1); var(yo, C.byref(lv)); r = C.create_string_buffer(64); hornea(r, yo)
    e = Arr(); error(C.byref(e), yo)
    if e.n: print('ERROR', C.string_at(e.p, e.n * 2).decode('utf-16-le')); return False
    q = Arr(); serie(C.byref(q), r, 0); open(sal, 'wb').write(C.string_at(q.p, q.n)); print(os.path.basename(sal), q.n, 'bytes'); return True
if __name__ == '__main__': sys.stdout.flush(); ok = hornear(sys.argv[1], sys.argv[2]); sys.stdout.flush(); os._exit(0 if ok else 1)
