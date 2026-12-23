#!/bin/bash
# live.sh REGEX [N]: the lines of the running (or last) run's log that match, the last N (default 40), each once
cd $HOME/hakios/darwin/logs; L=$(ls -t *-run.log.live 2>/dev/null | head -1); L=${L%.live}
cat $(ls -tr $L.live* 2>/dev/null) $( [ -f $L ] && echo $L) 2>/dev/null | strings | grep -av "^objc\[\|library insertion\|dylib " | grep -aE "$1" | awk '!seen[$0]++' | tail -${2:-40} | cut -c1-${W:-230}
