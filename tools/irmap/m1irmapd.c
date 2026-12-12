/*
 * m1irmapd - lets the Mortal-1's built-in IR receiver work with any NEC remote.
 *
 * The box's IR driver (rockchip_pwm_remotectl) only turns codes from remotes listed in its device
 * tree into keys. With its code_print switch on it decodes every NEC remote and prints
 * "USERCODE=0x...." and "RMC_GETDATA=.." to the kernel log, but it also looks unknown remotes'
 * codes up in the last known remote's table and fires stray keys (seen: another remote's Up -> F2).
 *
 * Its decoder also only reports the frame's last byte, and only for remotes that follow NEC strictly
 * (byte 4 = inverse of byte 3); plenty of "NEC" remotes don't (seen: 0x3085 remote, every button
 * reported as e0). With its dbg_level switch on, it prints the length of every IR pulse period
 * ("period+ =N", in ~2 us units), so this daemon decodes the full 32-bit frame itself:
 *   leader ~4400, bit 0 ~560, bit 1 ~1670, repeat ~2250 (seen on both remotes).
 *
 * So this daemon:
 *   - turns code_print and dbg_level on and decodes frames from the periods in /dev/kmsg;
 *   - grabs the IR input device (EVIOCGRAB), so Android only sees what we pass on;
 *   - passes the box's own remote through unchanged (remotes listed in the device tree);
 *   - for any code with a mapping, presses the mapped key instead (and drops the driver's own key);
 *   - drops the driver's stray keys for unknown remotes;
 *   - sends keys through a uinput device "Mortal1 IR remote" (vendor 0x6d31 product 0x4952). Its key
 *     layout, /data/system/devices/keylayout/Vendor_6d31_Product_4952.kl, is written at start: the
 *     box remote's own layout (so its keys mean exactly what they did) plus the keys mappings use.
 *   - writes every decoded code to /data/misc/mortal1/ir_last ("seq usercode scancode stock", stock
 *     1 = the box's own remote) so the launcher's IR remote screen can learn buttons, and creates
 *     /data/misc/mortal1/ir_ready while it runs.
 *
 * Mappings: /data/data/dev.mortal1.launcher/files/irmap.txt, written by the launcher, one per line:
 *   <usercode hex> <scancode hex> <linux keycode decimal>
 * usercode = bytes 1-2 of the frame (as the driver prints it), scancode = bytes 3-4 (16 bits).
 * Holding a mapped button repeats it (from the remote's repeat codes, after a short delay).
 * Re-read whenever the file changes.
 */
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <glob.h>
#include <linux/input.h>
#include <linux/uinput.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>

#define CODE_PRINT "/sys/module/rockchip_pwm_remotectl/parameters/code_print"
#define DBG_LEVEL  "/sys/module/rockchip_pwm_remotectl/parameters/dbg_level"
#define MAP_FILE   "/data/data/dev.mortal1.launcher/files/irmap.txt"
#define LAST_DIR   "/data/misc/mortal1"
#define LAST_FILE  LAST_DIR "/ir_last"
#define READY_FILE LAST_DIR "/ir_ready"
#define IR_NAME    "ffa90030.pwm"
#define VENDOR_KL  "/vendor/usr/keylayout/ffa90030_pwm.kl"
#define KL_DIR     "/data/system/devices/keylayout"
#define KL_FILE    KL_DIR "/Vendor_6d31_Product_4952.kl"

/* Keys a mapping can send (the launcher's IR remote screen uses these Linux codes), with their
 * Android meaning, added to the key layout when the box remote's layout doesn't define them. */
