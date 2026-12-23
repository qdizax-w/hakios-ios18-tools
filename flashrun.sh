#!/bin/bash
# flashrun.sh [EXTRA BOOT ARGUMENTS]: iOS 18 from the phone's own storage (partition darwin), started from fastboot.
# K: the kernel's NAME, R: the small image, F: the resident one, SECS (0: no limit); KEEP=1: its data kept on the phone (var_apfs=1), FORMAT=1: a new, empty data volume first
cd $HOME/hakios/darwin
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
P=$XDG_RUNTIME_DIR/darwin-phone; rm -f $P.{ours,ran,ramdisk}
./bench enter || exit 1
./bench ramdisk ${F:-$HOME/hakios/ios18/fw/flashboot.apfs} && touch $P.ours || exit 1
A="root_apfs=ufs_darwin ufs=2 bootcpu=7 bl_idle=${IDLE:-1}"
[ -z "${KEEP:-}" ] || A="$A var_apfs=1 ufs_write=1 ufs_native=1"
[ -z "${FORMAT:-}" ] || A="$A var_apfs=format ufs_write=1 ufs_native=1"
BENCH_KERNEL=$HOME/hakios/boot/${K:-krn26}/mach.development.bcm2837 BENCH_RAMDISK=${R:-$HOME/hakios/ios18/fw/root26-ufs1.apfs} \
BENCH_IDENTITY=$HOME/hakios/ios18/dt.bin BENCH_SECS=${SECS:-600} \
BENCH_CMDLINE="-v rd=md0 launchd_unsecure_cache=1 ${ISLAND:-island=1 island_px=20,230,92} metal_procs=MediaRemoteUI,cameracaptured ipc_opted_out=1 cpus=8 ft8756=1 backlight=2 qg=1 charge=1 torch=3 a618=8 arcturus_hud=0 $A $*" ./bench run
