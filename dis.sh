#!/bin/bash
# dis.sh IMAGE SYMBOL [COUNT]: a function of iOS 18's shared cache, taken apart
cd $HOME/hakios/ios18; C=dsc/dyld_shared_cache_arm64e
case "$2" in 0x*) A=$2 ;; *) A=$(ipsw/ipsw dyld symaddr $C "$2" -i "$1" --no-color 2>&1 | grep -oE '0x[0-9a-f]+' | head -1) ;; esac
[ -n "$A" ] || { echo "dis.sh: no $2 in $1"; exit 1; }
echo "== $2 $A"; ipsw/ipsw dyld disass $C --vaddr $A --count ${3:-30} --no-color 2>&1 | cut -c1-${W:-150}
