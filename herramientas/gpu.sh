#!/bin/bash
# gpu.sh ETIQUETA SEGUNDOS : procesador del ensayo y ocupación de la gráfica (de todo el equipo)
S=/tmp/nebula-ensayo; P=$(cat $S/nido/plasmashell.pid); K=$(for k in $(pgrep -x kwin_wayland); do tr '\0' ' ' < /proc/$k/cmdline | grep -q wayland-9 && echo $k; done | tail -1); t(){ awk '{print $14+$15}' /proc/$1/stat; }; R=$(ls /sys/class/drm/card*/power/rc6_residency_ms | head -1); n=${2:-15}
a=$(t $P); b=$(t $K); r=$(cat $R); x=$(date +%s%N); f=0; for i in $(seq 1 $n); do sleep 1; f=$((f+$(cat $(dirname $R)/../gt_act_freq_mhz 2>/dev/null || echo 0))); done; c=$(t $P); d=$(t $K); r2=$(cat $R); y=$(date +%s%N)
awk -v e="$1" -v p=$((c-a)) -v k=$((d-b)) -v n=$n -v r=$((r2-r)) -v ms=$(((y-x)/1000000)) -v f=$f 'BEGIN{printf "%s: escritorio %.1f %%, ventanas %.1f %%, gráfica %.0f %% a %d MHz\n", e, p/n, k/n, 100-100*r/ms, f/n}'
