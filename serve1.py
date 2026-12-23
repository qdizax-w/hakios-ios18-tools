#!/usr/bin/env python3
"""serve1.py FILE NAME [PHONE]: one file at http://<this computer>:8088/NAME on the home network, with ranges; only PHONE (an address) is answered if given."""
import http.server, os, re, shutil, sys
path, name, phone = sys.argv[1], '/' + sys.argv[2], (sys.argv[3] if len(sys.argv) > 3 else None)
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def do_HEAD(self): self.answer(False)
    def do_GET(self): self.answer(True)
    def answer(self, body):
        if self.path != name or (phone and self.client_address[0] != phone):
            self.send_error(404); return
        size = os.path.getsize(path); a, b = 0, size - 1
        m = re.fullmatch(r'bytes=(\d+)-(\d*)', self.headers.get('Range', ''))
        if m:
            a = int(m[1]); b = min(int(m[2]) if m[2] else b, b)
            if a > b: self.send_error(416); return
        self.send_response(206 if m else 200)
        self.send_header('Content-Type', 'application/octet-stream'); self.send_header('Accept-Ranges', 'bytes')
        self.send_header('Content-Length', str(b - a + 1))
        if m: self.send_header('Content-Range', f'bytes {a}-{b}/{size}')
        self.end_headers()
        if body:
            with open(path, 'rb') as f:
                f.seek(a); left = b - a + 1
                while left and (d := f.read(min(1 << 20, left))): self.wfile.write(d); left -= len(d)
            print('SENT', a, b, flush=True)
http.server.ThreadingHTTPServer((os.environ['BIND'], 8088), H).serve_forever()
