#!/bin/bash
D=dsc/dyld_shared_cache_arm64e; I=ipsw/ipsw; S=/System/Library/PrivateFrameworks/SpringBoard.framework/SpringBoard; U=/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore
c() { timeout 300 $I class-dump $D $1 --class "$2" --re -V --no-color > cd.txt 2>&1; echo "== $2 ($(wc -l <cd.txt))"; grep -B1 -E "$3" cd.txt | grep -v '^--' | paste - - | head -${4:-8}; grep '⨯' cd.txt; }
c $S '^SBLockdownManager$' 'ActivationState'
c $S '^SBSetupManager$' 'etupRequired'
c $S '^SBLockHardwareButton$' 'longPress:'
c $S 'PolicyAggregator$' 'PosterSwitcher'
c $S '^SBAppSwitcherPageView$' 'WallpaperOverlayView'
c $U '^UIDevice$' 'batteryLevel|batteryState|_batteryLevel' 12
c $U '^_UIBatteryView$' 'howsPercentage|ShouldShowBolt|hargePercent|shouldShowBolt' 16
