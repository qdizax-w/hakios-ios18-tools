#!/bin/bash
# kbuild.sh NAME: the kernel built on this computer (as CI's miatoll workflow builds it), into ~/hakios/boot/NAME
export XNUDEPS=$HOME/hakios/xnudeps-k XNU_SRC=$HOME/hakios/xnu-12377-darwin THEOS=$HOME/hakios/xnudeps/theos DARWIN_SDK=$HOME/hakios/ios18/sdks/s/iPhoneOS16.5.sdk XNU_CLANG_DIR=/usr/bin KCONFIG_FRAGMENTS="darwin ios18"
cd $HOME/hakios/darwin; T=$(date +%s); nice -n ${NICE:-15} kernel/build.sh -j${J:-4} > $HOME/hakios/ios18/kbuild.log 2>&1; S=$?
[ $S = 0 ] || { echo "kbuild: FAILED after $(( $(date +%s) - T )) s"; grep -nE "error:|Error |build.sh:|stage1:" $HOME/hakios/ios18/kbuild.log | head -${E:-20}; exit 1; }
mkdir -p $HOME/hakios/boot/$1; cp $XNU_SRC/BUILD/obj/mach.development.bcm2837 $HOME/hakios/boot/$1/ && echo "kbuild: $1 after $(( $(date +%s) - T )) s"
