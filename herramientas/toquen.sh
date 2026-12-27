#!/bin/bash
# lo mismo dentro del ensayo
S=/tmp/nebula-ensayo; k=n$RANDOM; F=${1:-$S/toque3.js}
n=$($S/dn gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.loadScript $F $k | grep -oE '[0-9]+' | head -1); $S/dn gdbus call --session -d org.kde.KWin -o /Scripting/Script$n -m org.kde.kwin.Script.run >/dev/null; sleep .4; tac $S/nido.log | sed '/NEBULATOQUE/q' | tac; $S/dn gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.unloadScript $k >/dev/null
