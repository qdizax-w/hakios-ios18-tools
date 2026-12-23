set -e
Z=$PWD/q/usr/lib/7zip/7z; T=../darwin/darwin/tools
fin() { # DIR LOG
 grep -E '^ERROR' $2 | grep -v -e 'link .*was ignored' -e 'Unsupported Method' | head -5 || true
 find $1 -type f -name '*:com.apple.decmpfs' -print0 | sed -z 's/:com\.apple\.decmpfs$//' | xargs -0 -r -n 200 ./unzbm > /dev/null
 echo "$1: sikisik kalan $(find $1 -name '*:com.apple.*' | wc -l), $(du -sh $1 | cut -f1)"
 bash -c "$(sed -n '/^links() {/,/^}/p' $T/unpack.sh); links $1 $2"; }
$Z l -slt rootfs.dmg > rootfs.slt 2>/dev/null || true
python3 $T/mkvarskel.py rootfs.slt > fw/var.skel; echo "var.skel $(wc -l < fw/var.skel)"
[ -d fw/rootfs ] || $Z x -y -snl rootfs.dmg -ofw/rootfs > 7zr.log 2>&1 || true
fin fw/rootfs 7zr.log; fin fw/cryptex/os 7z.log
venv/bin/python $T/aea.py get "$(sed -n 1p url)" 094-32850-020.dmg app.dmg | tail -1
$Z x -y -snl app.dmg -ofw/cryptex/app > 7za.log 2>&1 || true; fin fw/cryptex/app 7za.log
