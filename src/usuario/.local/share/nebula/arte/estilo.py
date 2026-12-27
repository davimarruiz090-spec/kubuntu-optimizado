#!/usr/bin/env python3
"""Genera el estilo de paneles (tema de Plasma 'Nebula') y la base del marco de ventanas, con esquinas redondas y sombra suave."""
import os, shutil
H = os.path.expanduser('~/.local/share/')
CSS = '<style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#eee;}.ColorScheme-Background{color:#16161d;}.ColorScheme-Highlight{color:#f70;}</style>'
def paradas(A, r0=0.0, inv=False):
    s = ''
    for k in range(9):
        t = k/8; a = A*(1-t)**2.3; o = r0 + (1-r0)*t
        if inv: o = 1-t
        s = (f'<stop offset="{o:.4f}" stop-color="#000" stop-opacity="{a:.4f}"/>' + s) if inv else s + f'<stop offset="{o:.4f}" stop-color="#000" stop-opacity="{a:.4f}"/>'
    return s
class Hoja:
    def __init__(s): s.o = []; s.d = []; s.y = 0; s.n = 0
    def el(s, i, x, y, w, h, b): s.o.append(f'<g id="{i}" transform="translate({x},{s.y+y})"><rect width="{w}" height="{h}" fill="#000" fill-opacity="0"/>{b}</g>')
    def pinta(s, c): return (f'class="ColorScheme-{c}" fill="currentColor"') if c in ('Text', 'Background', 'Highlight') else f'fill="{c}"'
    def marco(s, pre, r, c, o, lc='Text', lo=0.0, P=0, A=0.0, g=1.0, base=None, bo=0, x0=0, pie=None, solo=None):
        """nueve piezas: P sombra exterior, r radio, c/o relleno, lc/lo línea de grosor g"""
        n = P+r; q = pre+'-' if pre else ''; F = f'{s.pinta(c)} fill-opacity="{o}"'; L = f'{s.pinta(lc)} fill-opacity="{lo}"'; M = 34; t = n+2; k = s.n; s.n += 1
        if A:
            s.d.append(f'<radialGradient id="r{k}" gradientUnits="userSpaceOnUse" cx="{n}" cy="{n}" r="{n}">{paradas(A, r/n)}</radialGradient><linearGradient id="l{k}" gradientUnits="userSpaceOnUse" x1="0" y1="{P}" x2="0" y2="0">{paradas(A)}</linearGradient>')
        for i, (x, y), a in (('topleft', (0, 0), 0), ('topright', (t+M+2, 0), 90), ('bottomright', (t+M+2, t+M+2), 180), ('bottomleft', (0, t+M+2), 270)):
            b = (f'<path d="M0 0H{n}V{P}A{r} {r} 0 0 0 {P} {n}H0Z" fill="url(#r{k})"/>' if solo else f'<rect width="{n}" height="{n}" fill="url(#r{k})"/>') if A else ''
            if not solo: b += (f'<path d="M{P} {n}A{r} {r} 0 0 1 {n} {P}V{n}Z" {F}/>' + (f'<path d="M{P} {n}A{r} {r} 0 0 1 {n} {P}V{P+g}A{r-g} {r-g} 0 0 0 {P+g} {n}Z" {L}/>' if lo else ''))
            s.el(q+i, x0+x, y, n, n, f'<g transform="rotate({a} {n/2} {n/2})">{b}</g>')
        def borde(a, W_, H_): 
            h = n if not solo else P; b = f'<rect width="{M}" height="{P}" fill="url(#l{k})"/>' if A else ''
            if not solo: b += f'<rect y="{P}" width="{M}" height="{r}" {F}/>' + (f'<rect y="{P}" width="{M}" height="{g}" {L}/>' if lo else '')
            if pie and a == 180: b += f'<rect y="{P}" width="{M}" height="{pie[2]}" {s.pinta(pie[0])} fill-opacity="{pie[1]}"/>'
            return {0: b, 180: f'<g transform="rotate(180 {M/2} {h/2})">{b}</g>', 270: f'<g transform="translate(0 {M}) rotate(-90)">{b}</g>', 90: f'<g transform="translate({h} 0) rotate(90)">{b}</g>'}[a]
        h = n if not solo else P
        s.el(q+'top', x0+t, 0, M, h, borde(0, M, h)); s.el(q+'bottom', x0+t, t+M+2+(n-h), M, h, borde(180, M, h)); s.el(q+'left', x0, t, h, M, borde(270, h, M)); s.el(q+'right', x0+t+M+2+(n-h), t, h, M, borde(90, h, M)); s.el(q+'center', x0+t, t, M, M, '' if solo else f'<rect width="{M}" height="{M}" {F}/>'); return 2*t+M+4
    def margen(s, pre, m, x0=0, que='margin'):
        q = pre+'-' if pre else ''
        for i, (l, v) in enumerate(zip(('top', 'bottom', 'left', 'right'), m)): s.o.append(f'<rect id="{q}hint-{l}-{que}" x="{900+i*50}" y="{s.y}" width="{max(v,.01)}" height="{max(v,.01)}" fill="#0f0"/>'); 
    def baja(s, h): s.y += h+12
    def guarda(s, f): os.makedirs(os.path.dirname(f), exist_ok=True); W, A = 1200, int(s.y+20); open(f, 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{A}" viewBox="0 0 {W} {A}">{CSS}<defs>{"".join(s.d)}</defs>{"".join(s.o)}</svg>')
# ---------------- tema de Plasma
D = H+'plasma/desktoptheme/Nebula'; shutil.rmtree(D, ignore_errors=True)
for d in ('', 'solid/', 'opaque/', 'translucent/'):
    h = Hoja(); z = h.marco('', 6, 'Text', 0); h.margen('', (5, 4, 5, 5)); h.marco('mask', 6, '#000', 1, x0=300); h.baja(z); z = h.marco('south', 6, 'Text', 0); h.margen('south', (4, 5, 5, 5)); h.marco('mask-south', 6, '#000', 1, x0=300); h.baja(z); h.guarda(f'{D}/{d}widgets/panel-background.svg')    # las piezas «mask» no se ven, pero sin ellas Plasma no se entera de que la barra crece y los iconos nuevos no reciben clics
    h = Hoja(); z = h.marco('', 24, 'Background', .93 if d in ('', 'translucent/') else 1, 'Text', .13); h.margen('', (6, 6, 6, 6)); h.marco('mask', 24, '#000', 1, x0=300); h.baja(z); z = h.marco('shadow', 24, '#000', 0, P=38, A=.50, solo=True); h.margen('shadow', (38,)*4); h.baja(z); h.guarda(f'{D}/{d}dialogs/background.svg')
h = Hoja(); z = h.marco('', 24, 'Background', .80, 'Text', .13); h.margen('', (14,)*4); h.marco('mask', 24, '#000', 1, x0=300); h.baja(z); h.guarda(D+'/widgets/background.svg')
h = Hoja(); z = h.marco('', 12, 'Background', .97, 'Text', .16); h.margen('', (7, 7, 9, 9)); h.marco('mask', 12, '#000', 1, x0=300); h.baja(z); z = h.marco('shadow', 12, '#000', 0, P=20, A=.40, solo=True); h.margen('shadow', (20,)*4); h.baja(z); h.guarda(D+'/widgets/tooltip.svg')
def ficha(h, pre, c, o, lc, lo, pie=None, r=11, hx=2, hy=7, g=1.2):
    """nueve piezas con hueco transparente alrededor (hx a los lados, hy arriba y abajo)"""
    F = f'{h.pinta(c)} fill-opacity="{o}"'; L = f'{h.pinta(lc)} fill-opacity="{lo}"'; w, a, M, q = hx+r, hy+r, 30, pre+'-'; X2, Y2 = w+M+4, a+M+4
    def esq(sx, sy):
        b = f'<path d="M{hx} {a}A{r} {r} 0 0 1 {w} {hy}V{a}Z" {F}/>' + (f'<path d="M{hx} {a}A{r} {r} 0 0 1 {w} {hy}V{hy+g}A{r-g} {r-g} 0 0 0 {hx+g} {a}Z" {L}/>' if lo else '')
        return f'<g transform="translate({w if sx < 0 else 0} {a if sy < 0 else 0}) scale({sx} {sy})">{b}</g>'
    h.el(q+'topleft', 0, 0, w, a, esq(1, 1)); h.el(q+'topright', X2, 0, w, a, esq(-1, 1)); h.el(q+'bottomleft', 0, Y2, w, a, esq(1, -1)); h.el(q+'bottomright', X2, Y2, w, a, esq(-1, -1))
    h.el(q+'top', w+2, 0, M, a, f'<rect y="{hy}" width="{M}" height="{r}" {F}/>' + (f'<rect y="{hy}" width="{M}" height="{g}" {L}/>' if lo else ''))
    h.el(q+'bottom', w+2, Y2, M, a, f'<rect width="{M}" height="{r}" {F}/>' + (f'<rect y="{r-g}" width="{M}" height="{g}" {L}/>' if lo else '') + (f'<rect y="{r-pie[2]}" width="{M}" height="{pie[2]}" rx="{pie[2]/2}" {h.pinta(pie[0])} fill-opacity="{pie[1]}"/>' if pie else ''))
    h.el(q+'left', 0, a+2, w, M, f'<rect x="{hx}" width="{r}" height="{M}" {F}/>' + (f'<rect x="{hx}" width="{g}" height="{M}" {L}/>' if lo else ''))
    h.el(q+'right', X2, a+2, w, M, f'<rect width="{r}" height="{M}" {F}/>' + (f'<rect x="{r-g}" width="{g}" height="{M}" {L}/>' if lo else ''))
    h.el(q+'center', w+2, a+2, M, M, f'<rect width="{M}" height="{M}" {F}/>'); h.margen(pre, (hy+3, hy+3, hx+5, hx+5)); h.baja(Y2+a)
h = Hoja()
for p, c, o, lc, lo, pie in (('normal', 'Text', .07, 'Text', 0, ('Highlight', .9, 3)), ('hover', 'Text', .17, 'Text', .10, None), ('focus', 'Highlight', .26, 'Highlight', .85, None), ('minimized', 'Text', 0, 'Text', 0, ('Text', .35, 3)), ('attention', 'Highlight', .60, 'Highlight', 1, None), ('progress', 'Highlight', .45, 'Text', 0, None)): ficha(h, p, c, o, lc, lo, pie)
h.guarda(D+'/widgets/tasks.svg'); h = Hoja()
for p, c, o, lc, lo in (('normal', 'Text', 0, 'Text', 0), ('hover', 'Text', .11, 'Text', .08), ('selected', 'Highlight', .30, 'Highlight', .55), ('selected+hover', 'Highlight', .38, 'Highlight', .75)): z = h.marco(p, 12, c, o, lc, lo); h.margen(p, (5,)*4); h.baja(z)
h.guarda(D+'/widgets/viewitem.svg'); h = Hoja()
for p in ('header', 'footer'): z = h.marco(p, 5, 'Text', 0); h.margen(p, (6,)*4); h.baja(z)
h.guarda(D+'/widgets/plasmoidheading.svg'); h = Hoja()
for p, c, o, lc, lo, g in (('normal', 'Text', .11, 'Text', .06, 1), ('hover', 'Text', .06, 'Highlight', .85, 1.5), ('focus', 'Text', 0, 'Highlight', .95, 2), ('pressed', 'Highlight', .45, 'Highlight', .9, 1), ('shadow', 'Text', 0, 'Text', 0, 1), ('toolbutton-hover', 'Text', .13, 'Text', 0, 1), ('toolbutton-focus', 'Text', 0, 'Highlight', .9, 2), ('toolbutton-pressed', 'Highlight', .38, 'Text', 0, 1)): z = h.marco(p, 11, c, o, lc, lo, g=g); h.margen(p, (6,)*4); h.baja(z)
h.guarda(D+'/widgets/button.svg'); h = Hoja()
for p, c, o, lc, lo, g in (('base', 'Text', .09, 'Text', .10, 1), ('hover', 'Text', 0, 'Text', .35, 1), ('focus', 'Text', 0, 'Highlight', .95, 2), ('focusframe', 'Text', 0, 'Highlight', .95, 2)): z = h.marco(p, 11, c, o, lc, lo, g=g); h.margen(p, (6,)*4); h.baja(z)
h.guarda(D+'/widgets/lineedit.svg')
open(D+'/metadata.json', 'w').write('{"KPlugin":{"Id":"Nebula","Name":"Nébula","Description":"Paneles de vidrio redondeados con sombra","Version":"1.0","License":"MIT"},"X-Plasma-API":"5.0"}')
# ---------------- marco de ventanas: aquí solo se dibuja decoration.svg; los botones y «rc» ya viven en nebula/marco (los colores @..@ los pone nebula-ambiente)
h = Hoja()
for p, A, lo in (('decoration', .44, 1), ('decoration-inactive', .28, .55)): z = h.marco(p, 14, '@CAB@', 1, '@LIN@', lo, P=40, A=A); h.baja(z)
for p in ('decoration-maximized', 'decoration-maximized-inactive'): h.el(p+'-center', 0, 0, 34, 34, '<rect width="34" height="34" fill="@CAB@"/>'); h.baja(40)
h.guarda(H+'nebula/marco/decoration.svg'); print('estilo listo')