static const struct { int code; const char *label; } KL_EXTRA[] = {
    { KEY_MENU, "MENU" }, { KEY_INFO, "INFO" }, { KEY_UP, "DPAD_UP" }, { KEY_DOWN, "DPAD_DOWN" },
    { KEY_LEFT, "DPAD_LEFT" }, { KEY_RIGHT, "DPAD_RIGHT" }, { KEY_SELECT, "DPAD_CENTER" },
    { KEY_PROGRAM, "GUIDE" }, { KEY_BACK, "BACK" }, { KEY_RED, "PROG_RED" }, { KEY_GREEN, "PROG_GREEN" },
    { KEY_YELLOW, "PROG_YELLOW" }, { KEY_BLUE, "PROG_BLUE" }, { KEY_STOPCD, "MEDIA_STOP" },
    { KEY_ZOOM, "TV_ZOOM_MODE" }, { KEY_REWIND, "MEDIA_REWIND" }, { KEY_PLAYCD, "MEDIA_PLAY" },
    { KEY_FASTFORWARD, "MEDIA_FAST_FORWARD" }, { KEY_PREVIOUSSONG, "MEDIA_PREVIOUS" },
    { KEY_PAUSECD, "MEDIA_PAUSE" }, { KEY_NEXTSONG, "MEDIA_NEXT" }, { KEY_LAST, "LAST_CHANNEL" },
    { KEY_MUTE, "VOLUME_MUTE" }, { KEY_CHANNELUP, "CHANNEL_UP" }, { KEY_CHANNELDOWN, "CHANNEL_DOWN" },
    { KEY_1, "1" }, { KEY_2, "2" }, { KEY_3, "3" }, { KEY_4, "4" }, { KEY_5, "5" }, { KEY_6, "6" },
    { KEY_7, "7" }, { KEY_8, "8" }, { KEY_9, "9" }, { KEY_0, "0" }, { KEY_HOMEPAGE, "HOME" },
    { KEY_POWER, "POWER" },
};

struct map { unsigned user, scan; int key; };
static struct map maps[512];
static int nmaps;
static time_t map_mtime;
static off_t map_size;

static unsigned stock[32];       /* usercodes the driver knows (device tree) */
static int nstock;

static int ui = -1, ir = -1;
static unsigned long seq;

static long long now_ms(void) {
    struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000LL + t.tv_nsec / 1000000;
}

static void logmsg(const char *m) {
    int fd = open("/dev/kmsg", O_WRONLY);
    if (fd >= 0) { char b[256]; int n = snprintf(b, sizeof b, "m1irmapd: %s\n", m); write(fd, b, n); close(fd); }
}

static void write_str(const char *path, const char *s) {
    int fd = open(path, O_WRONLY);
    if (fd >= 0) { write(fd, s, strlen(s)); close(fd); }
}

static void load_stock(void) {
    glob_t g;
    nstock = 0;
    if (glob("/proc/device-tree/*/ir_key*/rockchip,usercode", 0, NULL, &g) == 0) {
        for (size_t i = 0; i < g.gl_pathc && nstock < 32; i++) {
            unsigned char b[4];
            int fd = open(g.gl_pathv[i], O_RDONLY);
            if (fd < 0) continue;
            if (read(fd, b, 4) == 4) {
                unsigned u = (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3];
                if (u) stock[nstock++] = u;
            }
            close(fd);
        }
        globfree(&g);
    }
    char m[160]; snprintf(m, sizeof m, "%d remote(s) in the device tree", nstock); logmsg(m);
}

static int is_stock(unsigned user) {
    for (int i = 0; i < nstock; i++) if (stock[i] == user) return 1;
    return 0;
}

static void load_maps(void) {
    struct stat st;
    if (stat(MAP_FILE, &st) != 0) { if (nmaps) { nmaps = 0; logmsg("mappings cleared"); } map_mtime = 0; return; }
    if (st.st_mtime == map_mtime && st.st_size == map_size) return;
    map_mtime = st.st_mtime; map_size = st.st_size;
    FILE *f = fopen(MAP_FILE, "r");
    nmaps = 0;
    if (!f) return;
    char line[128];
    while (fgets(line, sizeof line, f) && nmaps < 512) {
        unsigned u, s; int k;
        if (sscanf(line, "%x %x %d", &u, &s, &k) == 3 && k > 0 && k < KEY_MAX) {
            maps[nmaps].user = u; maps[nmaps].scan = s; maps[nmaps].key = k; nmaps++;
        }
    }
    fclose(f);
    char m[64]; snprintf(m, sizeof m, "%d mapping(s) loaded", nmaps); logmsg(m);
}

static int lookup(unsigned user, unsigned scan) {
    for (int i = 0; i < nmaps; i++) if (maps[i].user == user && maps[i].scan == scan) return maps[i].key;
    return 0;
}

static void emit(int type, int code, int value) {
    struct input_event e; memset(&e, 0, sizeof e);
    e.type = type; e.code = code; e.value = value;
    write(ui, &e, sizeof e);
}

static void press(int key) {
    emit(EV_KEY, key, 1); emit(EV_SYN, SYN_REPORT, 0);
    usleep(30000);
    emit(EV_KEY, key, 0); emit(EV_SYN, SYN_REPORT, 0);
}

