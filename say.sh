#!/bin/bash
# say.sh OUT.png WAIT STEP...: steps for the running phone (./bench say), WAIT seconds later a picture of its screen, 360 wide, into OUT.png
O=$1 W=$2; shift 2; cd $HOME/hakios/darwin
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
flock -n $XDG_RUNTIME_DIR/darwin-phone.run true && { echo "say.sh: no run is going on"; exit 1; }
[ $# -eq 0 ] || ./bench say "$@" || exit 1
sleep $W; timeout 40 ./bench screenshot logs/say-tmp.png > /dev/null 2>&1 && ffmpeg -v error -y -i logs/say-tmp.png -vf scale=${WIDE:-360}:-1 "$O" && echo "$O"
