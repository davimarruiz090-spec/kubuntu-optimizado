#!/bin/bash
# Ensayo aislado: escritorio completo en una pantalla virtual, con su propia configuración. Con AUDIO=propio, también el sonido va aparte
S=/tmp/nebula-ensayo; N=$S/nido
if [ "$1" != sigue ]; then
  rm -rf $N/config $N/cache $N/data $N/run $N/state; mkdir -p $N/{config,cache,run,state,data}; chmod 700 $N/run
  for f in plasma-org.kde.plasma.desktop-appletsrc plasmashellrc kdeglobals kwinrc plasmarc kcminputrc kxkbrc plasma-localerc kscreenlockerrc ksplashrc ksmserverrc kglobalshortcutsrc nebula.conf nebula-ambiente.json mimeapps.list kactivitymanagerdrc kactivitymanagerd-statsrc auroraerc breezerc; do [ -e ~/.config/$f ] && cp ~/.config/$f $N/config/; done
  printf '[Module-networkmanagement]\nautoload=false\n[Module-bluedevil]\nautoload=false\n[Module-device_automounter]\nautoload=false\n[Module-kscreen]\nautoload=false\n[Module-geotimezoned]\nautoload=false\n[Module-gtkconfig]\nautoload=false\n[Module-plasma_accentcolor_service]\nautoload=false\n' > $N/config/kded6rc
  for d in icons applications fonts konsole; do [ -e ~/.local/share/$d ] && ln -s ~/.local/share/$d $N/data/$d; done
  for d in plasma aurorae color-schemes nebula; do [ -e ~/.local/share/$d ] && cp -a ~/.local/share/$d $N/data/$d; done
  mkdir -p $N/data/dbus-1/services; for p in freedesktop.portal.Desktop freedesktop.portal.Documents freedesktop.impl.portal.PermissionStore freedesktop.impl.portal.desktop.kde freedesktop.impl.portal.desktop.kwallet kde.kdeconnect bluez.obex; do printf '[D-BUS Service]\nName=org.%s\nExec=/bin/false\n' $p > $N/data/dbus-1/services/org.$p.service; done; if [ "$AUDIO" = propio ]; then mkdir -p $N/config/wireplumber/wireplumber.conf.d; printf 'wireplumber.profiles = {\n  main = { hardware.audio = disabled, hardware.bluetooth = disabled, hardware.video-capture = disabled }\n}\n' > $N/config/wireplumber/wireplumber.conf.d/99-ensayo.conf; else ln -sf /run/user/1000/pipewire-0 $N/run/pipewire-0; fi
  cp -r ~/.local/share/kactivitymanagerd $N/data/ 2>/dev/null
fi
P=$(pgrep -xo plasmashell); mapfile -d '' -t V < <(grep -zE '^(LANG|LANGUAGE|LC_|PATH=|HOME=|USER=|LOGNAME=|SHELL=|XDG_DATA_DIRS=|XDG_CONFIG_DIRS=|XDG_CURRENT_DESKTOP=|XDG_SESSION_(TYPE|DESKTOP|CLASS|ID)=|XDG_SEAT=|XDG_VTNR=|KDE_|XDG_MENU_PREFIX=|QT_|GTK_|XCURSOR)' /proc/$P/environ)
cat > $N/dentro.sh <<'D'
#!/bin/bash
N=/tmp/nebula-ensayo/nido
export QT_QPA_PLATFORM=wayland
env -0 > $N/env
# AUDIO=propio: sonido aparte, con un altavoz de mentira, para poder tocar el volumen sin molestar
if [ "$AUDIO" = propio ]; then pipewire > $N/pw.log 2>&1 & sleep 1; wireplumber > $N/wp.log 2>&1 & pipewire-pulse > $N/pp.log 2>&1 & sleep 1.5; pactl load-module module-null-sink sink_name=altavoz sink_properties=device.description=Altavoz >> $N/pp.log 2>&1; pactl set-default-sink altavoz; fi
dbus-update-activation-environment --all
plasmashell --no-respawn > $N/plasmashell.log 2>&1 &
echo $! > $N/plasmashell.pid
sleep infinity
D
chmod +x $N/dentro.sh
exec systemd-run --user --scope --unit=nebula-ensayo --collect -q -p CPUQuota=100% nice -n 10 env -i "${V[@]}" XDG_RUNTIME_DIR=$N/run XDG_CONFIG_HOME=$N/config XDG_CACHE_HOME=$N/cache XDG_STATE_HOME=$N/state XDG_DATA_HOME=$N/data AUDIO=$AUDIO PULSE_SERVER=unix:$([ "$AUDIO" = propio ] && echo $N/run || echo /run/user/$(id -u))/pulse/native DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 QT_FORCE_STDERR_LOGGING=1 QT_LOGGING_RULES='kf.config*=false;qt.qpa.*=false' dbus-run-session -- kwin_wayland --virtual --width 1920 --height 1080 --no-lockscreen --socket wayland-9 --exit-with-session $N/dentro.sh