static int open_ir(void) {
    DIR *d = opendir("/dev/input");
    struct dirent *de;
    int found = -1;
    if (!d) return -1;
    while ((de = readdir(d))) {
        if (strncmp(de->d_name, "event", 5)) continue;
        char p[64], name[128] = "";
        snprintf(p, sizeof p, "/dev/input/%s", de->d_name);
        int fd = open(p, O_RDONLY | O_NONBLOCK);
        if (fd < 0) continue;
        ioctl(fd, EVIOCGNAME(sizeof name), name);
        if (!strcmp(name, IR_NAME)) { found = fd; break; }
        close(fd);
    }
    closedir(d);
    return found;
}

static int open_uinput(int irfd) {
    int fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (fd < 0) return -1;
    ioctl(fd, UI_SET_EVBIT, EV_KEY);
    ioctl(fd, UI_SET_EVBIT, EV_SYN);
    /* every key the IR device can send, plus everything a mapping may send */
    unsigned char bits[KEY_MAX / 8 + 1]; memset(bits, 0, sizeof bits);
    ioctl(irfd, EVIOCGBIT(EV_KEY, sizeof bits), bits);
    for (int k = 1; k < KEY_MAX; k++) if (bits[k / 8] & (1 << (k % 8))) ioctl(fd, UI_SET_KEYBIT, k);
    for (unsigned i = 0; i < sizeof KL_EXTRA / sizeof *KL_EXTRA; i++) ioctl(fd, UI_SET_KEYBIT, KL_EXTRA[i].code);
    struct uinput_setup us; memset(&us, 0, sizeof us);
    us.id.bustype = BUS_VIRTUAL; us.id.vendor = 0x6d31; us.id.product = 0x4952; us.id.version = 1;
    strcpy(us.name, "Mortal1 IR remote");
    if (ioctl(fd, UI_DEV_SETUP, &us) < 0 || ioctl(fd, UI_DEV_CREATE) < 0) { close(fd); return -1; }
    return fd;
}

