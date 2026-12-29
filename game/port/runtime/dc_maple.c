/* dc_maple.c (2026-12-28): a Dreamcast's Maple bus: a controller on port A with a memory card (VMU) in its first socket, one on port B when there is a second player.
   A list of frames in RAM is answered when the game starts it (SB_MDST), or at the V-blank when it asked for that (SB_MDTSEL); a frame: see
   naomi_maple.c. Written from the bus's behaviour, with Flycast's maple_devs.cpp read as the description of what the devices answer.
   The card is vmu.bin in the save folder, 128 KB, blocks as the card holds them; made and formatted when it is not there.
   DC_KEYS2=FRAME:BUTTONS(hex):FRAMES,...: player 2's buttons, for tests (and the second controller is there).
   VO_PLAY=N, VO_PLAY_KIND=d: from render N the same player as tools/flycast_prof.py's. DC_MAPLE_LOG=N: the first N frames. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "port.h"
#define REG(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define F_PAD 0x01000000u
#define F_CARD 0x02000000u
#define F_LCD 0x04000000u
#define F_CLOCK 0x08000000u
void hw_raise_later(int bit, unsigned us);
extern unsigned long port_frames;
static uint8_t card[0x20000];
static char card_path[1200];
static long log_;
static struct { uint32_t on; int x, y, l, r, there; } pad[2];

static uint32_t keys2(void)
{
    uint32_t on = 0;
    for (const char *s = getenv("DC_KEYS2"); s && *s; s = strchr(s, ',') ? strchr(s, ',') + 1 : 0) {
        unsigned long at, n; unsigned b;
        if (sscanf(s, "%lu:%x:%lu", &at, &b, &n) == 3 && port_frames - at < n) on |= b;
    }
    return on;
}
void dc_pad(int port, int there, uint32_t on, int x, int y, int l, int r)
{
    static int second = -1;
    if (second < 0) second = getenv("DC_KEYS2") != 0;
    if (port && second) there = 1, on |= keys2();
    static long from = -1;
    if (from < 0) { const char *e = getenv("VO_PLAY"); from = e ? atol(e) : 0; }
    if (from && (long)port_frames >= from) {
        static struct { uint32_t rnd, held, t; int jx, jy; unsigned long last; } who[2] = { { .rnd = 12345 }, { .rnd = 54321 } };
#define rnd who[port].rnd
#define held who[port].held
#define t who[port].t
#define jx who[port].jx
#define jy who[port].jy
#define last who[port].last
        if (port_frames != last && port_frames % 12 == 0) {
            static const uint32_t dir[4] = { 16, 32, 64, 128 };
            rnd = rnd * 1103515245u + 12345u;
            const uint32_t q = rnd >> 8;
            held = q & 3 ? dir[(q >> 2) & 3] : 0;
            if (q & 16) held |= 4;
            if (!(q & 0x60)) held |= 0x400;
            if (!(q & 0x180)) held |= 0x200;
            if (!(q & 0x600)) held |= 2;
            t = (q >> 11) & 3, jx = (q & 0x6000) == 0 ? -128 : (q & 0x6000) == 0x2000 ? 127 : 0, jy = (q & 0x38000) == 0 ? -128 : 0;
        }
        last = port_frames;
        on = held, x = jx, y = jy, r = t & 1 ? 255 : 0, l = t & 2 ? 255 : 0;
        /* VON_WIN=1 (pnd_speed.c): nothing by chance outside a fight. The title and the menu: Start and A by turns; machine select: right n times
           for the n-th game, then A; versus and training (never meant): B, and on the menu one up after it; the ending: nothing */
        static int win = -1;
        if (win < 0) win = (getenv("VON_WIN") && atoi(getenv("VON_WIN"))) || getenv("VON_AI");
        if (win && !port) {
            extern const char *von_block_name(void);
            static char where; static unsigned long since; static int games, up;
            const char *b = von_block_name(), w = b[0] == 'Z' ? b[1] : 0;             /* O(PEN), C(HRSEL; ZCABLEVS: as versus), G(AME), V(S), T(RAINING), E(NDING) */
            if (w != where) { if (w == 'O' && (where == 'V' || where == 'T')) up = 1; if (w == 'G') games++; where = w, since = port_frames; }
            const unsigned long at = port_frames - since; const int now = at % 50 < 4;
            if (w != 'G') {
                on = 0, x = y = l = r = 0;
                if (w == 'O' && now) { if (up && at >= 50) { on = 16; if (at % 50 == 3) up = 0; } else on = at / 50 % 2 ? 4 : 8; }
                else if (w == 'C' && b[2] == 'H' && now && at >= 100) on = at < 100 + 50ul * (unsigned)(games % 2 + 2 * (games / 2 % 7)) ? (at / 50 % 2 && games % 2 && at < 200 ? 128 : 32) : 4;
                else if ((w == 'V' || w == 'T' || w == 'C') && now && b[2] != 'H') on = 2;
            }
        }
