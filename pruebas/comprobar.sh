#!/bin/bash
# Comprueba el repositorio; no cambia nada. Con --instalado, comprueba además esta PC.
cd "$(dirname "$(readlink -f "$0")")/.."; fallos=0; mal() { echo "MAL: $*"; fallos=$((fallos+1)); }
while IFS= read -r f; do case "$(head -c 60 "$f" | tr -d '\0' | head -1)" in *bash*|*/sh*) bash -n "$f" || mal "$f" ;; *python*) python3 -I -c 'import ast,sys;ast.parse(open(sys.argv[1]).read())' "$f" || mal "$f" ;; esac; done < <(find . -type f -not -path './.git/*' -size -200k)
for f in $(grep -rhoE '[a-z-]+\.qsb' src/usuario/.local/share/nebula/piezas src/usuario/.local/share/plasma | sort -u); do [ -f "src/usuario/.local/share/nebula/fondos/$f" ] || mal "falta el efecto $f"; done
grep -rnIE '/home/[a-z]+/|[0-9A-Fa-f]{2}(:[0-9A-Fa-f]{2}){5}|BEGIN [A-Z ]*PRIVATE|gh[pousr]_[A-Za-z0-9]{20}|copia="' --exclude-dir=.git --exclude=comprobar.sh . && mal "parece haber datos personales o rutas fijas"
if [ "${1:-}" = --instalado ]; then
  for f in .local/share/nebula/bin/nebula-caparazon .local/share/plasma/desktoptheme/Nebula2 Pictures/Fondos/Nebula/luna-roja.png .config/nebula.conf; do [ -e "$HOME/$f" ] || mal "no está instalado: $f"; done
  systemctl --user is-enabled -q nebula-precarga.timer || mal "las apps no se preparan al iniciar"
  systemctl is-enabled -q nebula-actualizar.timer || mal "actualizaciones automáticas apagadas"
  journalctl --user -b --no-pager -o cat -t plasmashell 2>/dev/null | grep -iE 'org\.nebula.*(error|cannot)|nebula.*(TypeError|ReferenceError)' | sort -u | head -5 | grep . && mal "el escritorio da errores"
fi
[ $fallos = 0 ] && echo "Todo bien." || { echo "$fallos problemas."; exit 1; }
