#!/bin/bash
# frames.sh SLIDE ADDRESS...: names of addresses of the running phone (a crash's frames) in iOS 18's shared cache
cd $HOME/hakios/ios18; S=$1; shift
for a in "$@"; do u=$(python3 -c "import sys; print(hex(int(sys.argv[1],16)-int(sys.argv[2],16)))" $a $S)
	o=$(ipsw/ipsw dyld a2s -i dsc/dyld_shared_cache_arm64e $u --no-color 2>&1); printf '%s %s %s\n' $u "$(echo "$o" | grep -oE '/[^ ]+' | head -1 | xargs -r basename)" "$(echo "$o" | grep -E '^0x' | tail -1 | cut -d' ' -f2- | cut -c1-200)"; done
