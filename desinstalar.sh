#!/bin/bash
# Quita lo que puso instalar.sh y devuelve los archivos que había antes. No desinstala paquetes ni toca tus documentos.
set -uo pipefail
ESTADO="${XDG_STATE_HOME:-$HOME/.local/state}/nebula"; COPIA="$ESTADO/copia"; REG="$ESTADO/instalado.txt"; RAIZ="${RAIZ:-}"
[ -s "$REG" ] || { echo "No hay nada instalado con instalar.sh."; exit 0; }
if [ "${1:-}" != --si ]; then echo "Se quitarían $(wc -l < "$REG") elementos:"; sed 's/^[a-z]* /  /' "$REG"; echo; echo "Para hacerlo: ./desinstalar.sh --si"; exit 0; fi
r() { if [ -n "$RAIZ" ]; then "$@"; else sudo "$@"; fi; }
[ -n "$RAIZ" ] || { sudo systemctl disable --now nebula-actualizar.timer nebula-actualizar.path nebula-fin-arranque.service 2>/dev/null; systemctl --user disable nebula-precarga.timer 2>/dev/null; }
tac "$REG" | while read -r quien d; do
  case "$d" in "$HOME"/?*|"$RAIZ"/etc/?*|"$RAIZ"/usr/?*) ;; *) echo "ruta inesperada, no se toca: $d"; continue ;; esac
  o=; [ "$quien" = sistema ] && o=r
  if [ "$d" = "$HOME/.local/share/plasma" ]; then rm -rf "${HOME:?}"/.local/share/plasma/{plasmoids/org.nebula.*,wallpapers/org.nebula.fondo,look-and-feel/org.nebula.arranque,desktoptheme/Nebula2}; continue; fi      # carpeta compartida: solo lo nuestro
  $o rm -rf "${d:?}"; if [ -e "$COPIA$d" ]; then $o mkdir -p "$(dirname "$d")"; $o cp -aT "$COPIA$d" "$d"; fi
done
[ -n "$RAIZ" ] || sudo systemctl daemon-reload
for k in "ksplashrc KSplash Theme" "kcminputrc Mouse cursorTheme" "kcminputrc Mouse cursorSize" "spectaclerc VideoSave preferredVideoFormat" "kdeglobals KDE AnimationDurationFactor" "kwinrc org.kde.kdecoration2 theme" "kwinrc org.kde.kdecoration2 library"; do set -- $k; kwriteconfig6 --file "$1" --group "$2" --key "$3" --delete; done
mv "$REG" "$REG.quitado"
echo "Hecho. Para recuperar el aspecto de KDE: Preferencias del sistema → Colores y temas → Brisa oscura, marcando «Distribución del escritorio». Luego cierra sesión."
