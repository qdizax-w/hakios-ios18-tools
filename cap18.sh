#!/bin/bash
# cap18.sh: libdarwin-capture.dylib alone, as inj26.sh makes it
set -euo pipefail
source $HOME/hakios/ios18/ul.sh
R=$HOME/hakios/darwin O=$HOME/hakios/ios18/obj C=$HOME/hakios/darwin/components/camera/src
"$XNUDEPS/host/bin/xnu-clang" -arch arm64e -isysroot "$DARWIN_SDK" -O2 -mios-version-min=16.0 -Wall --ld-path=$DARWIN_LD -DDARWIN_IOS27 -DDARWIN_IOS18 -dynamiclib \
	-install_name /darwin/lib/libdarwin-capture.dylib -framework CoreFoundation -framework CoreGraphics -framework CoreMedia -framework CoreVideo -framework IOSurface -lobjc \
	-o $O/cap.in $C/inject_capture.c $C/camera_device.c $C/camera_isp.c
$R/arch/arm64/tools/pacstrip macho $O/cap.in $O/libdarwin-capture.dylib | tail -1
"$LDID" -Cadhoc -S $O/libdarwin-capture.dylib; ls -la $O/libdarwin-capture.dylib
