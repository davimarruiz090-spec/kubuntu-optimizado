#!/usr/bin/env python3
"""Hace la ficha corregida del monitor VGA (EPI2442).   uso: ficha.py ORIGINAL SALIDA
El monitor pide 1920x1080 a 173,0 MHz y la grafica de esta PC solo llega a 171,4 por VGA: el nucleo descarta esa senal y usa 1600x900,
que tiene los mismos tiempos que 1280x960 (108 MHz, 1800x1000) y el monitor la confunde: se ve estirada y corrida a la izquierda.
Aqui va la misma ficha con 170,5 MHz (59,1 Hz), la senal que ya usa el escritorio, y sin las dos entradas que estorban."""
import sys
b = bytearray(open(sys.argv[1], 'rb').read()); assert len(b) == 128 and sum(b) % 256 == 0 and b[113:120] == b'EPI2442', 'no es la ficha esperada'
assert b[54:56] == (17300).to_bytes(2, 'little'); b[54:56] = (17050).to_bytes(2, 'little')
for quita in (b'\xa9\xc0', b'\xd1\xc0'):      # 1600x900 (la confunde) y 1920x1080 a 60 (KDE la preferiria por ser mas rapida)
    p = [i for i in range(38, 54, 2) if b[i:i+2] == quita]; assert len(p) == 1; b[p[0]:p[0]+2] = b'\x01\x01'
b[127] = (-sum(b[:127])) % 256; open(sys.argv[2], 'wb').write(b); print('ficha lista')
