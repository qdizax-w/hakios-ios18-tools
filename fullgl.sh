#!/bin/bash
# iOS 18 with its picture drawn by the GPU, all from RAM: fullgl.sh [EXTRA BOOT ARGUMENTS]   (K: the kernel, R: the small image, SYS: the system image, SECS)
cd $HOME/hakios/darwin
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
P=$XDG_RUNTIME_DIR/darwin-phone; rm -f $P.{ours,ran,ramdisk}
./bench enter || exit 1
# (once: the phone's own Bluetooth firmware, its partition "bluetooth" read by the loader)
B=$HOME/hakios/ios18/fw-phone/bluetooth.img
[ -s $B ] || { timeout 20 fastboot oem read bluetooth 0 100000 && timeout 30 fastboot get_staged $B; ls -la $B; }
./bench ramdisk ${SYS:-$HOME/hakios/ios18/fw/system18.apfs} && touch $P.ours || exit 1
BENCH_KERNEL=$HOME/hakios/boot/${K:-krn17}/mach.development.bcm2837 BENCH_RAMDISK=${R:-$HOME/hakios/ios18/fw/root26-gl19log.apfs} \
BENCH_IDENTITY=$HOME/hakios/ios18/dt.bin BENCH_SECS=${SECS:-600} \
BENCH_CMDLINE="-v rd=md0 launchd_unsecure_cache=1 island=0 ipc_opted_out=1 cpus=8 ft8756=1 backlight=2 qg=1 charge=1 torch=3 a618=8 glwait=1 arcturus_hud=0 $*" ./bench run
