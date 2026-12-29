/* von_blocks.c: which of the game's five code blocks lies at GAME_BLOCK_AT, for the translated code (sh4_tr.h sh4_ov_*).
   The game's main loop calls the loader (GAME_BLOCK_LOADER), which unpacks a block and calls GAME_BLOCK_LOADED: no code of
   a block is running then. A block is taken only when every instruction word translated from it is in RAM as translated;
   until then, and for a block that is none of ours, the slot's code is interpreted. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include "port.h"
#include "game.h"
typedef uint32_t u32;
#if __has_include("sh4_tr_blocks.h") && !defined(GAME_BLOCK_AT)      /* translated, a game without such blocks */
#include "sh4_tr.h"
const uint16_t *sh4_ov_map;
const sh4_tr_fn *sh4_ov_fns;
u32 sh4_ov_n;
int sh4_ov_id;
const char *sh4_ov_name(int id) { (void)id; return "-"; }
#endif
#if __has_include("sh4_tr_blocks.h") && defined(GAME_BLOCK_AT)
#include "sh4_tr.h"
#include "sh4_tr_blocks.h"                       /* sh4_tr_blocks[]: name, map, functions, count, verify */
const uint16_t *sh4_ov_map;
const sh4_tr_fn *sh4_ov_fns;
u32 sh4_ov_n;
int sh4_ov_id;                                   /* the block's place in sh4_tr_blocks + 1; 0: none */
const char *sh4_ov_name(int id) { return id ? sh4_tr_blocks[id - 1].name : "-"; }
static int loading;
const char *von_block_name(void) { return sh4_ov_id ? sh4_tr_blocks[sh4_ov_id - 1].name : ""; }
int von_block_is_title(void) { return sh4_ov_id && !__builtin_strncmp(sh4_tr_blocks[sh4_ov_id - 1].name, "ZOPEN", 5); }
int von_block_is_game(void) { return sh4_ov_id && !__builtin_strncmp(sh4_tr_blocks[sh4_ov_id - 1].name, "ZGAME", 5); }      /* the arcade mode's block (pnd_speed.c, VON_WIN) */
extern unsigned long von_n_blocks;
void von_block_event(u32 at)
{
    von_n_blocks++;
    extern unsigned long port_frames;
    static int log_ = -1;
    if (log_ < 0) log_ = getenv("VON_BLOCKS") != 0;
    if (at == GAME_BLOCK_LOADER) { sh4_ov_n = 0; sh4_ov_id = 0; loading = 1; return; }
    if (!loading) return;
    for (unsigned i = 0; i < sizeof sh4_tr_blocks / sizeof sh4_tr_blocks[0]; i++)
        if (sh4_tr_blocks[i].verify()) {
            sh4_ov_map = sh4_tr_blocks[i].map, sh4_ov_fns = sh4_tr_blocks[i].fns, sh4_ov_n = sh4_tr_blocks[i].n;
            loading = 0;
            sh4_ov_id = (int)i + 1;
            if (log_) fprintf(stderr, PORT_NAME ": frame %lu: code block %s\n", port_frames, sh4_tr_blocks[i].name);
            return;
        }
    fprintf(stderr, PORT_NAME ": frame %lu: the code block loaded is none of the translated ones: interpreted\n", port_frames);
}
#ifdef SH4_TR_CHECK
/* the checker's child (sh4_tr.c): RAM as a copy of its own at every mirror, as pnd_check.c's child makes one */
#include <fcntl.h>
#include <signal.h>
#include <sys/mman.h>
#include <unistd.h>
int memfd_create(const char *, unsigned);
void sh4_tr_check_child(void)
{
    static const uint32_t at[] = {0x0C000000u, 0x8C000000u, 0xAC000000u, 0x2C000000u, 0x4C000000u, 0x6C000000u,
#ifdef PORT_DC
                                  0x8D000000u, 0x8E000000u, 0x8F000000u, 0x0D000000u, 0x0E000000u, 0x0F000000u,
#endif
    };
    int fd = memfd_create("check-ram", 0);
    if (fd < 0 || ftruncate(fd, PORT_RAM_SIZE) < 0) _exit(90);
    for (size_t off = 0; off < PORT_RAM_SIZE;) {
        ssize_t w = pwrite(fd, (const void *)(uintptr_t)(0x8C000000u + off), PORT_RAM_SIZE - off, (off_t)off);
        if (w <= 0) _exit(90);
        off += (size_t)w;
    }
    for (unsigned k = 0; k < sizeof at / sizeof at[0]; k++)
        if (mmap((void *)(uintptr_t)at[k], PORT_RAM_SIZE, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_FIXED, fd, 0) == MAP_FAILED) _exit(91);
    signal(SIGALRM, SIG_DFL);
    alarm(5);                                    /* a call that waits for one of the port's threads: not compared */
}
#endif
#else
void von_block_event(u32 at) { (void)at; }
const char *von_block_name(void) { return ""; }
int von_block_is_title(void) { return 0; }
int von_block_is_game(void) { return 0; }
#endif
