/* camgrab SENSOR FRAMES FILE [LINES GAIN]: the FRAMESth frame of a sensor, header and all, into a file (cam=5) */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "camera.h"
int main(int argc, char **argv)
{
	int d = open(DARWIN_CAMERA_DEVICE, O_RDWR), n = argc > 2 ? atoi(argv[2]) : 20, got = 0;
	struct darwin_camera_command c = { .command = DARWIN_CAMERA_SENSOR, .a = argc > 1 ? atoi(argv[1]) : 0, .b = ~0u };
	struct darwin_camera_frame h; ssize_t r = -1; unsigned long long t0 = 0, s0 = 0;
	if (d < 0) { perror("open"); return 1; }
	if (write(d, &c, sizeof(c)) != sizeof(c)) { perror("sensor"); return 1; }
	for (int i = 0; i < 4 && (r = read(d, &h, sizeof(h))) < 0; i++) printf("first read: %s\n", strerror(errno));
	if (r != sizeof(h)) return 1;
	size_t want = sizeof(h) + (size_t)h.stride * h.height; unsigned char *b = malloc(want);
	struct darwin_camera_frame *f = (void *)b;
	if (argc > 5) { struct darwin_camera_command e = { .command = DARWIN_CAMERA_EXPOSURE, .a = atoi(argv[4]), .b = atoi(argv[5]) }; if (write(d, &e, sizeof(e)) < 0) perror("exposure"); }
	for (int i = 0; i < n; i++) {
		r = read(d, b, want);
		if (r != (ssize_t)want) { printf("read %d: %zd (%s)\n", i, r, strerror(errno)); if (errno == EIO) break; continue; }
		got++; if (!t0) { t0 = f->time; s0 = f->sequence; }
	}
	if (!got) return 1;
	printf("sensor %u %.12s %ux%u stride %u bayer %u black %u: %d frames read, numbers %llu to %llu in %.2f s; exposure %u lines of %u ns, gain %u (1x is %u, most %u), frame %u lines (%u..%u), focus %#x, back %u front %u, upside down %u\n",
	    f->sensor, f->chip, f->width, f->height, f->stride, f->bayer, f->black, got, s0, f->sequence, (f->time - t0) / 19.2e6, f->exposure_lines, f->line_ns, f->gain,
	    f->gain_unity, f->gain_max, f->frame_lines, f->frame_lines_min, f->frame_lines_max, f->focus, f->darwin_back, f->darwin_front, f->upside_down);
	if (argc > 3) { int o = open(argv[3], O_WRONLY | O_CREAT | O_TRUNC, 0600); size_t at = 0; while (at < want && (r = write(o, b + at, want - at)) > 0) at += r; close(o); printf("%zu bytes in %s\n", at, argv[3]); }
	close(d); return 0;
}
