#!/bin/bash
# gpu.sh STAGE [SECONDS] [EXTRA ARGS]: the Adreno 618 brought up to a stage (adreno618.c), no iOS
cd ~/hakios/darwin; export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot; P=${XDG_RUNTIME_DIR}/darwin-phone
[ "$(timeout 6 fastboot getvar product 2>&1 | sed -n 's/^product: *//p')" = xnuloader ] && { fastboot reboot-bootloader >/dev/null 2>&1; sleep 14; }
rm -f $P.{ours,ran,ramdisk}; timeout 80 ./bench enter 2>&1 | tail -1; touch $P.ours; T=$(date +%s)
BENCH_FOLLOW=1 BENCH_KERNEL=$HOME/hakios/boot/${K:-krn17}/mach.development.bcm2837 BENCH_RAMDISK=${R:-$HOME/hakios/ios18/gpu.img} BENCH_DEFCONFIG=phone_first BENCH_CMDLINE="rd=md0 a618=$1 $3" BENCH_SECS=${2:-15} timeout $((${2:-15} + 120)) ./bench run 2>&1 | grep -E '^result|^kernel:|no answer|said'
L=$(ls -t logs/*run.log logs/*run.log.live 2>/dev/null | head -1); [ $(stat -c %Y $L) -ge $T ] || { echo "no log of this run"; exit 1; }
echo "$L"; grep -aE 'a618:' $L | sed 's/^# //' | cut -c1-260
