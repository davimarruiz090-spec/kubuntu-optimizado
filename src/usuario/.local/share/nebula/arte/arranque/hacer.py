#!/usr/bin/env python3
"""Fabrica el tema de arranque (Plymouth) y el archivo que se suma al encendido.   uso: hacer.py  ->  tema/nebula/  y  nebula.img"""
import json, os, shutil, subprocess, ritmo as r
T = 'tema/nebula'; shutil.rmtree('tema', ignore_errors=True); os.makedirs(T); J = {'a': 100, 'b': 125, 'c': 150, 'd': 200}; tam = ''
for n, (j, a) in enumerate(J.items()):
    M = json.load(open(f'letras/{a}/medidas.json')); [shutil.copy(f'letras/{a}/l{i}.png', f'{T}/{j}{i}.png') for i in range(7)]
    v = f'juego = "{j}"; total = {M[-1]["x"] + M[-1]["w"] - M[0]["x"]};\n' + ''.join(f'  lw[{i}] = {m["w"]}; lh[{i}] = {m["h"]}; ly[{i}] = {m["y"] - M[0]["y"]}; la[{i}] = {(M[i+1]["x"] - m["x"]) if i < 6 else 0};\n' for i, m in enumerate(M)); lim = {'a': 112, 'b': 138, 'c': 175}.get(j)
    tam += ('if' if n == 0 else 'else if' if lim else 'else') + (f' (justo < {lim})' if lim else '') + ' {\n  ' + v + '}\n'
