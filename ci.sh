#!/bin/bash
# ci.sh NAME: push the branch, wait for CI's kernel, download it to ~/hakios/boot/NAME
cd ~/hakios/darwin; git push origin ios18-miatoll 2>&1 | tail -1; H=$(git rev-parse HEAD); sleep 15
G=qdizax-w/hakios-xnu-kernel; R=$(gh run list -R $G -w miatoll -L 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$H\")|.databaseId"); echo "run $R"; [ -n "$R" ] || exit 1
for i in $(seq 300); do gh api repos/$G/actions/runs/$R/artifacts -q '.artifacts[].name' | grep -qx kernel && break; [ "$(gh run view $R -R $G --json jobs -q '.jobs[]|select(.name=="kernel")|.conclusion')" = failure ] && { echo BUILD FAILED; gh run view $R -R $G --log-failed | grep -E "error:|rror " | head -20; exit 1; }; sleep 10; done
cd ~/hakios/boot; rm -rf $1; timeout 300 gh run download $R -R $G -n kernel -D $1; ls -la $1
