#!/bin/bash
# libdarwin-duet.dylib alone (components/wallpaper/inject_duet.c), as inj26.sh and root26-darwin.sh make and sign it
set -euo pipefail
source $HOME/hakios/ios18/ul.sh
R=$HOME/hakios/darwin O=$HOME/hakios/ios18/obj
"$XNUDEPS/host/bin/xnu-clang" -arch arm64e -isysroot "$DARWIN_SDK" -O1 -mios-version-min=16.0 -Wall --ld-path=$DARWIN_LD -dynamiclib \
	-install_name /darwin/lib/libdarwin-duet.dylib -o $O/libdarwin-duet.dylib.in $R/components/wallpaper/inject_duet.c
$R/arch/arm64/tools/pacstrip macho $O/libdarwin-duet.dylib.in $O/libdarwin-duet.dylib | tail -1
"$LDID" -Cadhoc -S $O/libdarwin-duet.dylib
