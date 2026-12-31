# Playing Virtual-On on the MiSTer

There are two versions, and you can install either or both: the **arcade** game and the **Dreamcast** game (which also has two players on a split screen).

**You need**

- a MiSTer with **Pinedra** and its **SPEC VR2** core installed (`/media/fat/pinedra`). No Pinedra files are included here.
- SPEC VR2 core **0.3.0 or later** (its `beta-20261228` release). Older ones, such as the 0.2.3 in Pinedra's release of 2026-12-26, start the games too but can freeze. If yours is older, get it from [its release page](https://github.com/pinedra-collection/pinedra-gpu-spec-vr2/releases), and put its `.rbf` in place of `pinedra/vr2core/Pinedra SPEC VR2.rbf`, with that same name. Keep a copy of the old one.
- for the arcade version: `vonot.zip` and `naomi.zip` from a current MAME set, exactly as they are: do not unzip or rename them. About 500 MB free on the SD card.
- for the Dreamcast version: your own disc image of the US release, the `.gdi` file and all its tracks. About 1.4 GB free.
- a pad with two sticks (tested with a DualSense)

No game files are included.

**Install**

1. Download `virtual-on-mister-VERSION.zip` from [the release page](https://github.com/230-v/Virtual-on-Pinedra/releases) and unzip it onto the root of the SD card, so that its `Scripts` and `games` folders join the ones there.
2. Arcade: put `vonot.zip` and `naomi.zip` into `games/virtualon` (or `games/mame`).
3. Dreamcast: put the `.gdi` file and all its tracks into `games/virtualon/dc/disc`.
4. On the MiSTer open the **Scripts** menu and choose **virtual-on** (arcade) or **virtual-on-dreamcast**.

The arcade version's first start prepares the game's data, which takes a minute or two. After that it goes straight to the game; the screen can stay black for up to 20 seconds first.

**Controls, arcade version**

| Pad | Game |
|---|---|
| Square | insert a coin |
| Options | start |
| left and right stick | the cabinet's two sticks |
| L2 / R2 | left / right weapon; both together: centre weapon |
| L1 / R1 | turbo: with a direction, dash |

| Move | How |
|---|---|
| walk | both sticks the same way |
| turn | one stick up, the other down |
| jump (also turns you to your opponent) | both sticks outwards |
| crouch, or cut a jump short | both sticks inwards |

**Controls, Dreamcast version** (the game's own type A)

| Pad | Game |
|---|---|
| d-pad | walk |
| left stick left and right | turn |
| left stick up or down | centre weapon |
| L2 / R2 (or L1 / R1) | left / right weapon |
| Square / Circle | turbo: with a direction, dash |
| Triangle | jump (also turns you to your opponent) |
| Cross | crouch; choose in menus |
| Options | start |

For two players choose Versus.

**The menu** (MiSTer's OSD, while the game runs; it needs Pinedra Collection's `pinedra` folder on the card)

| Line | What it does |
|---|---|
| Video | *FPS Counter*: the frame rate, on the screen |
| Cheats | *Invincible* and *One Hit Kills* for each player (P1, P2); *Enemy Idle*: the computer's machine stands still, for training; *Infinite Time*: the round's clock stops. All off to begin with. |
| Savestate Slot, Save state, Restore state | four save states. On a keyboard: Alt-F1 saves, F1 restores. *Savestates to SDCard: Off* keeps them in memory only, until the MiSTer is switched off. "State 1 saved" appears when it is written; do not switch off before. A state that cannot be loaded says so and the game goes on. |
| Region | arcade version only: Japan, USA or Export; the game starts again |
| CPU Clock | the speed of the MiSTer's processor: 1000 MHz (the default), 800 or 1200. It changes at once, the game goes on. If your MiSTer gets hot or crashes, take 800: the game runs almost the same. 1200 is not needed, and not every MiSTer is stable with it |
| Pause | the game stands still until you switch it off again |
| Reset | starts the game again |

Save states are kept where MiSTer's own cores keep theirs: `savestates/Arcade` (arcade) and `savestates/Virtual-On` (Dreamcast) on the SD card, or that same folder on a USB drive or network share if it exists there. States made with 1.0 and 1.0.1 are still loaded.

**To quit**, open the MiSTer's menu and load another core. The processor's clock goes back to normal by itself.

**Good to know**

- The processor runs at 1000 MHz while you play; *CPU Clock* in the menu changes that. (A file `clock.txt` in `games/virtualon` with 800 or 1200 in it still works, as long as the menu is at 1000.)
- **Frame rate display.** It follows Pinedra Collection's own setting, *Performance overlay*.
- **Graphics.** *Pinedra optimised* (the default) draws distant surfaces from smaller copies of their textures: faster, and a little softer far away. *Like the arcade* draws every texture as the original does, in both versions; the boss Bradtos then runs at about 30 frames a second instead of 60. It is chosen before the game starts: a line `graphics=original` (or `graphics=optimised`) in `games/virtualon/settings.cfg` (Dreamcast: `games/virtualon/dc/settings.cfg`), or in `pinedra/settings/virtualon.cfg`, where Pinedra Collection would keep it.
- Not quite at full speed: the first seconds of a fight. The slow motion when a machine is destroyed is the game's own.
- Dreamcast version: the opening film runs at its full 30 pictures a second.
- Arcade version: two players (two linked cabinets) is not supported. Played through to the credits.
- Arcade version: restoring a save state takes a few seconds, and longer (some 12 seconds) when the game's files have to be read from the SD card again. The Dreamcast version's is quick.
- Not tested on a CRT yet. It may work; reports are welcome.
- Dreamcast version: newer than the arcade one. All 14 machines and the whole game with its ending have been played through by the test player. Loading stops the picture for 0.3 to 1.4 seconds; much of that is the pace of the original disc drive. Its memory card is `games/virtualon/dc/save/vmu.bin`: settings, scores and replays are kept there (choose Port A, Socket 1). Copy that file to keep a backup.
- The program translates the game's code while it runs: a place seen for the first time after a start can hitch for a moment.
- If one does not start, look at `games/virtualon/log.txt` (arcade) or `games/virtualon/dc/log.txt` (Dreamcast).
- To remove them, delete `Scripts/virtual-on.sh`, `Scripts/virtual-on-dreamcast.sh` and `games/virtualon`.

This project has nothing to do with Sega. Virtual-On is Sega's.
