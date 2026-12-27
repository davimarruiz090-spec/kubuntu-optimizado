#!/bin/bash
# Nébula para Kubuntu: instalador por partes. Se puede repetir sin miedo; guarda copia de lo que reemplaza.
#   ./instalar.sh                  instala las partes habituales
#   ./instalar.sh --solo A,B       instala solo esas partes
#   ./instalar.sh --sin A,B        todas las habituales menos esas
#   ./instalar.sh --simular        enseña lo que haría, sin cambiar nada
#   ./instalar.sh --lista          explica cada parte
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
HABITUALES=(paquetes escritorio teclas video sonido memoria red actualizaciones)
declare -A QUE=(
 [paquetes]="fuentes, iconos y piezas del repositorio de Ubuntu (paquetes.txt)"
 [escritorio]="barra, dock, panel, fondos vivos, colores, ventanas y puntero"
 [teclas]="Windows+Impr captura toda la pantalla, como en Windows"
 [video]="Firefox pide H.264 y las grabaciones salen en MP4: las hace la gráfica"
 [sonido]="audífonos Bluetooth sin cortes y con volumen que responde"
 [memoria]="memoria comprimida de reserva y apps preparadas al iniciar sesión"
 [red]="avisa cuando hay Wi-Fi pero no Internet"
 [actualizaciones]="actualiza solo apt, flatpak y snap, sin tocar el núcleo"
 [usb]="OPCIONAL, sistema en una memoria USB: sin suspensión y apagado sin preguntas"
 [animacion]="OPCIONAL: animación de apagado y de carga (la de encendido depende del arranque; ver docs)"
 [monitor-m73]="OPCIONAL: señal VGA corregida, solo ThinkCentre M73 con monitor EPI2442"
)
SIMULAR=0; PARTES=("${HABITUALES[@]}")
while [ $# -gt 0 ]; do case "$1" in
  --simular) SIMULAR=1 ;;
  --lista) for p in "${HABITUALES[@]}" usb animacion monitor-m73; do printf '%-16s %s\n' "$p" "${QUE[$p]}"; done; exit ;;
  --solo) IFS=, read -ra PARTES <<< "${2:?falta la lista}"; shift ;;
  --sin) for x in ${2//,/ }; do for i in "${!PARTES[@]}"; do [ "${PARTES[$i]}" = "$x" ] && unset "PARTES[$i]"; done; done; shift ;;
  *) sed -n '2,8p' "$0"; exit 1 ;;
esac; shift; done
for p in "${PARTES[@]}"; do [ -n "${QUE[$p]:-}" ] || { echo "No existe la parte «$p». Mira ./instalar.sh --lista"; exit 1; }; done
[ "$(id -u)" != 0 ] || { echo "Ejecútalo con tu usuario, sin sudo: pedirá la contraseña cuando haga falta."; exit 1; }
. /etc/os-release; [ "${VERSION_ID:-}" = 26.04 ] || echo "Aviso: se probó en Kubuntu 26.04 y esto es ${PRETTY_NAME:-otro sistema}."

ESTADO="${XDG_STATE_HOME:-$HOME/.local/state}/nebula"; COPIA="$ESTADO/copia"; REG="$ESTADO/instalado.txt"
U=src/usuario; X=src/sistema; RAIZ="${RAIZ:-}"          # RAIZ: instala lo del sistema en otra carpeta (pruebas)
haz() { if [ $SIMULAR = 1 ]; then printf '  haría: %s\n' "$*"; else "$@"; fi; }
raiz() { if [ -n "$RAIZ" ]; then haz "$@"; else haz sudo "$@"; fi; }
sesion() { [ $SIMULAR = 1 ] || { [ -n "${WAYLAND_DISPLAY:-}" ] && pgrep -u "$(id -u)" -x plasmashell >/dev/null; }; }
# pon ORIGEN DESTINO [sistema]: copia un archivo o carpeta. La primera vez guarda lo que hubiera
pon() {
  local o=$1 d=$2 s=${3:-} orden=haz; [ -n "$s" ] && orden=raiz
  if [ $SIMULAR = 0 ]; then
    mkdir -p "$COPIA"; touch "$REG"
    local a=$d; while [ "$a" != / ] && ! grep -qxF "${s:-usuario} $a" "$REG"; do a=$(dirname "$a"); done      # ya anotado, él o la carpeta que lo contiene
    if [ "$a" = / ]; then
      if [ -e "$d" ]; then mkdir -p "$COPIA$(dirname "$d")"; cp -aT "$d" "$COPIA$d"; fi
      echo "${s:-usuario} $d" >> "$REG"
    fi
  fi
  $orden mkdir -p "$(dirname "$d")"
  if [ -d "$o" ]; then $orden rsync -a --no-owner --no-group "$o/" "$d/"; elif [ -n "$s" ]; then raiz install -m "$(stat -c %a "$o")" "$o" "$d"; else haz cp -p "$o" "$d"; fi
}
sis() { local f; for f in "$@"; do pon "$X$f" "$RAIZ$f" sistema; done; }
usu() { local f; for f in "$@"; do pon "$U/$f" "$HOME/$f"; done; }
kde() { haz kwriteconfig6 --file "$1" --group "$2" --key "$3" "${@:4}"; }
servicio() { [ -n "$RAIZ" ] || { raiz systemctl daemon-reload; raiz systemctl "$@"; }; }