#undef rnd
#undef held
#undef t
#undef jx
#undef jy
#undef last
    }
    {                                            /* VON_AI=N: a player who looks (von_ai_dc.c), in the arcade mode's block */
        extern int von_ai_dc(unsigned long frame, uint32_t *on, int *l, int *r), von_block_is_game(void);
        if (!port && von_block_is_game() && von_ai_dc(port_frames, &on, &l, &r)) x = y = 0;
    }
    __typeof__(pad[0]) p = { on, x, y, l > 255 ? 255 : l, r > 255 ? 255 : r, there };
    pad[port] = p;
}

static uint32_t swap32(uint32_t v) { return v >> 24 | ((v >> 8) & 0xFF00u) | ((v << 8) & 0xFF0000u) | v << 24; }
static void w16(uint8_t *p, unsigned v) { p[0] = (uint8_t)v, p[1] = (uint8_t)(v >> 8); }
static void format_card(void)
{
    uint8_t *root = card + 255 * 512, *fat = card + 254 * 512;
    memset(card, 0, sizeof card);
    memset(root, 0x55, 16);
    static const uint16_t info[] = { 255, 0, 255, 254, 1, 253, 13, 0, 200, 31, 0, 0 };
    for (unsigned i = 0; i < 12; i++) w16(root + 0x40 + 2 * i, info[i]);
    static const uint8_t when[8] = { 0x19, 0x99, 0x09, 0x09, 0, 0, 0, 3 };
    memcpy(root + 0x30, when, 8);
    for (int i = 0; i < 256; i++) w16(fat + 2 * i, i < 241 ? 0xFFFC : i == 241 || i >= 254 ? 0xFFFA : (unsigned)i - 1);
}
static void save_block(uint32_t at, uint32_t n)
{
    FILE *f = fopen(card_path, "r+b");
    if (!f) { f = fopen(card_path, "wb"); at = 0, n = sizeof card; }
    if (!f) { static int said; if (!said++) fprintf(stderr, PORT_NAME ": cannot write %s\n", card_path); return; }
    fseek(f, (long)at, SEEK_SET), fwrite(card + at, 1, n, f), fclose(f);
}
void dc_maple_init(void)
{
    const char *e = getenv("DC_MAPLE_LOG");
    log_ = e ? atol(e) : 0;
    REG(0xA05F6CE8u) = 1;
    snprintf(card_path, sizeof card_path, "%s/vmu.bin", port_save_dir());
    FILE *f = fopen(card_path, "rb");
    size_t n = f ? fread(card, 1, sizeof card, f) : 0;
    if (f) fclose(f);
    if (n != sizeof card) format_card(), save_block(0, sizeof card);
}

