#!/bin/bash
# ph.sh 'SHELL COMMANDS' [WAIT]: run in the phone's prefix shell during a run, and print what they said. The phone fetches the text from here once, over
# Wi-Fi (one connection, from its address alone), and answers over a second one; nothing listens on the phone.
cd $HOME/hakios/darwin; export PATH=$HOME/hakios/ios18/bin:$HOME/platform-tools:$PATH BENCH_BOARD=miatoll BENCH_HOME=fastboot
python3 - "$1" "${2:-30}" <<'PY'
import socket, subprocess, sys
cmd, wait = sys.argv[1], float(sys.argv[2])
me = [l.split()[3].split('/')[0] for l in subprocess.run(['ip','-4','-o','addr','show','wlan0'],capture_output=True,text=True).stdout.splitlines()][0]
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind((me, 9099)); s.listen(2); s.settimeout(20)
r = subprocess.run(['./bench','say','run','/var/jb/bin/bash','-c','bash</dev/tcp/%d/9099' % int.from_bytes(socket.inet_aton(me),'big')],capture_output=True,text=True)
if r.returncode: sys.exit(r.stdout + r.stderr)
env = 'export HOME=/var/root PATH=/var/jb/usr/bin:/var/jb/usr/sbin:/var/jb/bin:/usr/bin:/bin:/usr/sbin:/sbin:/darwin/bin\nexec 3>/dev/tcp/%s/9099 >&3 2>&3 </dev/null\n' % me
c, a = s.accept(); print('phone', a[0], file=sys.stderr); c.sendall((env + cmd + '\n').encode()); c.close()
c, b = s.accept()
if b[0] != a[0]: sys.exit('another address answered')
c.settimeout(wait)
try:
    while (d := c.recv(65536)): sys.stdout.buffer.write(d); sys.stdout.flush()
except socket.timeout: print('[ph.sh: still running after the wait]')
PY
