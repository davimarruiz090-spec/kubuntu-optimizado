#!/bin/bash
# reinicia el escritorio de ensayo, lo deja quieto y mide memoria propia y procesador
S=/tmp/nebula-ensayo; $S/ensayo.sh shell; $S/dn python3 $S/raton.py mover 960 640; sleep ${1:-45}
P=$(cat $S/nido/plasmashell.pid); K=$(for k in $(pgrep -x kwin_wayland); do tr '\0' ' ' < /proc/$k/cmdline | grep -q wayland-9 && echo $k; done | tail -1)
t(){ awk '{print $14+$15}' /proc/$1/stat; }; a=$(t $P); b=$(t $K); sleep 15; c=$(t $P); d=$(t $K)
echo "$2: plasmashell $(awk '/^Pss:/{printf "%.0f",$2/1024}' /proc/$P/smaps_rollup) MB, procesador $(awk -v x=$((c-a)) 'BEGIN{printf "%.2f",x/15}') %; ventanas (kwin) $(awk -v x=$((d-b)) 'BEGIN{printf "%.2f",x/15}') %"
