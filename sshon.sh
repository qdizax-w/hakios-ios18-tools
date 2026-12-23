#!/bin/bash
# sshon.sh: starts the phone's SSH server through the bench (needs the USB link and say=1; a line over 56 bytes kills the link); then p18 COMMAND
cd $HOME/hakios/darwin; export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
./bench say run /var/jb/bin/bash /darwin/bin/sshon
