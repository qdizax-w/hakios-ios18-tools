#!/bin/bash
# sysufs.sh: the whole of iOS 18 (mkimage26.py --full) straight into the phone's darwin partition; the phone in TWRP. Log: sysufs.log
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH LC_ALL=C.UTF-8
cd ~/hakios/darwin; . ~/hakios/ios18/ul.sh
export JB=0 LAUNCHDAEMONS=$IOS/jobs26 WORK=$IOS/image-tree WALLPAPER=${WALLPAPER:-yellow} MODEM_FW=$HOME/hakios/ios18/fw-modem METAL=1 DARWIN_BOARD=miatoll
set -o pipefail; T=$(date +%s)
python3 -u darwin/tools/mkimage26.py --full - 2> ~/hakios/ios18/sysufs-make.log | DARWIN_WRITE=yes python3 -u darwin/tools/darwin-write.py stream
echo "sysufs.sh: exit ${PIPESTATUS[*]} after $(( $(date +%s) - T )) s"