parte_paquetes() { mapfile -t P < <(grep -vE '^\s*(#|$)' paquetes.txt); raiz apt-get update; raiz apt-get install -y --no-install-recommends "${P[@]}"; }
parte_escritorio() {
  usu .local/share/nebula .local/share/plasma
  usu Pictures/Fondos/Nebula; sis /usr/share/icons/Nebula-Cristal
  for k in font menuFont toolBarFont; do kde kdeglobals General $k "Ubuntu Sans,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"; done
  kde kdeglobals General smallestReadableFont "Ubuntu Sans,8,-1,5,500,0,0,0,0,0,0,0,0,0,0,1"
  kde kdeglobals KDE AnimationDurationFactor 0.5; kde kwinrc org.kde.kdecoration2 library org.kde.kwin.aurorae.v2
  kde kwinrc Desktops Number 4; kde kcminputrc Mouse cursorTheme Nebula-Cristal; kde kcminputrc Mouse cursorSize 30; kde ksplashrc KSplash Theme org.nebula.arranque
  local a="$HOME/.config/nebula.conf"; [ -e "$a" ] || pon conf/nebula.conf "$a"
  if sesion; then haz "$HOME/.local/share/nebula/bin/nebula-ambiente" "$HOME/Pictures/Fondos/Nebula/luna-roja.png"; haz "$HOME/.local/share/nebula/bin/nebula-caparazon" montar; haz plasma-apply-cursortheme Nebula-Cristal
  else echo "  No hay escritorio abierto. Dentro de KDE, ejecuta: ./instalar.sh --solo escritorio"; fi
}
parte_teclas() { if sesion; then haz python3 lib/teclas.py; else echo "  Hace falta la sesión de KDE abierta: ./instalar.sh --solo teclas"; fi; }
parte_video() {
  kde spectaclerc VideoSave preferredVideoFormat 2
  local d hay=0; for d in "$HOME"/snap/firefox/common/.mozilla/firefox/*.default* "$HOME"/.mozilla/firefox/*.default*; do [ -d "$d" ] || continue; hay=1
    if [ -e "$d/user.js" ] && ! grep -q 'mediasource.vp9' "$d/user.js"; then echo "  $d ya tiene user.js propio: añade a mano lo de conf/firefox-user.js"; else pon conf/firefox-user.js "$d/user.js"; fi; done
  [ $hay = 1 ] || echo "  Abre Firefox una vez y repite: ./instalar.sh --solo video"
}
parte_sonido() { usu .local/share/dbus-1/services/org.kde.kdeconnect.service .config/autostart/org.kde.kdeconnect.daemon.desktop .config/systemd/user/wireplumber.service.d/nebula.conf .local/share/nebula/bin/nebula-audifonos; }
parte_memoria() {
  sis /etc/systemd/zram-generator.conf; usu .local/share/nebula/bin/nebula-precarga .local/share/nebula/precarga.lista .config/systemd/user/nebula-precarga.service .config/systemd/user/nebula-precarga.timer
  haz mkdir -p "$HOME/.config/systemd/user/timers.target.wants"; haz ln -sf ../nebula-precarga.timer "$HOME/.config/systemd/user/timers.target.wants/"
  if [ -z "$RAIZ" ]; then haz systemctl --user daemon-reload || true; fi
}
parte_red() { sis /etc/NetworkManager/conf.d/90-nebula-internet.conf; servicio reload NetworkManager; }
parte_actualizaciones() { raiz install -d "$RAIZ/var/lib/nebula-actualizar"; raiz install -d -m 700 -o "$(id -u)" -g "$(id -g)" "$RAIZ/var/lib/nebula-actualizar/pedidos"; sis /usr/local/lib/nebula/actualizar.py /usr/local/lib/nebula/quieto.py /usr/local/lib/nebula/apt.conf /usr/local/bin/nebula-actualizar /etc/apt/apt.conf.d/52nebula-actualizar /etc/systemd/system/nebula-actualizar.{service,timer,path} /etc/systemd/system/nebula-actualizar-ahora.service; servicio enable --now nebula-actualizar.timer nebula-actualizar.path; }
parte_usb() { sis /etc/systemd/sleep.conf.d/nebula-usb.conf /etc/tmpfiles.d/nebula-apagado.conf; haz kwriteconfig6 --file powerdevilrc --group AC --group SuspendAndShutdown --key AutoSuspendAction 0; raiz apt-mark hold linux-generic linux-image-generic linux-headers-generic; }
parte_animacion() { sis /usr/share/plymouth/themes/nebula /etc/plymouth/plymouthd.conf /etc/systemd/system/plymouth-quit.service.d/nebula.conf /etc/systemd/system/nebula-fin-arranque.service; servicio enable nebula-fin-arranque.service; }
parte_monitor-m73() {
  if [ -z "$RAIZ" ] && { ! grep -q 'ThinkCentre M73' /sys/class/dmi/id/product_version || ! grep -qa EPI2442 /sys/class/drm/card*-VGA-1/edid 2>/dev/null; }; then echo "  Este no es el equipo y monitor para los que se hizo: no se instala."; return; fi
  sis /usr/lib/firmware/edid/nebula-vga.bin /usr/local/lib/nebula/senal-vga /etc/udev/rules.d/90-nebula-senal-vga.rules
}
for p in "${PARTES[@]}"; do echo; echo "== $p: ${QUE[$p]}"; "parte_$p"; done
echo; if [ $SIMULAR = 1 ]; then echo "Era una simulación: no se cambió nada."; else echo "Listo. Cierra sesión y vuelve a entrar para verlo completo. Para comprobar: ./pruebas/comprobar.sh. Para deshacer: ./desinstalar.sh"; fi
