# Virtual-On on the MiSTer (Pinedra SPEC VR2)

*Cyber Troopers Virtual-On Oratorio Tangram* running on the MiSTer's own processor, with Pinedra's SPEC VR2 core drawing the graphics. Two versions:

- **Arcade** (NAOMI, ver. 5.66): all 14 machines and all 17 stages run, played through to the credits; most fights at or near 60 frames a second.
- **Dreamcast** (US release): all 14 machines and the whole game with its ending played through; fights at or near 60 frames a second, saving to its memory card, and two players on a split screen.

Both have save states, cheats, a pause and a reset in the MiSTer's menu. Not tested on a CRT yet.

## Install and play

1. Download `virtual-on-mister-VERSION.zip` from the [release page](https://github.com/230-v/Virtual-on-Pinedra/releases) and unzip it onto the SD card.
2. Add your own game files, for one version or both:
   - arcade: `vonot.zip` and `naomi.zip` from a current MAME set, as they are, into `games/virtualon`;
   - Dreamcast: your disc image of the US release, the `.gdi` file with its tracks, into `games/virtualon/dc/disc`.
3. Start **virtual-on** or **virtual-on-dreamcast** from the MiSTer's Scripts menu.

Pinedra with its SPEC VR2 core (0.3.0 or later) has to be on the MiSTer. The controls and the menu: **[PLAY.md](PLAY.md)**.

## No game code

This repository and its downloads contain no game code or data. You supply your own game files; the program translates the game's code for the MiSTer's processor while it runs (`game/translator/rt/sh4_jit.c`, and `game/port/runtime/aica_jit.h` for the sound processor). Some of the busiest 3D routines are written by hand (`game/translator/rt/von_kernel.c`). No game, BIOS or Pinedra files are included.

## Build it

On Linux with podman and zip; no game files are needed:

    ./make.sh

It makes the release's two files: the zip for the SD card and the package for Pinedra Collection. GitHub builds the published ones from this same source (`.github/workflows/release.yml`).

`NOTES.md` has the findings, `results/` the measurements. For a build on the PC, from your own game files: `make_inputs.py` in `game/tools/10-port/` or `dcvo/`, then `game/build.sh -t` or `dcvo/build.sh -t`.

## Whose is what

- Our own work here is under the GNU General Public License, version 3 or later (`LICENSE`).
- Most of `game/` is not ours: it comes from another author's earlier NAOMI port, some of it changed, and is used here with permission. It stays its author's, and the licence above does not cover it.
- `game/port/runtime/naomi_cipher.c` is from [Flycast](https://github.com/flyinghead/flycast) (GPL-2.0-or-later). The core and the device layer are [Pinedra's](https://github.com/pinedra-collection/pinedra-gpu-spec-vr2) (GPL-3.0, LGPL-3.0). `game/port/third_party` and the OpenGL headers carry their own notices.
- `game/translator/rt/von_kernel.c` was written by hand after the original game's routines.
- Virtual-On is Sega's. This project has nothing to do with Sega.
