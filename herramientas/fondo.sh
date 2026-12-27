#!/bin/bash
# fondo.sh NOMBRE : pone ese fondo en el ensayo
S=/tmp/nebula-ensayo; $S/dn qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "desktops().forEach(function(d){ d.widgets().forEach(function(x){ if (/portada/.test(x.type)) x.remove() }); d.wallpaperPlugin='org.nebula.fondo'; d.currentConfigGroup=['Wallpaper','org.nebula.fondo','General']; d.writeConfig('Image','file://$HOME/Pictures/Fondos/Nebula/$1.png'); d.reloadConfig() })"
