#!/bin/bash
# auto.sh NAME [EXTRA BOOT ARGUMENTS]: one unattended run (R: the small image, K, SECS): from fastboot and back into fastboot; the log: ~/hakios/ios18/runs/NAME.log
N=$1; shift; cd $HOME/hakios/ios18; mkdir -p runs
exec 9> $XDG_RUNTIME_DIR/ios18-auto.lock; flock -n 9 || { echo "auto.sh: another one is at work"; exit 1; }   # (its home.sh would send this one's loader back)
./home.sh ${HOMEWAIT:-200} 9>&- || exit 1
BENCH_FOLLOW_KEEP=1 bash ./${RUN:-fullgl.sh} "$@" 9>&- > runs/$N.bench 2>&1
L=$(grep -ao "logs/[0-9]*-run.log" runs/$N.bench | tail -1); [ -n "$L" ] && cp ../darwin/$L runs/$N.log
grep -a "^result\|^kernel\|no answer" runs/$N.bench; ./home.sh 300 9>&-