open(T + '/nebula.plymouth', 'w').write('[Plymouth Theme]\nName=Nebula\nDescription=Kubuntu en blanco y negro, letra por letra\nModuleName=script\n\n[script]\nImageDir=/usr/share/plymouth/themes/nebula\nScriptFile=/usr/share/plymouth/themes/nebula/nebula.script\n')
open(T + '/nebula.script', 'w').write(f'''# Nebula: la K aparece en el centro, se desliza a la izquierda y despliega el resto de la palabra.
# Al apagar, el mismo movimiento al reves. Lo fabrica hacer.py; los nombres de aqui no se repiten porque este lenguaje los comparte.
Window.SetBackgroundTopColor (0, 0, 0);
Window.SetBackgroundBottomColor (0, 0, 0);
pancho = 0;
palto = 0;
justo = 0;
juego = "";
total = 0;
arriba = 0;
for (n = 0; n < 7; n++) {{
  lw[n] = 0;
  lh[n] = 0;
  ly[n] = 0;
  la[n] = 0;
  luz[n] = 1;
  sale[n] = 1;
  visto[n] = -1;
  foto[n] = 0;
  letra[n] = Sprite ();
  letra[n].SetOpacity (0);
}}
# mide la pantalla y elige las letras que le quedan bien, sin estirarlas. Se repite cuando entra la grafica y cambia el tamano
fun mide () {{
  if (Window.GetWidth () > 0) {{
    pancho = Window.GetWidth ();
    palto = Window.GetHeight ();
    justo = palto * 0.139;
    {tam}
    arriba = Math.Int ((palto - lh[0]) / 2);
    for (n = 0; n < 7; n++) {{
      foto[n] = Image (juego + n + ".png");
      letra[n].SetPosition (0, arriba + ly[n], 10 - n);
      visto[n] = -1;
    }}
  }}
}}
mide ();
Plymouth.SetDisplayHotplugFunction (mide);
tiempo = 0;
cuadro = 0;
apagando = 0;
acaba = 0;
if (Plymouth.GetMode () == "shutdown") apagando = 1;
if (Plymouth.GetMode () == "reboot") apagando = 1;

fun frena (fx) {{
  if (fx <= 0) return 0;
  if (fx >= 1) return 1;
  fy = 1 - fx;
  return 1 - fy * fy * fy * fy;
}}
fun vaiven (vx) {{
  if (vx <= 0) return 0;
  if (vx >= 1) return 1;
  if (vx < 0.5) return 8 * vx * vx * vx * vx;
  vy = 1 - vx;
  return 1 - 8 * vy * vy * vy * vy;
}}
fun campana (cu) {{
  cu = cu / 1.7;
  cu = 1 - cu * cu;
  if (cu <= 0) return 0;
  return cu * cu;
}}
# ka: brillo de la K; km: 0 en el centro, 1 en su sitio; sale[1..6]: cuanto asoma cada letra
fun pinta (ka, km) {{
  donde = (pancho - lw[0]) / 2 + ((pancho - total) / 2 - (pancho - lw[0]) / 2) * km;
  for (p = 0; p < 7; p++) {{
    ve = lw[p];
    if (p > 0) ve = Math.Int (lw[p] * sale[p] + 0.5);
    if (ve < 1) letra[p].SetOpacity (0);
    else {{
      if (ve != visto[p]) {{
        if (ve >= lw[p]) letra[p].SetImage (foto[p]);
        else letra[p].SetImage (foto[p].Crop (lw[p] - ve, 0, ve, lh[p]));
        visto[p] = ve;
      }}
      letra[p].SetX (Math.Int (donde + 0.5));
      if (p == 0) letra[p].SetOpacity (ka * luz[p]);
      else letra[p].SetOpacity (luz[p]);
    }}
    if (p == 0) donde = donde + la[p];
    else donde = donde + la[p] * sale[p];
  }}
}}
fun ola (desde) {{
  for (o = 0; o < 7; o++) luz[o] = 1;
  if (desde > 0) {{
    fase = desde - Math.Int (desde / {r.CADA}) * {r.CADA};
    fase = fase / {r.OLA} * 10.4 - 2;
    for (o = 0; o < 7; o++) luz[o] = 1 - {r.FONDO} * campana (fase - o);
  }}
}}
fun enciende () {{
  if (tiempo < {r.FIN + .06:.2f}) {{
    for (e = 1; e < 7; e++) sale[e] = frena ((tiempo - {r.EMPIEZA:.3f} - {r.PASO} * (e - 1)) / {r.SALE});
    ola (0);
    pinta (frena (tiempo / {r.APARECE}), vaiven ((tiempo - {r.APARECE + r.QUIETA:.3f}) / {r.MUEVE}));
  }} else if (cuadro % 2 == 0) {{
    for (e = 1; e < 7; e++) sale[e] = 1;
    ola (tiempo - {r.FIN + .5:.2f});
    pinta (1, 1);
  }}
}}
fun apaga () {{
  if (tiempo < 3.1) {{
    for (e = 1; e < 7; e++) sale[e] = 1 - vaiven ((tiempo - 0.45 - 0.12 * (6 - e)) / 0.80);
    for (o = 0; o < 7; o++) luz[o] = frena (tiempo / 0.35);
    pinta (1, 1 - vaiven ((tiempo - 1.15) / 1.25));
  }} else if (cuadro % 2 == 0) {{
    fase = (tiempo - 3.1) / 2.6;
    fase = fase - Math.Int (fase);
    pinta (1 - 0.65 * campana ((fase - 0.5) * 3.2), 0);
  }}
}}
# justo antes de soltar la pantalla: todas las letras suben a pleno brillo y se quedan asi hasta que entra el escritorio
fun despide () {{
  for (o = 0; o < 7; o++) luz[o] = luz[o] + (1 - luz[o]) * 0.3;
  for (e = 1; e < 7; e++) sale[e] = 1;
  pinta (1, 1);
}}
fun refresco () {{
  tiempo = tiempo + 0.02;
  cuadro = cuadro + 1;
  if (acaba) despide ();
  else if (apagando) apaga ();
  else enciende ();
}}
fun novedad (texto) {{
  if (texto == "nebula-fin") acaba = 1;
}}
Plymouth.SetUpdateStatusFunction (novedad);
sale[0] = 1;
Plymouth.SetRefreshFunction (refresco);

# al terminar deja la palabra completa y quieta, para que no se note el paso al escritorio
fun termina () {{
  if (!apagando) {{
    for (e = 1; e < 7; e++) sale[e] = 1;
    ola (0);
    pinta (1, 1);
  }}
}}
Plymouth.SetQuitFunction (termina);

# avisos del sistema (por ejemplo, al revisar el disco): pequenos y en gris
aviso = Sprite ();
fun mensaje (texto) {{
  letrero = Image.Text (texto, 0.62, 0.62, 0.62);
  if (letrero) {{
    aviso.SetImage (letrero);
    aviso.SetPosition (Math.Int ((pancho - letrero.GetWidth ()) / 2), Math.Int (palto * 0.86), 100);
    aviso.SetOpacity (1);
  }}
}}
fun sinmensaje (texto) {{ aviso.SetOpacity (0); }}
fun clave (texto, puntos) {{
  linea = texto + "  ";
  for (c = 0; c < puntos; c++) linea = linea + "*";
  mensaje (linea);
}}
fun normal () {{ aviso.SetOpacity (0); }}
Plymouth.SetMessageFunction (mensaje);
Plymouth.SetHideMessageFunction (sinmensaje);
Plymouth.SetDisplayPasswordFunction (clave);
Plymouth.SetDisplayNormalFunction (normal);
''')
# ---------- archivo que se suma al encendido: el tema, la pieza que lo mueve (de la copia original) y la orden de usarlo
R = 'suma'; shutil.rmtree(R, ignore_errors=True); d = R + '/usr/share/plymouth/themes'; os.makedirs(d); shutil.copytree(T, d + '/nebula'); os.makedirs(R + '/usr/lib/x86_64-linux-gnu/plymouth'); shutil.copy('/rofs/usr/lib/x86_64-linux-gnu/plymouth/script.so', R + '/usr/lib/x86_64-linux-gnu/plymouth/'); os.makedirs(R + '/etc/plymouth')
open(R + '/etc/plymouth/plymouthd.conf', 'w').write('[Daemon]\nTheme=nebula\nShowDelay=0\nDeviceTimeout=8\nUseSimpledrm=1\n')
L = sorted(subprocess.run(['find', '.', '-mindepth', '1'], cwd=R, capture_output=True, text=True).stdout.split()); open('nebula.img', 'wb').write(subprocess.run(['cpio', '--quiet', '-o', '-H', 'newc', '-R', '0:0'], cwd=R, input='\n'.join(L).encode(), capture_output=True).stdout); print('nebula.img', os.path.getsize('nebula.img')//1024, 'KB,', len(L), 'piezas')
