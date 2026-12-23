#!/bin/bash
# ipa18.sh FILE.ipa: an application onto the running phone over SSH, installed by TrollStore Lite's helper; the copy goes once it is in
cd $HOME/hakios/ios18; D=jb/ssh; H=$(cat $D/host); T=/private/var/tmp/install-$$.ipa
scp -q -i $D/id_ed25519 -P 2222 -o UserKnownHostsFile=$D/known -o BatchMode=yes "$1" root@$H:$T || { echo "copy failed"; exit 1; }
echo "copied $(date +%T)"
./p18 "/var/jb/Applications/TrollStoreLite.app/trollstorehelper install $T > /var/root/tsinstall.log 2>&1; r=\$?; rm -f $T; sync; echo helper: \$r; [ \$r = 0 ] || tail -25 /var/root/tsinstall.log; uicache -l | grep -v /var/jb"
echo "done $(date +%T)"
