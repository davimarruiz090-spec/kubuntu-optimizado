#!/bin/bash
# gasto.sh ETIQUETA : procesador del ensayo durante 15 s
S=/tmp/nebula-ensayo; P=$(cat $S/nido/plasmashell.pid); K=$(for k in $(pgrep -x kwin_wayland); do tr '\0' ' ' < /proc/$k/cmdline | grep -q wayland-9 && echo $k; done | tail -1); t(){ awk '{print $14+$15}' /proc/$1/stat; }
a=$(t $P); b=$(t $K); sleep 15; c=$(t $P); d=$(t $K); echo "$1: escritorio $(awk -v x=$((c-a)) 'BEGIN{printf "%.1f",x/15}') %, ventanas $(awk -v x=$((d-b)) 'BEGIN{printf "%.1f",x/15}') %"
