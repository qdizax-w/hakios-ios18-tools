#!/bin/bash
# ios.sh [SECONDS]: iOS 18 with all that works, to be used by hand; from RAM, back in fastboot after SECONDS (an hour)
cd $HOME/hakios/ios18; K=${K:-krn21} R=${R:-$PWD/fw/root26-daily.apfs} SECS=${1:-3600} exec ./auto.sh daily bootcpu=7 adsp=1 adsp_after=15 sound=4 sound_below=96 modem=1 wifi=1 ufs=2 if_attach_nx=3
