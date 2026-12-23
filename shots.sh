#!/bin/bash
# shots.sh DIR SECONDS EVERY: screenshots of the running phone into DIR, named by the time, each scaled down; it ends with the run
# (a screenshot asked for with no run going on would start the loader)
D=$1; mkdir -p "$D"; cd ~/hakios/darwin
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
END=$(($(date +%s) + $2))
while [ $(date +%s) -lt $END ]; do
  flock -n $XDG_RUNTIME_DIR/darwin-phone.run true && exit 0
  T=$(date +%H%M%S)
  if timeout 40 ./bench screenshot logs/shot-tmp.png > /dev/null 2>&1; then ffmpeg -v error -y -i logs/shot-tmp.png -vf scale=300:-1 "$D/$T.png"; fi
  sleep "$3"
done
