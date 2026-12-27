#!/usr/bin/env python3
"""Teclas de captura como en Windows: Windows+Impr y Mayús+Impr toman toda la pantalla; Windows+Alt+Impr, solo la ventana."""
import dbus
IMPR, MAYUS, ALT, META = 0x01000009, 0x02000000, 0x08000000, 0x10000000; C = 'org.kde.spectacle.desktop'
g = dbus.Interface(dbus.SessionBus().get_object('org.kde.kglobalaccel', '/kglobalaccel'), 'org.kde.KGlobalAccel')
def pon(accion, nombre, *teclas): g.setForeignShortcut(dbus.Array([C, accion, 'Spectacle', nombre], signature='s'), dbus.Array([dbus.Int32(t) for t in teclas], signature='i'))
pon('ActiveWindowScreenShot', 'Capturar la ventana activa', META | ALT | IMPR)
pon('FullScreenScreenShot', 'Capturar todo el escritorio', META | IMPR, MAYUS | IMPR)
print('  teclas de captura puestas')
