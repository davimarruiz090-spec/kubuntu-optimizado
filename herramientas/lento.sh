#!/bin/bash
# lento.sh SEGUNDOS CUOTA : barra del ensayo naciendo despacio, con los dos cambios de tamaño SEGUNDOS después de empezar
S=/tmp/nebula-ensayo; cd $S; V="./dn kscreen-doctor"; $V output.1.scale.1.2 >/dev/null 2>&1; sleep 1; kill $(cat nido/plasmashell.pid) 2>/dev/null; sleep 3
systemctl --user set-property --runtime nebula-ensayo.scope CPUQuota=$2; (setsid nohup systemd-run --user --scope --unit=nebula-barra$RANDOM --collect -q -p CPUQuota=$2 ./dn plasmashell --no-respawn > nido/plasmashell.log 2>&1 &); sleep $1
$V output.1.scale.1.5 >/dev/null 2>&1; sleep .6; $V output.1.scale.1 >/dev/null 2>&1; sleep $(python3 -c "print(max(4,20-$1))"); systemctl --user set-property --runtime nebula-ensayo.scope CPUQuota=100%
for p in $(pgrep -x plasmashell); do tr '\0' '\n' < /proc/$p/environ | grep -q 'WAYLAND_DISPLAY=wayland-9' && echo $p > nido/plasmashell.pid; done
echo "a los $1 s: $(./toquen.sh | grep -E 'y=1056|y=18' | tr '\n' ' ') $(./capasn.sh | awk -F'|' '/dock true/{printf "%s;",$9}')"
