#!/bin/bash
# make.sh NAME SOURCE [LINK ARGUMENTS...]: one of our hooks as inj26.sh makes it (PAC taken out, signed), into ios18/obj
set -e
source $HOME/hakios/ios18/ul.sh
cd $HOME/hakios/darwin
source darwin/userland/env.sh
n=$1 src=$2; shift 2
O=$HOME/hakios/ios18/obj
$DYN -Wall -dynamiclib -install_name /darwin/lib/lib$n.dylib "$@" -lobjc -o "$O/lib$n.dylib.new" $src
pac_strip "$O/lib$n.dylib.new"
"$LDID" -S "$O/lib$n.dylib.new"
mv "$O/lib$n.dylib.new" "$O/lib$n.dylib"; chmod 755 "$O/lib$n.dylib"
ls -la "$O/lib$n.dylib"
