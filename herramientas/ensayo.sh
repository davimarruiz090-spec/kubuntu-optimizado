#!/bin/bash
# ensayo.sh abre|cierra|shell : pantalla de ensayo aislada
S=/tmp/nebula-ensayo; N=$S/nido
case "$1" in
 abre) (setsid nohup $S/entrar.sh $2 > $S/nido.log 2>&1 &) ;;
 cierra) systemctl --user stop nebula-ensayo.scope ;;
 shell) P=$(cat $N/plasmashell.pid); kill $P 2>/dev/null; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do kill -0 $P 2>/dev/null || break; sleep .5; done; kill -9 $P 2>/dev/null
   (setsid nohup $S/dn plasmashell --no-respawn > $N/plasmashell.log 2>&1 &); sleep 1; for p in $(pgrep -x plasmashell); do tr '\0' '\n' < /proc/$p/environ | grep -q 'WAYLAND_DISPLAY=wayland-9' && echo $p > $N/plasmashell.pid; done ;;
esac
