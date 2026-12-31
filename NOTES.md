# Virtual-On Oratorio Tangram (NAOMI, 5.66) -> Pinedra SPEC VR2 on MiSTer
Goal: arcade version; Dreamcast disc is reference only. Originals in .. are never changed. Builds run in the podman image `vo-build` (build/Containerfile).

## Known (2026-12-27)
- vonot.zip matches MAME. Resident program 320 KB at 0C020000, entry 0C021000. Data region 0D800000 (3.5 MB from ROM 0A0000) holds zlib streams, five of them code (blocks/, named by ROM offset).
- One block slot, 0C220000, swapped at run time. Seen loaded: 1978B0 (attract), 0A0344 (briefly, between modes/missions), 11DD70 (fights). 0B3ECC and 2037EC not seen loaded; their pointers say the same slot.
- 1 render a refresh in fights. Real work a frame (idle loop out, tools/idle.txt): median 1.48M, p99 1.89M SH-4 instructions. 92% in the resident program; ~72% in 0C023800-0C025FFF; 293 instructions are half the work. (Pinedra's Crazy Taxi: 1.5-1.8M.)
- Idle loop: 0C056058 / 0C056098 call the callback list 0C0216C0 until the flip.
- Graphics: no render-to-texture in about 26,000 renders. Fixed tile clip 640x448. Colour clamp IS used (title fades): core lacks it.
- Open model mismatches: frames/run2 render 8400 (missing swirls and robot part), play1 render 1200 (white READY fade missing), 4200/7500/8100 (small, unexplained).
- 60% rough code overlap with the Dreamcast build (function openings only).

## Tools (tools/)
flycast_tadump.py, Pinedra's flycast_entry.py, flycast_prof.py: apply in that order to a clean flycast v2.7. run_flycast.sh runs it headless. PND_PLAY=900 = scripted player. work.py = the work-per-frame report. Entry state: frames/run2/entry_*.

## The missing "READY" fade: cause found

Table fog. The core works fog out only at a polygon's corners (SPEC_VR2 decision PV4, open); the fade is one big polygon.
With fog per pixel the model matches Flycast 100 % (play1 render 1200). Looks only, not a blocker. Later: split big fogged
polygons in the port, or change the core.

## The PC version (2026-12-27): `game/`

First as the original program all interpreted (`build/native/von`), in the runtime of Crazy Taxi's NAOMI port. Verified on
this PC: attract mode, coin, start, machine select, missions 1 and 2, win, lose, replay, continue, by automatic presses
(9,355 frames in one run, no crash). The sound output has signal and does not clip; nobody has listened to it yet, and the
pictures were looked at, not compared pixel by pixel with Flycast's.

- `game/play.sh` a window on the desktop; `game/run.sh` a hidden display for tests, e.g.
  `./run.sh -e PND_STATS=600 -e VO_PLAY=1300 --data data --seconds 240 --keys "900:C,1000:C,1100:C" --screenshot-every 300 out/d`
  (`VO_PLAY=N`: random play from frame N; `../tools/shots.py out/d out/d.png` a contact sheet).
- Build: `podman run --rm --security-opt label=disable -v $PWD:/work -w /work vo-port python3 tools/10-port/native_build.py`
- `game/data/` is game and BIOS data: never publish (in .gitignore).

What Virtual-On needed beyond Crazy Taxi's runtime:
- `naomi_maple.c`: its controls-board firmware uses the BIOS's meanings of 0x13 (keep) and 0x17 (send), Crazy Taxi's has them
  swapped; and each answer starts with the board's number. Twin sticks: right stick, trigger and turbo are player 2's switches.
- `naomi_cipher.c`: the ROM board's 315-5881 for real (from Flycast), game key 0x28010715. Text and logos go through it.
- `von_stubs.c`, `game.h`, `port.conf`: Crazy Taxi's kernels, worker and replay pins taken out.

Open:
- About 8 s of black screen at the start (the game's own start-up work, plus its wait; not looked into).
- With "I/O BD IS NOT CONNECTED" (before the fix) the program ended in an unknown instruction at 8C000120 after ~30 s:
  probably the board's restart into the BIOS, which this runtime has not. Test menu exit may do the same.
- Not tried: test menu, two players, a whole game to the end.

## Translation (2026-12-27)

The whole game as C translated from its own code by Crazy Taxi's translator (`game/translator/`, changed to take several
images): the resident program and each of the five blocks is an image of its own; 0.05 % or less of the instructions are
still interpreted (about 500 a frame).

- `tools/funcs.py` finds each image's functions (`tr/*.txt`); `tools/entries.py` adds the addresses a run handed over at
  (`SH4_TR_MISSES=FILE`) to `tr/*.ent`; `game/tools/10-port/von_tr.py` translates; `game/build.sh -t` does that and builds
  `von.tr` (translated) and `von` (interpreted).
- Block switch: the one loader is 0C026DF4, called from the main loop only; it calls 0C047E64 when the block is in place.
  `von_blocks.c` drops the old block at the first and takes the new one at the second, after its code's checksum matches.
- Checked in the running game (`SH4_TR_CHECK` build: each function's first two calls both ways, all registers and every
  write compared, both on one artificial clock): 2,063 functions, 3,796 calls, 0 different, 178 not comparable. Blocks 0B3ECC
  and 2037EC never loaded in any run: translated, never run.
- PC: fights 58-60 fps (interpreted 30-55), software-drawn picture included.
- Real work a frame, waits taken out: 1.2-3.0 M instructions, about 1.35 M in most fight stretches (the emulator said 1.48 M median). The
  earlier 4-5 M was the idle callbacks at 0C0216C0-0C0216E2 not counted as waiting.
- MiSTer program: `build/native/von.mister`, 103 MB (image `vo-port-arm`, PORT_TR=1 PORT_ARM=1 PORT_TR_THUMB=1, then
  stripped). Ran 21,810 frames headless under qemu-arm with no crash. Never run on a MiSTer: speed there unknown.
- Next: the MiSTer (needs the user's OK and access): speed, picture on the core, sound, controls. Then the hot functions
  (293 instructions are half the work) by hand, as Crazy Taxi did to go from 30 to 60.

## On the MiSTer (2026-12-27, user's permission to copy into and run from games/virtualon only)

- `/media/fat/games/virtualon`: `von.mister`, `data/`, `run.sh` and `Virtual-On.mgl` (from `game/mister/`). `sh run.sh` loads the
  core, sets the ARM's clock (VON_MHZ, default 1000), plays, puts clock and menu back. Menu entry: `/media/fat/Scripts/virtual-on.sh` (from `game/mister/`, added 2026-12-28 at the user's request; tested by ssh, start and leaving).
- Picture right in attract, select, missions 1-2 (core 0.2.3). Core 5-10 ms a frame: not the limit.
- Speed at 1000 MHz: logos/title 46-53 fps, select 27, fights 29-31 (two vsyncs a frame). 1200 MHz: 0-3 fps more.
- Profile (`PND_PROF`, `tools/sim/prof_arm.py`): 35 % of the game thread is the idle loop (0C0216C0, 0C055F00), so work is
  about 21 ms a fight frame. The wait is NOT recognised by the profiler (0 waiting): check whether PND_WAIT_NAP naps at all.
- Second core busy with sound: the sound CPU's interpreter `step_arm`, `render_channel`. Sound thread late at scene changes.
- User saw flicker (2026-12-27): fields (half frames) by default on an interlaced analog output, at 30 fps. run.sh now sets
  PND_VR2_FIELD=0 (whole frames), same speed. User has not yet confirmed it is gone.
- (Controller and sound since tried by the user: controls work, sound better, 2026-12-27.)

## Speed (2026-12-27): fights from 30 to 60 fps

Work of the game thread a frame on the MiSTer at 1000 MHz, medians of the scripted play (`tools/bench.sh NAME`, budget about 15.5-16.5 ms):

| build | title | select | fights |
|---|---|---|---|
| before (one-test memory access) | 9.4 | 25.5 | 23.3 |
| fewer safe points, QACR and queue writes direct | 8.2 | 25.3 | 21.6 |
| the four 3D loops by hand | 7.9 | 18.9 | 14.7 |
| + select's light, angle search, ball test, two more vertex formats | 8.4 | 11.7 | 14.3 |

- 280 s of play (14,560 frames): in most stretches 99 % of frames under 16 ms, the worst thousand had 5 % over 16.5. fps averages of
  48-58 include one-off pauses of 0.5-1 s when a stage loads (0C039B30 and its like, unpacking): not worked on.
- `translator/rt/von_kernel.c`: the routines by hand (list at its top); `von_tr.py` puts the call at the translated function's entry,
  which goes on where the hand version returns 0. `VON_NATIVE=0` switches them off.
- Checks: `tools/check_build.sh` (needs a fresh `build.sh -t` or `von_tr.py`), then `[FROM=frame] tools/check_hand.sh SECONDS EVERY`: hand
  version against the interpreter, 0 of about 44,000 calls different (first 1,947 frames and frames 6,500-9,846). The translation
  itself (`VON_NATIVE=0 SH4_TR_CHECK=1` with von.chk): 1,486 functions, 2,653 calls, 0 different, 167 not comparable.
- Did NOT help: -Oz, register file in locals for everything (code twice the size), assembly memory access.
- `SH4_PERIOD` is 1024 (safe point every 1024 instructions, was 256): one cost ~200 ARM instructions.
- (0C024F80 is used after all, see 2026-12-28.) Vertex formats 0C024EC0, 0C024EE0 never seen: left to the translation. The game's own off-screen test (0C0259D8) never
  rejects anything (it shifts once too often): the hand version leaves it out.
- `tools/icsim.sh NAME`: instructions and cache misses per function in a fight, under qemu.
- 800 MHz has not been measured with these changes; 1000 has little to spare.

## 2026-12-28: what VR2, the sound driver and the second core taught

The deadline: a frame's work must end about 15.5 ms after the V-blank, not 16.7 (of frames with 15.75 ms of work half are late, of 16.25 all).
Count late frames by work + wait (`game/tools/hitch.py`), not by work over 16 ms: that showed 2 % where 5-8 % were late.

### SPEC VR2
- Its area for the TA's words is written straight from the program, through the CPU's write-combining buffers. These are each CPU's own:
  the thread that wrote drains them (`pnd_vr2_wc_drain`) before the frame is started.
- The bytes must be the game's in the game's order. Two writers would need reserved places; one queue with one writer needs none.
- Core 5-10 ms a frame; up to 17 ms after STARTRENDER in the first seconds of a round (full-screen explosions, Sanctuary worst): there
  the core itself is late now and then.
- The FPGA bridge is shared: MiSTer's main program polls it without a pause, and that slows the game thread's memory by a quarter whenever
  both run at once. Making the sound cheaper therefore made fights SLOWER (14.3 -> 18.4 ms), since main got the time.

### Sound driver
- The AICA's ARM7 program is translated to C (`port/runtime/aica_tr_von.h`) and channels are rendered 16 samples at a time (`aica.c`). Exact: 262,144
  runs and 3.67 M blocks compared, 0 different. `PND_AICA_CHECK=1` compares, `PND_AICA_OLD=1` is the old way.
- The game loads sound memory in small pieces and polls the bus (FFST) up to 65,000 times a load; each poll read the clock by a system call. Now
  `PND_FFST_SPIN=40` polls share one: about half of the old sound-loading pauses.

### Second core
- `port/runtime/von_worker.c`: everything for the TA goes through one queue in the game's order; parts of models go as jobs (points, light,
  strips, clipping) that the worker computes and writes. `VON_WORKER=0` off, `VON_WORKER_CHECK=1` compares every frame (0 of 8,212 on the
  MiSTer with the first version; 0 of 34,258 on the PC with clipping and the worker late on purpose; `=2` puts faults in, and they are found).
