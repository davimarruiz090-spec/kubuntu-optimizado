#!/bin/bash
# pone en el ensayo la versión nueva, preparada en $S/nueva/{nebula,plasma}, y hace que sus botones usen los programas del ensayo
S=/tmp/nebula-ensayo; N=$S/nido; cp -a $S/nueva/. $N/data/
grep -rl 'HOME/.local/share/nebula/bin' $N/data/plasma/plasmoids/org.nebula.* | xargs sed -i "s#\$HOME/.local/share/nebula/bin#$N/data/nebula/bin#g"; $S/dn $N/data/nebula/bin/nebula-caparazon montar
