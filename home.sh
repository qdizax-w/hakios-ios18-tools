#!/bin/bash
# home.sh: the Redmi into its own fastboot from wherever it is, with nobody at the phone (our loader: reboot-bootloader; Android: adb, once its hardware is proven)
export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH; T=$(date +%s); told=0
while [ $(( $(date +%s) - T )) -lt ${1:-300} ]; do
	if timeout 6 fastboot devices 2>/dev/null | grep -q .; then
		p=$(timeout 6 fastboot getvar product 2>&1 | sed -n 's/^product: *//p')
		case "$p" in joyeuse) echo "home.sh: in fastboot after $(( $(date +%s) - T )) s"; exit 0;; xnuloader) timeout 8 fastboot reboot-bootloader >/dev/null 2>&1; echo "home.sh: our loader: told to go to fastboot"; sleep 6;; esac
	elif timeout 6 adb devices 2>/dev/null | grep -qw 'device\|recovery'; then
		h=$(timeout 8 adb shell 'getprop ro.boot.hwname; cat /proc/device-tree/model' 2>/dev/null | tr -d '\0')
		case "$h" in *[Jj]oyeuse*|*JOYEUSE*) timeout 8 adb reboot bootloader; echo "home.sh: Android: told to go to fastboot"; sleep 5;; esac
	fi; sleep 2
done; echo "home.sh: the phone is not answering"; exit 1
