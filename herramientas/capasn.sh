#!/bin/bash
# estado de las barras dentro del ensayo
S=/tmp/nebula-ensayo; k=n$RANDOM
n=$($S/dn gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.loadScript $S/capas.js $k | grep -oE '[0-9]+' | head -1)
$S/dn gdbus call --session -d org.kde.KWin -o /Scripting/Script$n -m org.kde.kwin.Script.run >/dev/null; sleep .3; tac $S/nido.log | sed '/NEBULACAPAS/q' | tac | grep -E 'dock true|max 3' ; $S/dn gdbus call --session -d org.kde.KWin -o /Scripting -m org.kde.kwin.Scripting.unloadScript $k >/dev/null
