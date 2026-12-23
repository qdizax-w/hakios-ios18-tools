#!/bin/bash
# build.sh NAME "MESSAGE": check, commit, push, wait for CI, download the kernel to ~/hakios/boot/NAME and make gpu.sh use it
cd ~/hakios/darwin; T=../xnu-12377-darwin; bash kernel/assemble.sh --update --discard $T 2>&1 | tail -1
O=$(bash kernel/syntax-check.sh --tree $T ${F:-bsd/dev/board/adreno618.c} 2>&1 | tail -12); echo "$O"; echo "$O" | grep -q "ok: " || exit 1
git add -A drivers kernel; git commit -qm "$2

Co-Authored-By: Claude Code <noreply@anthropic.com>" && git push origin ios18-miatoll 2>&1 | tail -1; H=$(git rev-parse HEAD); sleep 15
G=qdizax-w/hakios-xnu-kernel; R=$(gh run list -R $G -w miatoll -L 5 --json databaseId,headSha -q ".[]|select(.headSha==\"$H\")|.databaseId"); echo "run $R"
for i in $(seq 200); do gh api repos/$G/actions/runs/$R/artifacts -q '.artifacts[].name' | grep -qx kernel && break; [ "$(gh run view $R -R $G --json conclusion -q .conclusion)" = failure ] && { echo BUILD FAILED; gh run view $R -R $G --log-failed | grep -E "error:" | head; exit 1; }; sleep 8; done
cd ~/hakios/boot; rm -rf $1; timeout 300 gh run download $R -R $G -n kernel -D $1; ls $1 && sed -i "s/K:-krn[0-9]*/K:-$1/" ~/hakios/ios18/gpu.sh
