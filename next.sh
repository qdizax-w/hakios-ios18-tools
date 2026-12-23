#!/bin/bash
# next.sh NAME [EXTRA BOOT ARGUMENTS]: auto.sh, once the run in progress is over (its lock given back)
exec 8> $XDG_RUNTIME_DIR/ios18-auto.lock; flock 8; flock -u 8; exec 8>&-
cd $HOME/hakios/ios18; exec ./auto.sh "$@"
