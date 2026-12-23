#!/bin/bash
# init18.sh [PROGRAM...]: process 1 (init) and its kin, static, as root26-darwin.sh builds them, into ~/hakios/ios18/obj.
# Signed ad hoc as there (-Cadhoc): iOS 18's launchd stops the start at a job whose program is no platform binary.
set -e; source $HOME/hakios/ios18/ul.sh; export PATH=$HOME/hakios/gles/venv/bin:$XNUDEPS/host/bin:$PATH
cd $HOME/hakios/darwin; source darwin/userland/env.sh; O=$HOME/hakios/ios18/obj
CC="xnu-clang -arch arm64 -Os -static -nostdlib -ffreestanding -fno-stack-protector -fno-builtin -Wall -Wextra"
$CC -Ilib/libmini -c lib/libmini/mini.c -o $O/mini.o; $CC -c lib/libmini/start.S -o $O/start.o
for p in "${@:-init}"; do $CC -Ilib/libmini -Wl,-e,_start -Wl,-pagezero_size,0x100000000 -o $O/$p init/$p.c $O/mini.o $O/start.o; "$LDID" -Cadhoc -S $O/$p; ls -la $O/$p; done