/* a device's own words: what it is */
static int describe(uint32_t *o, uint32_t f, uint32_t a, uint32_t b, uint32_t c, const char *name, unsigned idle, unsigned most)
{
    uint8_t *p = (uint8_t *)o;
    o[0] = f, o[1] = a, o[2] = b, o[3] = c;
    p[16] = 0xFF, p[17] = 0;
    memset(p + 18, ' ', 90), memcpy(p + 18, name, strlen(name));
    static const char by[] = "Produced By or Under License From SEGA ENTERPRISES,LTD.";
    memcpy(p + 48, by, sizeof by - 1);
    w16(p + 108, idle), w16(p + 110, most);
    return 28;
}
/* a frame in: the answer's words in out, its header first */
static int answer(int port, const uint32_t *in, uint32_t *out)
{
    const unsigned cmd = in[0] & 0xFF, to = in[0] >> 8 & 0xFF, from = in[0] >> 16 & 0xFF, unit = to & 0x3F;
    int n = 0, say = 7;                          /* 7 done, 5 what it is, 8 data; 0xFE no such function, 0xFD no such command */
    uint32_t *o = out + 1;
    if (unit == 0x20 || unit == 0) {
        switch (cmd) {
        case 1: case 2: n = describe(o, F_PAD, 0xFE060F00u, 0, 0, "Dreamcast Controller", 0x01AE, 0x01F4), say = cmd + 4; break;
        case 3: case 4: break;
        case 9: {
            uint8_t *p = (uint8_t *)(o + 1);
            uint32_t on = pad[port].on;
            if ((on & 0x30) == 0x30) on &= ~0x30u;
            if ((on & 0xC0) == 0xC0) on &= ~0xC0u;
            o[0] = F_PAD, w16(p, (~on & 0xFFFF) | 0xF901), p[2] = (uint8_t)pad[port].r, p[3] = (uint8_t)pad[port].l;
            p[4] = (uint8_t)(pad[port].x + 128), p[5] = (uint8_t)(pad[port].y + 128), p[6] = p[7] = 0x80, n = 3, say = 8;
            break;
        }
        default: say = 0xFD;
        }
    } else if (unit == 1 && port == 0) {
        const uint32_t f = in[1], at = swap32(in[2]), block = at & 0xFF, phase = at >> 16 & 0xFF;
        switch (cmd) {
        case 1: case 2: n = describe(o, F_CARD | F_LCD | F_CLOCK, 0x403F7E7Eu, 0x00100500u, 0x00410F00u, "Visual Memory", 0x7C, 0x82), say = cmd + 4; break;
        case 3: case 4: break;
        case 10:
            o[0] = f, say = 8;
            if (f == F_CARD) memcpy(o + 1, card + 255 * 512 + 0x40, 24), n = 7;
            else if (f == F_LCD) o[1] = 0x02101F2Fu, n = 2;
            else say = 0xFE;
            break;
        case 11:
            o[0] = f, o[1] = in[2], say = 8;
            if (f == F_CARD) memcpy(o + 2, card + block * 512, 512), n = 130;
            else if (f == F_LCD) memset(o + 2, 0, 192), n = 50;
            else if (f == F_CLOCK) {
                time_t now = time(0);
                struct tm *t = localtime(&now);
                uint8_t *p = (uint8_t *)(o + 1);
                w16(p, (unsigned)t->tm_year + 1900), p[2] = (uint8_t)(t->tm_mon + 1), p[3] = (uint8_t)t->tm_mday, p[4] = (uint8_t)t->tm_hour, p[5] = (uint8_t)t->tm_min, p[6] = (uint8_t)t->tm_sec, p[7] = 0;
                n = 3;
            } else say = 0xFE;
            break;
        case 12:
            if (f == F_CARD) {
                const uint32_t len = ((in[0] >> 24) - 2) * 4, a = block * 512 + phase * 128;
                if ((in[0] >> 24) > 2 && a + len <= sizeof card) memcpy(card + a, in + 3, len), save_block(a, len);
            } else if (f != F_LCD && f != F_CLOCK) say = 0xFE;
            break;
        case 13: case 14: break;
        default: say = 0xFD;
        }
    } else { out[0] = 0xFFFFFFFFu; return 1; }
    if (say >= 0xFD) n = 0;
    out[0] = (uint32_t)say | from << 8 | (to | (unit == 0x20 || unit == 0 ? (port ? 0x20u : 0x21u) : 0)) << 16 | (uint32_t)n << 24;
    return n + 1;
}
static uint32_t *ram_at(uint32_t a) { return (a & 0x1C000000u) == 0x0C000000u ? (uint32_t *)(uintptr_t)PORT_CANON(a) : 0; }
static void run_list(void)
{
    uint32_t addr = REG(0xA05F6C04u) & 0x1FFFFFE0u;
    const int swap = REG(0xA05F6CE8u) == 0;
    for (int guard = 0; guard < 256; guard++) {
        uint32_t *e = ram_at(addr);
        if (!e) break;
        const uint32_t h = e[0], words = (h & 0xFF) + 1, port = h >> 16 & 3;
        if ((h >> 8 & 7) == 0) {
            static uint32_t in[260], out[260];
            uint32_t *to = ram_at(e[1] & 0x1FFFFFE0u);
            int n = 1;
            for (uint32_t i = 0; i < words; i++) in[i] = swap ? swap32(e[2 + i]) : e[2 + i];
            out[0] = 0xFFFFFFFFu;
            if (port == 0 || (port == 1 && pad[1].there)) n = answer((int)port, in, out);
            if (log_ > 0 && port < 2 && n > 1) log_--, fprintf(stderr, "maple: %08X %08X %08X -> %08X %08X %08X\n", in[0], words > 1 ? in[1] : 0, words > 2 ? in[2] : 0, out[0], n > 1 ? out[1] : 0, n > 2 ? out[2] : 0);
            for (int i = 0; to && i < n; i++) to[i] = swap ? swap32(out[i]) : out[i];
            addr += (2 + words) * 4;
        } else addr += 4;
        if (h >> 31) break;
    }
    hw_raise_later(12, 50);
}
/* the V-blank (hw.c): a list the game leaves to it */
void dc_maple_vblank(void) { if ((REG(0xA05F6C10u) & 1) && (REG(0xA05F6C14u) & 1) && REG(0xA05F6C04u)) run_list(); }
int naomi_maple_read(uint32_t a, uint32_t *v) { if (a != 0xA05F6C18u) return 0; *v = 0; return 1; }
int naomi_maple_write(uint32_t a, uint32_t v)
{
    if (a != 0xA05F6C18u) return 0;
    if ((v & 1) && (REG(0xA05F6C14u) & 1) && !(REG(0xA05F6C10u) & 1)) run_list();
    return 1;
}
