#!/bin/bash
# oslines.sh REGEX [N]: lines of `oslog` (run on the phone: bench say 'run /darwin/bin/oslog process=="NAME"') in the live log, each once
cd $HOME/hakios/darwin/logs; L=$(ls -t *-run.log.live | head -1)
cat $(ls -tr $L*) | strings | grep -aE '^[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3} ' | awk '!s[$0]++' | grep -aE "$1" | tail -${2:-40} | cut -c1-${W:-260}
