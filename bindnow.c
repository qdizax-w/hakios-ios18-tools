/* bindnow FROM TO: a bindfs mount of the directory FROM over TO, in a running system */
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/param.h>
int main(int c, char **v) { if (c == 2) { int r = unmount(v[1], MNT_FORCE); printf("unmount %d %s\n", r, r ? strerror(errno) : ""); return r; } if (c < 3) return 2; int r = mount("bindfs", v[2], MNT_NOSUID, v[1]); printf("bind %s on %s: %s\n", v[1], v[2], r ? strerror(errno) : "done"); return r; }
