#!/bin/bash
# img.sh: the capture plug-in into the small image's tree, and the image made again
set -euo pipefail
cd ~/hakios/ios18; T=fw/root26-ufs3-tree
rm -f $T/lib/libdarwin-capture.dylib; install -m 755 obj/libdarwin-capture.dylib $T/lib/
./adhoc.sh $T | tail -1; python3 ../darwin/tools/apfs/mkapfs.py -z --plain fw -o fw/root26-ufs3.apfs.new darwin=$T | tail -1
chmod 600 fw/root26-ufs3.apfs.new; mv fw/root26-ufs3.apfs.new fw/root26-ufs3.apfs; ls -la fw/root26-ufs3.apfs
