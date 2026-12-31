/* game.h: the addresses of Virtual-On Oratorio Tangram 5.66 (NAOMI, vonot) that the runtime needs */
#ifndef GAME_H
#define GAME_H
#if defined(PORT_DC)   /* the Dreamcast version, T13004N 1.000 (dcvo/) */
#define GAME_START      0u
#define GAME_INITSCT    0u
#define GAME_INITLIBH   0u
#define GAME_MAIN       0u
#define GAME_ERRNO      0u
/* where its exception code keeps INTEVT */
#define GAME_INTEVT_COPY       0x8C055A50u
#define GAME_NL_LIST_PTRS      0u
#define GAME_MAIN_MODE         0u
#define GAME_SUB_MODE          0u
/* the wait for the V-blank (it reads a clock in a loop: 0C0274D0) */
#define GAME_WAIT_LO           0x0C028DB8u
#define GAME_WAIT_HI           0x0C028DE0u
#define GAME_WAIT_CALLBACK     0x0C0274D0u   /* reads the clock */
#define GAME_WAIT_CALLBACK_N   4u
/* its program modules (Z*54.BIN and ZCHRSEL.BIN, unpacked): one slot */
#define GAME_BLOCK_AT          0x8C270000u
#define GAME_BLOCK_LOADER      0x8C0D2B34u   /* unpacks a module there (called from the main loop only) */
#define GAME_BLOCK_LOADED      0x8C01F124u   /* what it calls when the module is in place (others do too) */
/* texture memory for the statistics overlay's font (pnd_hud.c); not looked for yet */
#define GAME_HUD_TEX           0x7E0000u
#else
#define GAME_START      0u
#define GAME_INITSCT    0u
#define GAME_INITLIBH   0u
#define GAME_MAIN       0u
#define GAME_ERRNO      0u
/* the BIOS's exception code's copy of INTEVT, as for every NAOMI game (Crazy Taxi's port) */
#define GAME_INTEVT_COPY       0x8C000618u
#define GAME_NL_LIST_PTRS      0u
#define GAME_MAIN_MODE         0u
#define GAME_SUB_MODE          0u
/* the wait for the flip: two loops, 0C056058 and 0C056098, that call the idle callbacks 0C0216C0 until it comes */
#define GAME_WAIT_LO           0x0C056058u
#define GAME_WAIT_HI           0x0C0560C0u
#define GAME_WAIT_CALLBACK     0x0C0216C0u
#define GAME_WAIT_CALLBACK_N   0x24u         /* (the whole of it: it goes over the list) */
/* the code blocks the game swaps in and out (five, one at a time) */
#define GAME_BLOCK_AT          0x0C220000u
#define GAME_BLOCK_LOADER      0x0C026DF4u   /* unpacks a block there (called from the main loop only) */
#define GAME_BLOCK_LOADED      0x0C047E64u   /* what it calls when the block is in place */
/* the game's own key in its ROM board's 315-5881 (as MAME and Flycast list it) */
#define PORT_CIPHER_KEY        0x28010715u
/* texture memory this game leaves free, for the statistics overlay's font (pnd_hud.c): 128 KB */
#define GAME_HUD_TEX           0xFE0000u
#endif
#endif
