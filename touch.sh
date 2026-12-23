#!/bin/bash
# touch.sh SCRIPT [SECONDS]: one conversation with the touch chip, no iOS
cd ~/hakios/darwin; export PATH=$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot; P=${XDG_RUNTIME_DIR}/darwin-phone
[ "$(timeout 6 fastboot getvar product 2>&1 | sed -n 's/^product: *//p')" = xnuloader ] && { fastboot reboot-bootloader >/dev/null 2>&1; sleep 14; }
rm -f $P.{ours,ran,ramdisk}; timeout 80 ./bench enter 2>&1 | tail -1; touch $P.ours
BENCH_KERNEL=${K:-$HOME/hakios/boot/krn6/mach.development.bcm2837} BENCH_RAMDISK=${R:-$HOME/hakios/ios18/base.img} BENCH_DEFCONFIG=phone_first BENCH_CMDLINE="rd=md0 touch_probe=1 touch_script=$1" BENCH_SECS=${2:-15} timeout 130 ./bench run 2>&1 | grep -E '^result|^kernel:|no answer'
L=$(ls -t logs/*run.log | head -1); grep -aE '^(# )?(touch probe|ft8756)' $L | sed 's/^# //' | cut -c1-150
