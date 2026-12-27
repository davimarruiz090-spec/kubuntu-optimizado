#!/bin/bash
# banco.sh abre|cierra : pantalla virtual ligera (solo KWin, sin escritorio) dibujada con la grafica real; zocalo wayland-9
S=/tmp/nebula-ensayo; B=$S/banco
case "$1" in
 abre) mkdir -p $B/{cfg,cache,state,data/dbus-1/services}; printf '#!/bin/bash\nenv -0 > %s/env\nexec sleep infinity\n' $B > $B/dentro.sh; chmod +x $B/dentro.sh
  # usa el XDG_RUNTIME_DIR real (Firefox lo exige): sin estos servicios vacios, las apps del banco tumban el portal de documentos de la persona
  for p in freedesktop.portal.Desktop freedesktop.portal.Documents freedesktop.impl.portal.PermissionStore freedesktop.impl.portal.desktop.kde freedesktop.impl.portal.desktop.kwallet kde.kdeconnect bluez.obex kde.ActivityManager; do printf '[D-BUS Service]\nName=org.%s\nExec=/bin/false\n' $p > $B/data/dbus-1/services/org.$p.service; done
  printf '[Xwayland]\nScale=1\n[Compositing]\nLatencyPolicy=Low\n' > $B/cfg/kwinrc
  setsid nohup systemd-run --user --scope --unit=nebula-banco --collect -q env -i HOME=$HOME USER=$USER LANG=${LANG:-C.UTF-8} PATH=$PATH XDG_RUNTIME_DIR=/run/user/$(id -u) XDG_CONFIG_HOME=$B/cfg XDG_CACHE_HOME=$B/cache XDG_DATA_HOME=$B/data XDG_STATE_HOME=$B/state DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 QT_FORCE_STDERR_LOGGING=1 dbus-run-session -- kwin_wayland --virtual --width 1920 --height 1080 --no-lockscreen --no-global-shortcuts --no-kactivities --socket wayland-9 --xwayland --exit-with-session "$B/dentro.sh" > $B/kwin.log 2>&1 & ;;
 cierra) systemctl --user stop nebula-banco.scope 2>/dev/null; rm -f /run/user/$(id -u)/wayland-9 /run/user/$(id -u)/wayland-9.lock ;;
esac
