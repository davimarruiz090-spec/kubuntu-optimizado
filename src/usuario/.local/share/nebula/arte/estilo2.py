#!/usr/bin/env python3
"""Tema de Plasma «Nebula2»: el de Nébula, con los iconos del dock marcados por un punto junto al borde de la pantalla.
Antes hay que ejecutar estilo.py, que crea la base «Nebula» (se puede borrar después)."""
import os, shutil
D = os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share')
exec(open(os.path.join(D, 'nebula/arte/estilo.py')).read().split('# ---------------- tema de Plasma')[0])
T = D + '/plasma/desktoptheme/Nebula2'; shutil.rmtree(T, ignore_errors=True); shutil.copytree(D + '/plasma/desktoptheme/Nebula', T)
def pieza(h, pre, lado, fondo=0.0, fc='Text', punto=0.0, pc='Highlight', gordo=3, W=17, A=17, M=12, r=12, aire=4):
    """marco de nueve piezas: fondo redondeado y, en el lado del borde de la pantalla, una rayita corta"""
    q = pre + '-'; F = f'{h.pinta(fc)} fill-opacity="{fondo}"'; X, Y = W + M + 4, A + M + 4; k = aire
    esq = f'<path d="M{k} {A}V{k+r}A{r} {r} 0 0 1 {k+r} {k}H{W}V{A}Z" {F}/>' if fondo else ''
    for i, x, y, sx, sy in (('topleft', 0, 0, 1, 1), ('topright', X, 0, -1, 1), ('bottomleft', 0, Y, 1, -1), ('bottomright', X, Y, -1, -1)): h.el(q+i, x, y, W, A, f'<g transform="translate({W if sx < 0 else 0} {A if sy < 0 else 0}) scale({sx} {sy})">{esq}</g>')
    P = f'{h.pinta(pc)} fill-opacity="{punto}"'; b = lambda x, y, w, hh: f'<rect x="{x}" y="{y}" width="{w}" height="{hh}" {F}/>' if fondo else ''
    raya = {'north': f'<rect x="0" y="2" width="{M}" height="{gordo}" rx="{gordo/2}" {P}/>', 'south': f'<rect x="0" y="{A-2-gordo}" width="{M}" height="{gordo}" rx="{gordo/2}" {P}/>', 'west': f'<rect x="2" y="0" width="{gordo}" height="{M}" rx="{gordo/2}" {P}/>', 'east': f'<rect x="{W-2-gordo}" y="0" width="{gordo}" height="{M}" rx="{gordo/2}" {P}/>'}[lado] if punto else ''
    h.el(q+'top', W+2, 0, M, A, b(0, k, M, A-k) + (raya if lado == 'north' else '')); h.el(q+'bottom', W+2, Y, M, A, b(0, 0, M, A-k) + (raya if lado == 'south' else ''))
    h.el(q+'left', 0, A+2, W, M, b(k, 0, W-k, M) + (raya if lado == 'west' else '')); h.el(q+'right', X, A+2, W, M, b(0, 0, W-k, M) + (raya if lado == 'east' else ''))
    h.el(q+'center', W+2, A+2, M, M, b(0, 0, M, M)); h.margen(pre, (10, 10, 10, 10)); h.baja(Y + A)
h = Hoja()
for lado in ('south', 'north', 'west', 'east'):
    for p, f, fc, pt, pc in (('normal', 0, 'Text', .55, 'Text'), ('hover', .12, 'Text', .55, 'Text'), ('focus', .13, 'Highlight', 1, 'Highlight'), ('minimized', 0, 'Text', .28, 'Text'), ('attention', .45, 'Highlight', 1, 'Highlight'), ('progress', .35, 'Highlight', 0, 'Text')):
        pieza(h, f'{lado}-{p}', lado, f, fc, pt, pc)
        if lado == 'south': pieza(h, p, lado, f, fc, pt, pc)
h.guarda(T + '/widgets/tasks.svg')
open(T + '/metadata.json', 'w').write('{"KPlugin":{"Id":"Nebula2","Name":"Nébula curva","Description":"Barra curva y dock con puntos","Version":"2.0","License":"MIT"},"X-Plasma-API":"5.0"}')
# sin desenfoque detrás: la silueta curva deja ver el fondo limpio y la gráfica trabaja menos
open(T + '/plasmarc', 'w').write('[BlurBehindEffect]\nenabled=false\n\n[ContrastEffect]\nenabled=false\n\n[AdaptiveTransparency]\nenabled=false\n')
print('tema listo')
