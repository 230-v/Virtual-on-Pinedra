# Virtual-On on the MiSTer (Pinedra SPEC VR2)

*Cyber Troopers Virtual-On Oratorio Tangram* running on the MiSTer's own processor, with Pinedra's SPEC VR2 core drawing the graphics. Two versions:

- **Arcade** (NAOMI, ver. 5.66): all 14 machines and all 17 stages run, played through to the credits; most fights at or near 60 frames a second.
- **Dreamcast** (US release): all 14 machines and the whole game with its ending played through; fights at or near 60 frames a second, saving to its memory card, and two players on a split screen.

Both have save states, cheats, a pause and a reset in the MiSTer's menu. Not tested on a CRT yet.

## Make it and play

The zip on the [release page](https://github.com/230-v/Virtual-on-Pinedra/releases) has the MiSTer's scripts and folders, but not the game's two programs: those hold the game's own code, translated, so everyone makes theirs from their own game files. On a Linux PC with podman, python3 and zip:

    ./make.sh FOLDER_WITH_THE_ZIPS "YOUR DISC.gdi"

- `FOLDER_WITH_THE_ZIPS`: with `vonot.zip` and `naomi.zip` from a current MAME set, for the arcade version.
- `YOUR DISC.gdi`: your own disc image of the US release with its tracks beside it, for the Dreamcast version.

Give one or both. About 15 minutes later there is a `virtual-on-pinedra-install.zip`: unzip it onto the SD card, add your game files, and start **virtual-on** or **virtual-on-dreamcast** from the Scripts menu. Please keep that zip to yourself.
Where the files go, which Pinedra core, and the controls: **[PLAY.md](PLAY.md)**.

No game, BIOS or Pinedra files are included.

For a build on the PC: `game/build.sh -t`, then `game/play.sh`; `dcvo/build.sh -t` (after `make_inputs.py` in `game/tools/10-port/` or `dcvo/`). `NOTES.md` has the findings, `results/` the measurements.

## Whose is what

- Our own work here is under the GNU General Public License, version 3 or later (`LICENSE`).
- Most of `game/` is not ours: it comes from another author's earlier NAOMI port, some of it changed, and is used here with permission. It stays its author's, and the licence above does not cover it.
- `game/port/runtime/naomi_cipher.c` is from [Flycast](https://github.com/flyinghead/flycast) (GPL-2.0-or-later). The core and the device layer are [Pinedra's](https://github.com/pinedra-collection/pinedra-gpu-spec-vr2) (GPL-3.0, LGPL-3.0). `game/port/third_party` and the OpenGL headers carry their own notices.
- `game/translator/rt/von_kernel.c` was written by hand after the original game's routines.
- Virtual-On is Sega's. This project has nothing to do with Sega.
