#!/bin/bash
# Prueba SOLO la animacion en una PC simulada (nucleo + primera etapa, sin disco), con tope de medio nucleo y corte a 78 grados.
# uso: ensayo-ligero.sh [SEGUNDOS] ["ORDENES EXTRA DEL NUCLEO"]     deja fotos y a.txt en $V
export V=${V:-/tmp/nebula-vm}; mkdir -p $V; cd "$(dirname "$0")" || exit 1; rm -f $V/mon.sock
python3 - <<'P'
import os, subprocess as sp
V=os.environ['V']+'/'; d=V+'x/usr/lib/firmware/edid'; os.makedirs(d, exist_ok=True); open(d+'/nebula-vga.bin','wb').write(open('/usr/lib/firmware/edid/nebula-vga.bin','rb').read())
L=sorted(sp.run(['find','.','-mindepth','1'],cwd=V+'x',capture_output=True,text=True).stdout.split()); x=sp.run(['cpio','--quiet','-o','-H','newc','-R','0:0'],cwd=V+'x',input='\n'.join(L).encode(),capture_output=True).stdout
with open(V+'combinado.img','wb') as o:
    for b in (open('/cdrom/casper/initrd','rb').read(), open('nebula.img','rb').read(), x): o.write(b+b'\0'*(-len(b)%4))
P
cp /usr/share/OVMF/OVMF_VARS_4M.fd $V/vars.fd
setsid systemd-run --user --scope --unit=nebula-vm --collect -q -p MemoryMax=3G -p CPUQuota=50% nice -n 19 qemu-system-x86_64 -machine q35 -m 2048 -smp 2 -accel tcg,thread=multi -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive if=pflash,format=raw,file=$V/vars.fd -kernel /cdrom/casper/vmlinuz -initrd $V/combinado.img -append "quiet splash ${2:-drm.edid_firmware=Virtual-1:edid/nebula-vga.bin}" -vga none -device VGA,vgamem_mb=64 -display none -monitor unix:$V/mon.sock,server,nowait -net none > $V/qemu.log 2>&1 &
python3 mira.py a "${1:-150}" 1 | tee $V/a.txt; systemctl --user stop nebula-vm.scope; rm -f $V/combinado.img
