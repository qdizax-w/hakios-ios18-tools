#!/bin/bash
LD_LIBRARY_PATH=$HOME/hakios/ios18/q/usr/lib exec $HOME/hakios/ios18/q/usr/bin/qemu-system-aarch64 -L $HOME/hakios/ios18/q/usr/share/qemu "$@"
