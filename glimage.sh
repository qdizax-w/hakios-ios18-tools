#!/bin/bash
# fw/root26-${N:-gl18}.apfs: the small image of the working iOS 18 boot, with the GPU's firmware and the OpenGL ES libraries added
set -euo pipefail
F=$HOME/hakios/ios18/fw T=$F/root26-${N:-gl18}-tree R=$HOME/hakios/darwin
rm -rf "$T"; cp -a $F/root26-darwin-tree "$T"
cp $HOME/hakios/hakios-xnu-kernel/fw-gpu/{a615_zap.*,a618_gmu.bin,a630_sqe.fw} "$T/fw/"
install -m 0755 $HOME/hakios/gles/${O:-out18}/libOSMesa.8.dylib $HOME/hakios/gles/${O:-out18}/libdarwin-gl.dylib "$T/lib/"
cp $R/firmware/miatoll/fw/* "$T/fw/"
for l in brightness capture; do install -m 0755 $HOME/hakios/ios18/obj/libdarwin-$l.dylib "$T/lib/"; done   # (newer than root26-darwin-tree's)
# (SpringBoard puts the live Calendar icon together itself: CUIKIcon -> ISImageBagIcon -> ISCompositor)
# (fairplayd cannot serve here and leaves; who asks it waits for ever: lockdownd at its start, accountsd for lockdownd, Notes for accountsd)
for l in "duet:duetexpertd" "coreimage:iconservicesagent SpringBoard" "fairplay:fairplayd.H2"; do set -- "${l%%:*}" "${l#*:}"; install -m 0755 $HOME/hakios/ios18/obj/libdarwin-$1.dylib "$T/lib/"
	grep -q "libdarwin-$1.dylib" "$T/etc/inject.conf" || echo "/darwin/lib/libdarwin-$1.dylib $2" >> "$T/etc/inject.conf"; done
# (JOBS_FILE=FILE: these jobs beside the usual ones; EXTRA="FILE ...": more programs into bin/)
for f in ${EXTRA:-}; do install -m 0755 "$f" "$T/bin/"; done
[ -z "${JOBS_FILE:-}" ] || { cat "$JOBS_FILE" "$T/etc/rc.jobs" > "$T/etc/rc.jobs.new"; mv "$T/etc/rc.jobs.new" "$T/etc/rc.jobs"; }
[ -z "${JOBS_AFTER:-}" ] || cat "$JOBS_AFTER" >> "$T/etc/rc.jobs"
# (METAL=1: the Metal plug-in, as root26-darwin.sh installs it; the boot needs metal=1 as well)
if [ -n "${METAL:-}" ]; then
	rm -rf "$T/lib/ArcturusEngine.bundle" "$T/lib/DarwinMetal.bundle"; mkdir -p "$T/lib/ArcturusEngine.bundle"
	install -m 0755 $HOME/hakios/ios18/obj/ArcturusEngine "$T/lib/ArcturusEngine.bundle/"; install -m 0644 $R/graphics/arcturus/runtime/ArcturusEngine.plist "$T/lib/ArcturusEngine.bundle/Info.plist"
	ln -sfn ArcturusEngine.bundle "$T/lib/DarwinMetal.bundle"
	grep -q arcturus-engine-cache "$T/etc/var.skel" || printf 'd\t1777\t0\t0\t/private/var/db/arcturus-engine-cache\n' >> "$T/etc/var.skel"
fi
# (LIBS="FILE ...": more files into lib/)
for f in ${LIBS:-}; do install -m 0755 "$f" "$T/lib/"; done
# (NETWORK=FILE: the Wi-Fi network to join at the start, its name and its passphrase in two lines; an image with it is for this phone only)
[ -z "${NETWORK:-}" ] || install -m 0600 "$NETWORK" "$T/fw/network"
# (CONSOLE_LOG="NAME ...": what these programs log goes to the console, with boot-arg exec_env=NAME,...:OS_ACTIVITY_DT_MODE=1)
if [ -n "${CONSOLE_LOG:-}" ]; then echo "/darwin/lib/libdarwin-console.dylib $CONSOLE_LOG" >> "$T/etc/inject.conf"; fi
python3 $R/tools/apfs/mkapfs.py -z --plain fw -o $F/root26-${N:-gl18}.apfs darwin="$T" | tail -1
ls -la $F/root26-${N:-gl18}.apfs
