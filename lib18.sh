#!/bin/bash
# lib18.sh NAME SOURCE [FLAGS...]: one of the small injected libraries alone, as inj26.sh and root26-darwin.sh make and sign it: obj/libdarwin-NAME.dylib
set -euo pipefail
source $HOME/hakios/ios18/ul.sh
R=$HOME/hakios/darwin O=$HOME/hakios/ios18/obj N=$1 S=$2; shift 2
"$XNUDEPS/host/bin/xnu-clang" -arch arm64e -isysroot "$DARWIN_SDK" -O1 -mios-version-min=16.0 -Wall --ld-path=$DARWIN_LD -dynamiclib "$@" \
	-install_name /darwin/lib/libdarwin-$N.dylib -o $O/libdarwin-$N.dylib.in $R/$S
$R/arch/arm64/tools/pacstrip macho $O/libdarwin-$N.dylib.in $O/libdarwin-$N.dylib | tail -1
"$LDID" -Cadhoc -S $O/libdarwin-$N.dylib