/* The virtual remote's key layout: the box remote's layout, plus the mapping keys it lacks. */
static void write_kl(void) {
    static char defined[KEY_MAX];
    char out[16384]; size_t o = 0;
    memset(defined, 0, sizeof defined);
    FILE *f = fopen(VENDOR_KL, "r");
    if (f) {
        char line[256];
        while (fgets(line, sizeof line, f)) {
            char *t = line; while (*t == ' ' || *t == '\t') t++;
            if (!strncmp(t, "key", 3) && (t[3] == ' ' || t[3] == '\t')) {
                char *q = t + 3; while (*q == ' ' || *q == '\t') q++;
                if (strncmp(q, "usage", 5)) { long c = strtol(q, NULL, 0); if (c > 0 && c < KEY_MAX) { if (defined[c]) continue; defined[c] = 1; } }
            }
            size_t n = strlen(line);
            if (o + n + 2 < sizeof out) { memcpy(out + o, line, n); o += n; if (line[n - 1] != '\n') out[o++] = '\n'; }
        }
        fclose(f);
    }
    o += snprintf(out + o, sizeof out - o, "# added by m1irmapd for IR remote mappings\n");
    for (unsigned i = 0; i < sizeof KL_EXTRA / sizeof *KL_EXTRA; i++)
        if (!defined[KL_EXTRA[i].code] && o + 64 < sizeof out)
            o += snprintf(out + o, sizeof out - o, "key %d %s\n", KL_EXTRA[i].code, KL_EXTRA[i].label);
    mkdir("/data/system/devices", 0755); mkdir(KL_DIR, 0755);
    int fd = open(KL_FILE ".tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) { logmsg("couldn't write the key layout"); return; }
    write(fd, out, o); fchmod(fd, 0644); close(fd);
    rename(KL_FILE ".tmp", KL_FILE);
}

static void publish(unsigned user, unsigned scan) {
    char b[64];
    int n = snprintf(b, sizeof b, "%lu %04x %04x %d\n", ++seq, user, scan, is_stock(user));
    int fd = open(LAST_FILE ".tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) return;
    write(fd, b, n); fchmod(fd, 0644); close(fd);
    rename(LAST_FILE ".tmp", LAST_FILE);
}

/* ---- frame decoder (from the driver's period printout) ---- */
static int nbits = -1;                /* -1: between frames */
static unsigned frame;
static long long last_frame_us = -1000000000LL;
static unsigned last_user, last_scan;
static int last_key, repeats;
static long long decode_at;           /* when we last took over a code (ms) */
static int decode_owned;              /* that code isn't the box remote's: drop the driver's key */

static void frame_done(long long us) {
    unsigned user = frame & 0xffff, scan = frame >> 16;
    last_frame_us = us; last_user = user; last_scan = scan; repeats = 0;
    publish(user, scan);
    load_maps();
    last_key = lookup(user, scan);
    { char m[64]; snprintf(m, sizeof m, "code %04x %04x -> key %d", user, scan, last_key); logmsg(m); }
    decode_at = now_ms();
    if (last_key) { decode_owned = 1; press(last_key); }
    else decode_owned = !is_stock(user);       /* unknown remote: the driver's key is a stray */
}

static void period(int p, long long us) {
    if (p >= 3000 && p <= 8000) { nbits = 0; frame = 0; return; }        /* leader */
    if (nbits >= 0) {
        if (p >= 300 && p < 1000) nbits++;                                  /* 0 */
        else if (p >= 1000 && p < 2000) { frame |= 1u << nbits; nbits++; }  /* 1 */
        else { nbits = -1; return; }
        if (nbits == 32) { nbits = -1; frame_done(us); }
        return;
    }
    if (p >= 2000 && p <= 2900 && us - last_frame_us < 250000) {            /* repeat */
        last_frame_us = us;
        if (last_key) {
            decode_owned = 1; decode_at = now_ms();
            if (++repeats >= 3) press(last_key);    /* ~1/3 s before repeating, like a held key */
        }
    }
}

static int km = -1;

static void drain_kmsg(void) {
    static char rec[8200];          /* one kmsg record; up to 8 KB, or read() fails EINVAL */
    ssize_t n;
    while ((n = read(km, rec, sizeof rec - 1)) > 0) {
        rec[n] = 0;
        char *msg = strchr(rec, ';');
        if (!msg) continue;
        msg++;
        unsigned long long us = 0;
        sscanf(rec, "%*u,%*u,%llu", &us);
        int v;
        if (sscanf(msg, "period+ =%d", &v) == 1) period(v, (long long) us);
    }
    /* EPIPE: the log overran us; anything else (EINVAL on an oversized record) would repeat
       forever, so skip to the newest message either way */
    if (n < 0 && errno != EAGAIN && errno != EINTR) {
        static int warned;
        if (!warned++) logmsg("kmsg read error, skipping ahead");
        lseek(km, 0, SEEK_END);
        nbits = -1;
    }
}

int main(void) {
    write_str(CODE_PRINT, "1");
    write_str(DBG_LEVEL, "1");
    mkdir(LAST_DIR, 0755); chmod(LAST_DIR, 0755);
    load_stock();
    load_maps();
    write_kl();

    for (int tries = 0; (ir = open_ir()) < 0; tries++) { if (tries > 60) { logmsg("no IR device"); return 1; } sleep(1); }
    ui = open_uinput(ir);
    if (ui < 0) { logmsg("uinput failed"); return 1; }
    usleep(300000);                       /* let Android pick up the new device */
    if (ioctl(ir, EVIOCGRAB, 1) < 0) logmsg("grab failed");
    logmsg("running");
    { int fd = open(READY_FILE, O_WRONLY | O_CREAT | O_TRUNC, 0644); if (fd >= 0) { write(fd, "1\n", 2); fchmod(fd, 0644); close(fd); } }

    km = open("/dev/kmsg", O_RDONLY | O_NONBLOCK);
    lseek(km, 0, SEEK_END);
    int dropping = -1;                   /* driver key we're dropping until its release */

    for (;;) {
        struct pollfd p[2] = { { km, POLLIN, 0 }, { ir, POLLIN, 0 } };
        if (poll(p, 2, 5000) < 0) { if (errno == EINTR) continue; break; }
        if (p[0].revents & POLLIN) drain_kmsg();
        if (p[1].revents & (POLLERR | POLLHUP)) break;
        if (p[1].revents & POLLIN) {
            drain_kmsg();                /* the driver logs a frame before it reports its key */
            struct input_event e;
            while (read(ir, &e, sizeof e) == sizeof e) {
                if (e.type == EV_KEY) {
                    if (e.value != 0 && decode_owned && now_ms() - decode_at < 400) { dropping = e.code; continue; }
                    if (dropping == e.code) { if (e.value == 0) dropping = -1; continue; }
                    emit(EV_KEY, e.code, e.value);
                } else if (e.type == EV_SYN) {
                    emit(EV_SYN, SYN_REPORT, 0);
                }
            }
        }
    }
    unlink(READY_FILE);
    logmsg("IR device lost, exiting");
    return 1;
}
