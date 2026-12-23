#!/bin/bash
# adhoc.sh TREE: every program and library of a small image's tree that is not signed ad hoc is signed so (root26-darwin.sh's step), its entitlements kept
source $HOME/hakios/ios18/ul.sh; cd $HOME/hakios/darwin; source darwin/userland/env.sh; cd - > /dev/null; E=$(mktemp)
python3 - "$1" <<'PY' | while read -r f; do
import os, struct, sys
def flags(b):
    # the CodeDirectory's flags, or None when there is no signature
    n = struct.unpack_from('<I', b, 16)[0]; at = 32
    for _ in range(n):
        cmd, size = struct.unpack_from('<II', b, at)
        if cmd == 0x1d:
            off = struct.unpack_from('<I', b, at + 8)[0]
            for i in range(struct.unpack_from('>I', b, off + 8)[0]):
                kind, o = struct.unpack_from('>II', b, off + 12 + 8 * i)
                if kind == 0:
                    return struct.unpack_from('>I', b, off + o + 12)[0]
        at += size
    return None
for d, _, names in os.walk(sys.argv[1]):
    for n in names:
        p = os.path.join(d, n)
        if os.path.islink(p) or not os.path.isfile(p):
            continue
        b = open(p, 'rb').read()
        if b[:4] == b'\xcf\xfa\xed\xfe' and not (flags(b) or 0) & 2:
            print(p)
PY
	"$LDID" -e "$f" > $E 2>/dev/null || : > $E
	cp "$f" "$f.new"; if [ -s $E ]; then "$LDID" -Cadhoc -S$E "$f.new"; else "$LDID" -Cadhoc -S "$f.new"; fi
	chmod --reference="$f" "$f.new"; mv "$f.new" "$f"; echo "signed ad hoc: $f"      # (a new file: the trees share theirs)
done; rm -f $E
