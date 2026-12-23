#!/bin/bash
# start.sh KRN NAME [EXTRA ARGS]: iOS 18 from UFS with everything on (the usual arguments), the output in runs/NAME.out
K=$1 N=$2; shift 2; cd ~/hakios/ios18
HOMEWAIT=3000 K=$K R=$HOME/hakios/ios18/fw/root26-ufs3.apfs KEEP=1 RUN=flashrun.sh SECS=0 ./next.sh $N say=1 metal=1 adsp=1 adsp_after=15 sound=4 sound_below=96 modem=1 wifi=1 if_attach_nx=3 bt=2 a618_level=5 cam=5 cam_after=30 "$@" > runs/$N.out 2>&1; tail -5 runs/$N.out