- **Which core matters.** All USB interrupts are core 0's; a connected DualSense makes 20,000 a second, 1.5-2.5 ms of every frame of a thread
  there. `PND_SWAP_CORES=1` (run.sh's default): the game thread on core 1, worker, ticker and copy thread on core 0. Temjin's first fight
  with the pad on: 14.3 -> 11.6 ms median, late frames 23 and 26 % -> 3.8 and 3.5 %. Tests without the pad connected hid this for a day.
- EVERY pin has to go through `pnd_core()`: `pnd_dev.c` pinned the game thread again at the device's opening, onto the worker's core, and the
  game stood still.
- The busy-wait hold (first 90 % by the sound thread, then the worker staying awake) is not needed with the swap: main shares the game's core and
  gets nothing while the game works. Late frames 3.4, 2.7 % with it; 2.4, 2.8 % without. Off with the swap, still on without.
- Nothing outside the game's process is changed but the ARM's clock. Checked: cores, priorities and interrupt masks of every other thread are the same
  before, during and after the game, and after `kill -9` of game and script. The clock goes back too (`run.sh`, with a guard process).
- Controls with the swap: 290 key events, 0 lost, median 1.0 ms to the core, menu 5 of 5.

### The profiler
The process-wide timer hardly ever hit the game thread while another thread spun. `PND_PROF_GAME=1` samples that thread alone. Re-check of what
rested on the old numbers: vertex work is 27-30 % of a heavy frame (had said 15-20: decision right); clipped parts 4-7 % (had said 16);
0C024F80 "never seen" was WRONG (10 % of the attract mode's close scenes: by hand now); hand-written routines: 26.3 ms without, 15 with: right.

### Pauses over 50 ms
`PND_SLOW=1` (default) logs each with what it read; `game/tools/slow.py LOG` names the files. All are the game's own loading, between screens (black, or the
still SEGA logo); none in a fight in any run so far:

| when | ms | what |
|---|---|---|
| program start | 1,570 | sound memory set up, 590,000 polls |
| before the title | 150 + 300 | OPEN.BIN; title and logo pictures |
| SEGA logo, attract | 80-140 | a demo stage's and machines' files, sound (*.SE) |
| coin -> select | 65 + 400 | CHRSEL.BIN; SRB1TEX, SELDAT, SEL2D1 |
| machine chosen | 500-650 + 180 + 80-120 | the machine's models and motion; GAME.BIN; sound |
| mission screen | 75-95 | ZINT_STGn, ZIDN_*, ZGRID1P |
| before the fight | 540-690 | the stage's .TEX and .MRG, ZGAMECGM, sound |
| continue screen | 195 | ZCNT* |

### Game data
- The ROM has an ISO 9660 directory at 80A000 (`game/tools/isodir.py`; the volume's first sector is 40904): every file by name.
- GAME.BIN's tables: stages at 0C32A528, machines at 0C32A57C (numbers in `game/tools/covreport.py`). The arcade's ten missions are a list in RAM: stage
  0C1A9708 + 68h * n, opponent + 30h, name + 50h. `VON_POKE` puts others there (`game/tools/cover.sh`).
- Sticks: dead zone 24 of 127 for both, in `platform.c`; the game's stick switches close past 48 and open under 36. A stick held at (3, -6) or (16, -17) closed none in 940
  polls (`PORT_STICKS`); the user's own pad rests at (2, -7), (1, -1), and closed none on the MiSTer. The menu and the camera use the same switches.
- L1 + R1 + Options shows frames a second (bottom left). It cannot be in the OSD without building the core anew.

### The queue's length, and code that was still interpreted
With 256 places the game thread stood waiting on a full queue (2.6 ms a frame against Bradtos); with 1024 it was never full in the fights
looked at. The runs' `SH4_TR_MISSES` gave 183 more places to enter translated code (`tools/entries.py`, then `build_arm.sh -t`): 20 left of about 200 a run;
about 570 instructions a frame (0.05 %) are still interpreted.

## Coverage on the MiSTer (2026-12-28, the tagged build, 1000 MHz, DualSense connected, automatic play)
`game/tools/cover.sh` plays, `game/tools/covreport.py` makes this table, `game/tools/pauses.py` the pauses. "Late" is a frame that missed its V-blank.

| player | stage | opponent | ended | fight frames | work median / 99 % ms | late: first 5 s | late: after | pauses > 50 ms in the fight | interpreted a frame |
|---|---|---|---|---|---|---|---|---|---|
| temjin | Airport | Temjin | ok | 2095 | 11.2 / 13.4 | 26 of 198 | 0 of 1897 (0.0 %) | none | 548 |
| apharmd_b | Sanctuary (sanc_o) | Dordray | ok | 2024 | 11.0 / 13.4 | 62 of 258 | 24 of 1766 (1.4 %) | none | 569 |
| grys_vok | Abandoned Quarry (dokutu) | Bal-Bados | ok | 1072 | 10.2 / 11.8 | 14 of 258 | 2 of 814 (0.2 %) | none | 631 |
| apharmd_s | Storage Depot (factory) | Cypher | ok | 928 | 11.6 / 13.9 | 40 of 297 | 10 of 631 (1.6 %) | none | 570 |
| stein_vok | Undersea Plant (water) | Grys-Vok | ok | 2117 | 9.9 / 11.8 | 12 of 297 | 1 of 1820 (0.1 %) | none | 541 |
| specineff | Ascent Corridor (duct) | Bal (bks) | ok | 2073 | 10.7 / 12.0 | 7 of 299 | 3 of 1774 (0.2 %) | none | 561 |
| raiden | Floating Carrier | Raiden | ok | 1707 | 11.8 / 14.1 | 43 of 299 | 26 of 1408 (1.8 %) | none | 578 |
| 1080sp | Sanctuary (sanc_b) | Fei-Yen Kn | ok | 2046 | 11.7 / 13.6 | 40 of 257 | 36 of 1789 (2.0 %) | none | 563 |
| apharmd_c | Autobahn | Angelan | ok | 2067 | 11.3 / 13.7 | 17 of 297 | 9 of 1770 (0.5 %) | none | 547 |
| bal_bados | Water Front (yakei) | Specineff | ok | 2120 | 11.3 / 13.4 | 3 of 297 | 0 of 1823 (0.0 %) | none | 536 |
| cypher | Death Trap | Apharmd C | ok | 1956 | 10.6 / 12.5 | 11 of 299 | 2 of 1657 (0.1 %) | none | 562 |
| angelan | Space Dock (vo1dock) | Stein-Vok | ok | 1587 | 9.9 / 11.7 | 6 of 299 | 0 of 1288 (0.0 %) | none | 558 |
| fei_yen | Space Station (ssstage) | 10/80 Special | ok | 1872 | 11.5 / 15.4 | 41 of 299 | 40 of 1573 (2.5 %) | none | 577 |
| dordray | Space Dock (dockdc) | Ajim | ok | 1590 | 14.2 / 17.1 | 37 of 299 | 258 of 1291 (20.0 %) | none | 625 |
| random | Unholy Cathedral (cath) | Bal (bbs) | ok | 1297 | 11.8 / 13.4 | 25 of 299 | 6 of 998 (0.6 %) | none | 573 |
| temjin | Distorted Shrine (penalty) | Bradtos | ok | 1207 | 16.6 / 19.9 | 6 of 198 | 938 of 1009 (93.0 %) | none | 628 |
| cypher | Tangram's (final) | Tangram | ok | 2010 | 8.5 / 10.4 | 0 of 299 | 0 of 1711 (0.0 %) | none | 553 |
| raiden | Autobahn | Apharmd B | ok | 1467 | 9.7 / 12.0 | 11 of 299 | 18 of 1168 (1.5 %) | none | 569 |
| fei_yen | Airport | Apharmd S | ok | 1532 | 10.7 / 21.9 | 18 of 299 | 26 of 1233 (2.1 %) | none | 569 |
| custom | - | - | ok | 1412 | 11.5 / 20.9 | 27 of 294 | 40 of 1118 (3.6 %) | none | 575 |

20 runs, 0 crashes, no pause over 50 ms in a fight. Open: **Bradtos is slow throughout (93 % late, 16.6 ms median)**, Dordray against Ajim 20 %, and the first 5 s of
most rounds. Bradtos's time is spread over hundreds of the game's own functions, none over 3 %.

| mode or version | on the MiSTer |
|---|---|
| attract mode, title, coin, machine select, mission screen, fight, win, lose, continue | tested |
| all 14 machines on the select screen, random select | tested |
| all 17 stages in the table, all 19 opponents | tested, first round, by the list in RAM |
| custom load (needs a memory card in the cabinet) | shows its crossed-out screen, then another machine is taken |
| a whole game in order, the ending (ENDING.BIN) | NOT tested |
| two linked cabinets (NETVS.BIN) | NOT tested: no link in the port |
| test menu | NOT tested |
| ZDOCK, no name in the stage table | not reachable by it; its .MRG is read with vo1dock |
| Dreamcast version | not ported, reference only |

## Corrections (2026-12-28, after the user's own test)
- **The Temjin against Temjin row above is wrong**: it is an earlier run's (out/cov_all: 11.3 ms, 0.2 % late). The tagged build's own run (out/cov_final) had 13.8 ms
  and 19 % late from frame 2000 on, 35-40 fps in its slow stretches, half of the opening's frames late. The user saw the same. The other rows agree with the tagged build's runs.
- **Machine select is about 44 fps, 35-38 with Temjin shown**, though its work is only 7 ms (Temjin 13): the table never covered it. Cause open.
- 15 frames in a row of 87-89 ms, five vsyncs each, in the user's session (e.g. 5068-5082, 7287-7301), nothing being loaded: perhaps the game's own slow motion at a round's end. Open.
- Two players: only by a network link between two cabinets (the program's texts: NETWORK VERSUS, MASTER / SLAVE SITE, COMMUNICATION BOARD); the port has no link. OUT OF SCOPE (user, 2026-12-28).

## The seeing player (2026-12-28)
`VON_AI=FRAME` (`game/port/runtime/von_ai.c`): reads both machines' records in RAM and plays by sticks and buttons only. On the PC: `game/tools/ai_pc.sh`,
`game/tools/ai_search.py STAGE:ENEMY FIGHTS` (many at a time, nothing drawn). Player's record 0C1A6214, opponent's 1174h on: +28 heading (4000h is -x), +38 x, +40 z,
+70 energy (high half), +1A8 +1AC +1B0 weapon gauges. The mission list's name belongs to the entry AFTER it: Bradtos is mission 6, Tangram 10.
A jump (sticks outward) turns the machine to its opponent.

## Data from unmodified MAME files (2026-12-28)
`game/mister/make_data.py ROMS_DIR DATA_DIR`: rom.bin, bios.bin and the start's memory from vonot.zip and naomi.zip alone. The memory is copies of parts of both; about 72 KB (system) and
34 KB (sound) of the BIOS's working data are left zero. On the PC: start, title, select, a fight won, mission 2 as with the old data. Not yet tried on the MiSTer; sound not compared.
Temjin mirror, five runs without a pad connected: 11.0-11.3 ms, 0 % late after the opening; opening 54 fps; select 36-38 fps. The slow runs may be the pad's USB load: to be tested with it on.

## Building from the repository and the MAME files alone (2026-12-28)
`game/tools/10-port/make_inputs.py ROMS_DIR` makes the data, `blocks/`, `tr/res.bin` and the sound program's translation; then `build.sh -t` or `build_arm.sh -t`. Checked in an empty
folder: all 125 files of `game/build/native/tr` and `aica_tr_von.h` identical to those in use. The translated files hold the original's instruction words (`X(address, word)`), so they stay
out of the repository. The sound program is checked by a checksum, not a copy. The containers: `build/Containerfile`, `game/port/Dockerfile`, `game/port/arm/Dockerfile`.
Release: `Scripts/virtual-on.sh` + `games/virtualon` (`game/mister/`), tested as a fresh install on the MiSTer. `sound.txt` in `tr/`: places in the sound program that ran.
Temjin mirror with the DualSense on, three runs: 11.0-11.4 ms, 59 fps, as without it: the pad is NOT what made the slow runs. Select 34-35 fps.

## Not in the repository
Game and BIOS data and all made from them (`game/data`, `blocks`, `tr/res.bin`, `game/build`, `game/port/runtime/aica_tr_von.h`: made by
`game/tools/10-port/aica_tr.py`), captures, and others' source: Flycast 5aa091fde632 (github.com/flyinghead/flycast; the changes are `tools/flycast_*.py`),
the earlier NAOMI port, `ref/pinedra-vr2` fe64e72e199b (github.com/pinedra-collection/pinedra-gpu-spec-vr2).
`game/.mister/` (host, ask, known) is the tools' way to the MiSTer (`game/tools/m`).

## 2026-12-28, later: machine select, the openings, Bradtos

- **Machine select 34 -> 60 fps.** The game thread stood in `pnd_models_wait` at STARTRENDER: the worker had ~6 ms of work a frame and took 16-23 ms by the
  clock, because the sound thread (real-time, over it) held it up. Now both have rank 2 and the game 4 (`run.sh`); the sound goes to 3 only with less than
  12 ms in hand (`PND_SOUND_LOW`, `platform.c`). Sound always under the worker: late now and then. Under it with a boost at 25 ms: 39 fps.
  Eight runs: select 60 fps, sound never late. Temjin mirror's opening 53-54 -> 56-57 fps; Dordray against Ajim 20 -> 13 % late (one run).
- `VON_WORKER_STATS=1`: the worker's parts, points and time every 60 frames.
- **Bradtos is unchanged: 17.1 ms, 96-97 % late.** He is `temjin:a:11` (13:10 is Bal (bbs)). Against Temjin's mirror (samples a frame): his overlay's code 7.3
  against 3.9, the main game code 6.2 against 4.5, the port 4.7 against 3.1; no single place.
- Did NOT help: the ~930 functions a fight uses placed side by side by the linker (80 MB of code, 6 MB of it used): 17.0 against 17.1 ms. Taken out again.
  A trap in it: glibc's `__libc_do_syscall` takes the call's number in r12, which the linker's jumps over 16 MB use too: a C library function moved away from
  it (`open`) ends the program with an illegal instruction.
- `cover.sh` used to bring back the last run's files when the program had not started. It deletes them first now, and `tools/run1.sh` says so.

## 2026-12-28: the core's freeze (pinedra-gpu-spec-vr2 issue 2)
- Installed: core 0.2.3 (control block +0x58) at 133 MHz: affected. 0.2.2 and 0.2.3 stop now and then in the middle of a frame at any clock: a queue in the core
  overflows by one entry at a frame's end. Its author has a one-line fix, for 0.3.0 (not released yet). A program cannot prevent it. Not seen in Virtual-On so far.
- Their `core_soak.py` with their generated frame (it stopped there after about 1,700 and 16,900 draws): here 28,680 draws in 481 s, 25 pictures right, no stop.
- `pnd_vr2.c` found a stop after 3 s already and ended the game (status 6), but only log.txt had it, which the next start wipes. Now also `hangs.log` beside the program:
  date, core version, clock, frame, state words twice. Tested with `PND_VR2_STOP_TEST=1500`; an ordinary fight writes none.
- The same test with `load` (the ARM writing memory meanwhile): **stopped after 1,140 draws, 30 s** on this board, core 0.2.3, 133 MHz (`game/out/soak/`). So this board has the fault.

## 2026-12-28, afternoon: profile-guided build, stutter log, what Bradtos really waits for
- `game/tools/profile.sh`: a recording build on the PC (image `vo-port-pgo`: vo-port + libclang-rt-16-dev), 20 fights by the masher, `game/port/fights.profdata`
  (names and counts). `build_arm.sh` compiles the translated units (not the hand-written or runtime ones, which run otherwise on the PC) by it; `PORT_TR_USE=0`: not.
  Work a frame, median: Temjin mirror 11.2 -> 9.9 ms, Dordray against Ajim 13.7 -> 12.4 (late 18 -> 2 %), Bradtos 17.1 -> 13.5, select 7.2 -> 6.5.
- **Bradtos is still at 30 fps, and it is the graphics core**: STARTRENDER to the render's end 23 ms median (17-26), against 8.5 in the Temjin mirror; of 300 V-blanks lost
  278-300 with the core still drawing. The earlier notes, that the game thread's work was the cause, saw only half of it. On the PC the fight runs at 60: not the game's choice.
- `von_stutter.c`: `stutter.log` beside the program (the run before: `stutter.old`), a line for each second with late frames: whose fault, cores, USB interrupts, the
  busiest other programs. Tested with two `dd` running: named. `VON_STUTTER=0`: off.
- Reading only `out/cov/*.work` after a refused run: `run1.sh` deletes the results first, so copy what is wanted before a rerun.

## 2026-12-28, evening: smaller copies of big textures (mip levels): Bradtos 30 -> 59 fps
- What his frame costs the graphics core (`tools/sim/gpu_variants.py` changes one saved frame, `tools/gpu_time.sh` times each version on the MiSTer): as it is
  19.7 ms; every texture 8 x 8: 8.5; no filter: 18.3; without the see-through list: 18.1; with mip levels: 8.8. So it was texture memory: the arena's 256 and 512
  textures have no levels, and a far floor misses the core's texture cache at nearly every pixel.
- `port/runtime/von_mips.c` makes the levels (one texel of four; no palette needed) for twiddled square textures of 128 to 512, on the worker's core, in texture memory
  the game leaves alone (0xDC0000-0xFFFFFF, 0x590000-0x8BFFFF), and changes the headers on their way to the core. An original that is written drops its copy; a game's write into
  that room closes it. Own code, nothing of cvs2-naomi-dc (AGPL). `VON_MIPS=0` off, `2` a map of the texture memory used, `VON_MIPS_D` the level's distance (4, the chip's own).
- Bradtos on the MiSTer, D 2 / 3 / 4: 55 / 58 / 59 fps, late 8 / 2 / 1 %; before 30 fps, 96 %. Temjin mirror (D 2) 9.9 -> 9.4 ms, 59 fps. Far surfaces are softer than the arcade's.

## A reset line in the MiSTer's menu: not done
The menu's lines are inside the core's file (`fpga/confstr/pinedra.txt`): a new one needs the core rebuilt. Asked for, then dropped by the user.

## 2026-12-28, evening: the graphics as a choice; a front end's settings
- `graphics=optimised|original`, read at the start only (the user wants it in Pinedra's front end, not a switch in the game): `pinedra/settings/virtualon.cfg`, else `settings.cfg` beside the program. Original: every header as the game sent it (Bradtos at 30 fps again).
- Found on the way: the overlay's font (0xFE0000, `GAME_HUD_TEX`) lay inside `von_mips.c`'s first room. The room ends there now.
- How Pinedra Collection does it (read on the MiSTer): `/media/fat/pinedra/settings/<game>.cfg`, lines `key=value` (Crazy Taxi: `version=arcade|dc`, CvS2 the same); the
  game's `run.sh` reads it and starts the program from `arcade/` or `dc/`. Programs of others: `pinedra/cores.d/*.txt`, `CORENAME|folder/run.sh`. The rows on Collection's
  screens are its own, so its author has to add them. `run.sh` here reads `settings/virtualon.cfg` for `graphics=` already; `version=arcade|dc` is to follow with the Dreamcast game.
- The picture is centred: the game draws 448 lines and the board shows them 16 lines down (VO_STARTY 52, SPG_VBLANK 36); the core shows its framebuffer from the top, so all 32
  empty lines were at the bottom. `von_worker.c` moves every corner 16 lines down and closes the translucent list with two black edges (not at the render, as the overlay does: a late game has begun the next frame by then). `VON_CENTRE=0`: off.
- For later (`later/full-screen.patch`): the 448 lines stretched to 480 as they are drawn, which fills the height like Crazy Taxi with the player's MiSTer.ini as it is.

## 2026-12-28, evening: core 0.3.0 installed (the freeze fixed)
- pinedra-gpu-spec-vr2 beta-20261228, checksum as on its release page; the old one kept in `~/Virtual-On/core-backup`. Self-test 18 of 18 at 133 MHz. `core_soak.py` with load: 30,900 draws
  in 601 s, 27 pictures right, no stop (0.2.3: stopped after 1,140 draws, 30 s).
- New in it: a program's own lines in the MiSTer's menu (doc/CORE.md section 6, PORTING.md chapter 11, the kit's `pnd_osd.c`, `pinedra_osd.py`): the reset line asked for is possible with it.
- Tests that save pictures (`PND_VR2_SHOT`, `PND_SLOW_SHOT`) hold the game up over 0.1 s each: skips seen while watching them are mostly that.

## Planned: the Dreamcast disc's music in the arcade game
Planned for after the arcade release candidate, together with the Dreamcast port's CD audio player. `music=arcade|dreamcast` beside `graphics=`; the tracks from the player's own disc.
To find out: where the game asks its sound driver for a tune, its end, its fades; which track is which tune; which sound chip channels are the music's, to silence those alone.

## To test: the memory card in machine select
The "custom" place in machine select is a Dreamcast memory card's (the player's own colours), says the user. Not a fight for the regular list; worth a test of its own: without a card, and
with one, if the board's card reader is to be modelled at all.

## Dordray in machine select, 2026-12-28 (found by the player)
Dordray's camouflage was noise in machine select, the same in every run, and right in the fight. The copies of `von_mips.c` lay in 0x590000-0x8C0000, thought free: machine select
keeps textures at 0x590000-0x5FFFFF (Dordray's own, 512x512, at 0x5BB000), and they are gone by the end of a run, when `VON_MIPS=2` looks. Two copies lay over it.
- Not the cause, though tried first: copies older than their originals. The check for that is stronger now all the same (the game thread, 16 words of the original each frame it is drawn).
- `tools/vram_scan.sh` (PC, every 6th frame, 18 fights, machine select, the demo): nothing ever at 0x000000-0x2D0000, 0x600000-0x928000 and 0xDC0000-0x1000000. The rooms are now
  0xDC0000-0xFE0000 and 0x610000-0x920000. A 32 KB piece is taken only if empty, and a room closes when the game writes there or draws with a texture in it.
- `VON_MIPS_LOG=N`: at frame N, each copy in use against its original.
- After: Dordray and Angelan in machine select differ from the pictures without copies in under 0.7 % of the pixels (Dordray before: 30 %); Bradtos 59 fps.

## The Dreamcast version's work per frame, 2026-12-28 (before its port)
Measured on the PC as the arcade game was (`tools/dc_flycast.sh`, interpreter at the real clock, Flycast's own BIOS; `tools/dcwork.py`; waiting loops: `tools/idle_dcvo.txt`). Buttons by `PND_KEYS`, then a scripted player (`PND_PLAY_KIND`). Millions of SH-4 instructions a frame without the waiting:

| | median | 90 % | 99 % | geometry (FTRV) median / 99 % |
|---|---|---|---|---|
| arcade Virtual-On, fights | 1.48 | 1.75 | 1.90 | 7,800 / 10,000 |
| Dreamcast Virtual-On, fights (2 stages) | 1.84 | 2.11 | 3.98 | 8,700 / 10,300 |

- Both run at 60 frames a second there. Not measured yet: what their pictures cost the graphics core; other stages.
- Dreamcast Virtual-On is version 5.45, the arcade's another: 24 % more work at the median. Controls (type A): d-pad move, stick turn / special, L R weapons, X B turbo, Y jump, A crouch.


## Every machine's select screen and 18 fights, 2026-12-28 (arcade, core 0.3.0, 1000 MHz)
All 14 select screens against pictures without the smaller texture copies: 0.00 to 1.58 % of the pixels differ, every machine right. 18 fights: 58 to 59 fps, 0 to 2 % late, no freeze.
Still there: 10 to 15 late frames in the first 20 s against Bradtos. The game's work is 11 to 12 ms then; it waits 18 to 24 ms for the vertices' worker, core 0 is 100 % busy
by the kernel's exact count (schedstat): worker 68 %, sound 52 %, ticker 23 % of a core at the count's own clock, and 25,000 USB interrupts a second; the sound waits 84 % and the worker 48 % of the
time for its turn: core 0 has more to do than it can. Tried: the sound giving way to the worker after each 6 ms: 29 to 33 late instead of 12 to 13, taken out; the copies' maker with a real-time
rank: no difference. The ticker every 4 ms (idle 8) instead of 1: 7, 7, 5 late instead of 13, 13, 16 (2 ms: 10, 13, 6): run.sh's default now (PND_TICK_US). The longest stays at about 60 ms.
Next: the sound made cheaper.

## The Dreamcast version (dcvo/), 2026-12-28: plays on the PC
The disc's own program, unchanged, from the player's .gdi (`dcvo/run.sh`, `DISC=` its folder; `dcvo/sheet.sh` for a sheet of pictures; `dcvo/build.sh`). The runtime is the arcade version's (links), with
- `dc_disc.c`: the start (IP.BIN and 1ST_READ.BIN off the disc, vectors, registers), the ROM's system calls, the GD-ROM drive, CD music as a voice of the mixer, the settings' flash;
- `dc_maple.c`: a controller and a memory card on port A (`save/vmu.bin`, 128 KB, made when missing).
Found on the way: an interrupt must go through the game's own exception code (VBR + 0x600), as CRI's movie player switches threads at its end (sh4.c, `interp_safe_point_deliver`); that needs the
second register bank and stc/ldc of SR, SSR, SPC; the drive's call 5 takes the DMA's interrupt back. The video converter is `dc_yuv.c`: the opening movie plays. CD music plays (tracks 36, 37, 44 in the first menus and fight). 
Translated (`build.sh -t`, `port/tr.json`): the program and seven modules at 8C270000 (menus, select, arcade mode, training, versus, link, ending), 12,854 functions; 0.02 to 0.03 % is left to the
interpreter; the movie runs in it too (a thread switch unwinds to the loop). The loader is 8C0D2B34. Two players: the first two gamepads, or one and the keyboard; Versus is in the menu only with
a second controller there. The sound program is translated from a profile (`tr/sound.txt`: the places). The older rules' modules (without 54) are interpreted.
A trap: an entry (.ent) on an rte made the loop turn for ever at one address; sh4tr.py leaves such entries out now.

### On the MiSTer, 2026-12-28 17:05: it runs, fights at 30 fps
`dcvo/build_arm.sh`, `dcvo/mister.sh NAME [VAR=VALUE...] -- ARGS` (a test run), `dcvo/shots.py NAME` (its pictures); `run.sh dc` in games/virtualon, the program in `dc/`, the disc's files in `dc/disc/` (1.2 GB).
First fight, 1000 MHz: the game thread 24 to 26 ms a frame (1.7 to 1.9 M instructions), 29.6 to 29.9 fps; the picture 9 to 11 ms of the core. No routine by hand and no worker yet: the arcade's went the same way.
Loads from the card in the game thread: 1.2 to 1.8 s at a module's change, 0.1 to 0.3 s elsewhere. The disc is mapped shared, so that pnd_place() does not lock 1.2 GB in memory (the first run was killed for it).
The second controller reaches the program (ring events 5 and 6, core documentation section 6); not tried with a hand on it.

### The arcade's routines by hand in the Dreamcast version, 2026-12-28 17:30: fights 57 to 59.5 fps
The 3D library is the arcade's, 0xEBA0 lower (`tools/samecode.py ADDRESS...` finds an arcade routine's twin). `von_kernel.c` serves both (`G()`), `port/tr.json` "hand" says where; nine routines, the second-core worker too.
`dcvo/check.sh -b`: about 20,000 calls against the interpreter, none different. (0C024780, the light without a routine of its own, has no twin.)
First fight at 1000 MHz: game thread 13.3 to 15.2 ms a frame (was 24 to 26), 57 to 59.5 fps. One stage and one machine so far.
The 90 ms frames at a win are the game's own slow motion: 8C16E8E0(n) waits until its V-blank count (8C1827AC) has gone on by n, reading the clock meanwhile (tr_8c019740 and 8c0197e8 there are divisions).
The sky: the MiSTer's is right (table fog, as in Flycast's pictures, game/out/dc/vop.png); the PC's own drawing has no fog.
Open: loads 0.3 to 1.5 s (unpacking and the card); the movie, the sound by ear, long runs, other stages on the MiSTer; no start from the Scripts menu yet.
On the PC, translated: 4.5 minutes of the attract mode (the whole opening movie, the title, the lessons, the rankings), Training, Watch: right, no stop. `dcvo/cover.sh` plays every machine on the MiSTer.
Start from the Scripts menu: `mister/virtual-on-dreamcast.sh`.

### Split screen: the user clip (2026-12-28)
Seen by the user: scenery over the other player's view, things see-through. SPEC VR2 leaves the tile accelerator's user clips out (its section 7), and each view's polygons carry one (tiles 0-9 or 10-19, rows 4-10). `game/port/runtime/von_clip.h` cuts them at the window's sides on the worker's way to the core (`VON_CLIP=0`: off). On nine frames recorded on the MiSTer (`PND_VR2_SHOT_TA=1` saves what the core read next to what it drew), against each view drawn alone: 29,000 to 89,000 pixels wrong by more than 16 before, 0 to 6 after; a third fewer words. Two players: 30 fps before, about 50 after (the core 22 -> 14 ms, the game thread 21 -> 17 ms). `dcvo/versus.sh NAME`: two random players on the MiSTer. The core's picture is the model's exactly in ten of ten frames.

### The Dreamcast version by a profile recorded on the MiSTer (2026-12-28, evening)
`dcvo/pgo.sh record` plays the demo, Temjin, Dordray, Apharmd S, Versus and Training with a counting build (`PGO=gen ./build_arm.sh`, Clang's `-fprofile-generate`, counts atomic as three threads count); `merge` makes `dcvo/port/mister.profdata` (names and counts); `build_arm.sh` goes by it (`PGO=`: without). All of the runtime is in it but sh4.c and runner.c. The arcade's own profile (`fights.profdata`) is from the PC and has the translated code only: to be recorded the same way.
At 1000 MHz, two runs a scene (`pgo_cmp.py`; late = 25 ms or more from one picture to the next), before -> after: work a frame, median: demo 9.2 -> 7.8 ms, Temjin 11.8 -> 9.5, Dordray 12.1 -> 9.6, two machines not recorded 11.8 -> 9.6 and 11.7 -> 9.3, two players 13.3 -> 12.8. Late: demo 0.86 -> 0.54 %, two players 5.2 -> 0.4 % (55 -> 59.5 fps), one player the same 4 to 5 %: the knockout's slow motion (146 pictures), loads of 0.3 to 1.2 s, and one each 300 frames, our own PND_STATS line. Worst: the loads, as before.
Exactness: the checking program built by the same profile. By hand: 24,892 calls in a fight (qemu) and 793 on the MiSTer, none different. Translated: the same ten or eleven functions differ with and without the profile, all while ZOPEN54 is in place (two of them seen to read sound RAM, which moves on meanwhile), none in the fight's block.
Found on the way: with a profile lld sorts the program by its calls and put libc's parts 80 MB apart; the far jump to `__libc_do_syscall` overwrites r12, the call's number: illegal instruction at the first mmap. `--no-call-graph-profile-sort`, and the build stops if that jump appears. The recording build (290 MB) sits at 0x4E000000 and runs with `PND_MLOCK=0`. PND_WORK misses about half the waits of this game: count late pictures from PND_EVLOG.
The opening movie: 60 ms without a picture once a second. Linux stops a real-time thread that has not slept 50 ms in a second, and the movie polls its player without ever reaching the frame's wait. `pnd_speed.c` `rest_due`: the game thread owes 7 % as sleep, paid 1.1 ms at a time (`PND_REST=0`: off). 57 -> 58.6 fps, longest 68 -> 50 ms; some scenes still have gaps of 30 to 45 ms.
Open: under qemu with five runs at once the checking program without the profile hung twice before its first picture (loop at 8C16D300, frame 0); alone it started. Not seen on the MiSTer.

### The Dreamcast version's loads (2026-12-28, night)
Of the 1.05 s before a fight 0.42 s was one wait (8C044DE0) for some hundred texture DMAs: each end was held back 20 us and then given to the game only at the ticker's next turn, up to 4 ms later. `hw_due_now` (hw.c) gives the ends of the texture and disc DMAs at the game's next safe point, once two V-blanks have gone by without a render's start (without that limit play cost 0.3 ms a frame more). `PND_DUE_SAFE=0`: off.
MiSTer, 1000 MHz, `dcvo/gaps.py` (stops of the picture): before a fight 1050-1180 -> 580-670 ms, machine select 1480-1650 -> 1330 ms, after a fight 1130-1180 -> 1000-1170 ms. Fights the same: work 9.47 ms median before and after.
The rest is the console's own pace: the game asks for one piece of 15 sectors (30 KB) at each V-blank, 1.8 MB/s, a real drive's speed. To be faster its V-blanks would have to come sooner while it only waits; not done.

### The Dreamcast version's checks and Bradtos (2026-12-29)
- **Bradtos (mission 6) at 33 to 35 fps**: found by the user ("slow down when you're hit"), once in each playthrough. As in the arcade version: big textures without smaller levels, the core up to 26 ms a picture.
  `von_mips.c` was not in the Dreamcast build, as it knew the arcade's 16 MB of texture memory only. The core is now told 16 MB in every frame's descriptor (`PORT_VRAM_CORE`, machine.h; SPEC_VR2 PV22) and the copies
  lie in the upper 8 MB, which the game never sees: no room to look for, no collision possible. The game's texture addresses lose their top bit on the way, as the chip ignores it in 8 MB.
  Pictures over 14 ms of the core in the two slowest stretches: 529 and 601 of 600 before, 1 and 0 after; 35 and 33 fps -> 55 and 57 (loads and slow motion included). The pictures are the same.
- **The film** (superseded, see "The film for real" below: this counted the pictures drawn, not the film's own): late pictures 2.12 % -> 0.72 %, 58.6 -> 59.5 fps. `hw_due_now` works in the title's block always (elsewhere only while nothing is drawn).
- **A long run**: 72 minutes on the MiSTer, seven whole games with ending and credits, no freeze; the program's own memory constant (13.6 MB).
- **Memory card**: 14 files written by the game, all chains and checksums right (`tools/vmucheck.py VMU.bin`).
- **All 14 machines** 150 s each on the MiSTer: no freeze. **The whole game with its ending** on the PC and on the MiSTer.
- **Tests that play**: `VON_AI=FRAME` (von_ai_dc.c) is a player with a plan, after commonlogik's beginner's guide (oratan.com): a jump cut short to face the opponent, shots out of a dash, aside when he comes, forward when he goes aside,
  the sword when near; in menus fixed steps. `VON_WIN=1` keeps the player's armour up and the opponent's at 1, so that a whole game takes 5 minutes: for tests only, both are off without their variables.
  The fighters' records are the arcade's, 117Ch apart, at 8CCF6214 and 8CCF7390. `dcvo/long.sh NAME SECONDS [VAR=...]` plays on and on on the MiSTer and puts the player's memory card back; `dcvo/find.py` searches VON_DUMP's files for falling values.
- Open: loads of 0.3 to 1.4 s (mostly the original drive's pace); the first seconds of a fight; two real controllers in Versus.

## The film for real (2026-12-29, night)

The player kept saying that the opening film stutters, its sound is choppy and runs on into the title. Drawn: 59.5 pictures a second; but of the film's own only 6.6 were new
(`dcvo/film.py`, big DMAs to texture memory), and its sound started and stopped, 19 s late at the end (`dcvo/filmsound.py`: a recording by `PND_WAV=FILE` against the disc's OPMOVIE.SFD).
The film is 29.97 a second (2205 pictures, 320 x 448, MPEG 1, ADX sound); on the PC all of them come, and the sound is the disc's exactly.
- **Cause**: the decoder works in main memory's repetition at 8E07xxxx (address bit 25 picks half of the SH-4's cache): 840,000 accesses a picture through `sh4_rd_other`/`sh4_wr_other`, 60 % of
  the time. Now 0C and 8C to 8F are all mapped (runner.c) and the quick test takes them (von_tr.py, SH4_RAM1): 6.6 -> 21.1 new pictures a second, the sound right from end to end.
- **8C060BF4 by hand** (von_kernel.c, NEON), the cosine transform: 21.1 -> 25.4. Checked on the MiSTer: 149 calls, one pixel value one step off (the fast FTRV's rounding, as translated).
  A trap: a routine that declines (returns 0) passes the check, as the original is then compared with itself. It says "done by hand" in checking builds.
- **von_mips_wrote** went through 128 entries twice for each of a picture's small writes (the Bradtos change had brought it here): now only for 32 KB pieces with an entry.
- The release build (md5 3430a1dd...): 26.5 of 30; fight O median 8.2 ms, Versus 9.9; the whole game by the planned player with its ending, no freeze, saves valid. A half screen all red in
  Versus is the game's own when a player is hit (the PC draws it too). Left: 26.5 of 30. The rest is spread over the decoder's bit reading (8C061718, 8C060F78, 8C0613C4, 8C061300, 8C060ED8, 8C060744).
- Analog video: the game draws whole 640 x 480 frames (`PND_VR2_FIELD=0`, as Pinedra's Crazy Taxi does); the core makes 15 kHz 480i or 31 kHz 480p of them by MiSTer.ini's
  `forced_scandoubler` and its OSD. Not seen on a CRT.

Watched by the player on the MiSTer (2026-12-29, the program of the install package): the film looks right and its music ends at the right time. Nothing more to do for it.

## Towards 1.0 (2026-12-30 and 31)
- Save states (`state.c`, `aim.c`): taken at a quiet safe point; restoring starts the program anew with the state. The Dreamcast version stands 0.15 s for a save and has it on the card after 4 s; the arcade version writes straight to the card and stands 0.8 s.
  Its restore takes 12 s: the start locks the program (93 MB) and the ROM (117 MB) in memory (`pnd_place`, `PND_MLOCK`), which keeps loads short later; left so.
- The menu (`game/mister/osd.txt`, `osd_put.py`): the core's lines for a program of its own, put there by Pinedra Collection's `pinedra_osd.py`. Without that file on the card there are no lines.
  MiSTer's main program does not hear keys for some 30 s after a core's start.
- Pause: a line of its own. The core does not tell a program whether the menu is open, so there is no "pause while the menu is open".
- Cheats (`vo_cheats`, `pnd_speed.c`), both versions: Enemy Idle (record +20h+1 = 8, the game's own "nobody steers"), Infinite Time (round counter 0C1A0284 / 8CCF0284 held), One Hit Kills also empties the enemy's V-Armour (+1D4 arcade, +1D8 Dreamcast).
- Region (arcade): the game asks the BIOS once (0C032B88), only for its warning screen: every region but Japan starts without it (`von_k_032b88`, `VO_REGION`).
- Sound: a voice's first sample was left out at key on; coded (ADPCM) voices then ran at a wrong scale and off centre (the Dreamcast version's "game over"). Fixed in `key_on`, `aica.c`.

## 1.1: no game code in the program (2026-12-31)
- `game/translator/rt/sh4_jit.c` translates the SH-4 code for the ARM while the game runs, piece by piece as it is come to; `game/port/runtime/aica_jit.h` does the same for the sound processor's program. `VON_JIT=1 von_tr.py`
  builds with it; it needs no game files (`port/jit_blocks.txt`: the program's size and a sum for each of its loaded parts). The way through C (`sh4tr.py`) stays for the PC build and for comparing.
- `SH4_TR_CHECK` compares translated calls with the interpreter, call by call; the hand-written routines of `von_kernel.c` went through it: no difference left.
- The Dreamcast version's film: four more of its decoder's routines by hand: 33.4 ms a picture, its full 30 a second (38.6 before). `FILM_LOG=FILE` writes when each picture is done; "late pictures" say nothing during the film.
- Long runs on the MiSTer: Dreamcast 25 minutes, arcade 15 minutes, no fault. Fights 57 to 60 fps in both.
- `releases/TAG.sha256`: the programs tested on the MiSTer; GitHub builds from this source and publishes only the same ones.

**1.1.1** (2026-12-31)
- "CPU Clock" in the menu (`osd.txt`, clock): `aim.c` writes the choice to /tmp/pnd_clock, `run.sh`'s watcher sets it within a second. `osd_put.py --without=region` leaves the region out for the Dreamcast version; the other lines keep their bits.
- At 800 MHz: arcade fights 59.6 to 59.7 fps, 11 to 13 ms of work a picture (10 to 12 at 1000), scenes load up to 1.3 s (1.2); Dreamcast 58.3 to 59.8.
