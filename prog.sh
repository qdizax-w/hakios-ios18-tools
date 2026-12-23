#!/bin/bash
# prog.sh NAME SOURCE [COMPILER OPTIONS]: one program for the phone, as root26-darwin.sh builds its own, into ~/hakios/ios18/obj and the small image's tree
set -eo pipefail; source $HOME/hakios/ios18/ul.sh; export PATH=$HOME/hakios/gles/venv/bin:$XNUDEPS/host/bin:$PATH
cd $HOME/hakios/darwin; RN=$PWD/darwin; source darwin/userland/env.sh; N=$1 S=$2; shift 2
$DYN "$@" -o "$OBJ/$N" "$S"; pac_strip "$OBJ/$N"; "$LDID" -S${ENT:-} "$OBJ/$N"; install -m 0755 "$OBJ/$N" $IOS/root26-darwin-tree/bin/$N; ls -la "$OBJ/$N"
