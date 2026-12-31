#!/bin/sh
# package.sh [--no-programs] OUT.zip: the versions that are built, as they go onto the SD card (game/build/native/von.mister, dcvo/build/native/dcvo.mister). No game files, no Pinedra files.
# --no-programs: everything but the two programs, which hold the game's own code, translated: the zip on the release page
set -e
N=; [ "$1" != --no-programs ] || { N=1; shift; }
cd "$(dirname "$0")/../.."; O=$(realpath "$1"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
V=$T/games/virtualon; mkdir -p $T/Scripts $V/dc/disc
cp game/mister/run.sh game/mister/Virtual-On.mgl game/mister/make_data.py game/mister/osd.txt game/mister/osd_put.py $V/; cp game/mister/PLAY.md $V/README.md
A=game/build/native/von.mister; D=dcvo/build/native/dcvo.mister; [ "$N" ] || [ -f $A ] || [ -f $D ] || { echo "nothing is built yet: make.sh first"; exit 1; }
[ "$N" ] || [ ! -f $A ] || { cp $A $V/; cp game/mister/virtual-on.sh $T/Scripts/; }
[ "$N" ] || [ ! -f $D ] || { cp $D $V/dc/von.mister; cp game/mister/virtual-on-dreamcast.sh $T/Scripts/; }
if [ "$N" ]; then
    cp game/mister/virtual-on.sh game/mister/virtual-on-dreamcast.sh $T/Scripts/
    cat > "$V/THE GAME PROGRAMS ARE NOT HERE.txt" <<'T'
The game does not start with this zip alone: two programs are missing from it, because they hold the game's own code, translated.
You make them from your own game files on a Linux PC, with make.sh from https://github.com/230-v/Virtual-on-Pinedra
That gives you virtual-on-pinedra-install.zip, which has everything in this zip and your programs too: unzip that one onto the SD card.

Or copy only the programs you made:
  game/build/native/von.mister        to  games/virtualon/von.mister       (arcade)
  dcvo/build/native/dcvo.mister       to  games/virtualon/dc/von.mister    (Dreamcast; note the new name)
T
fi
cp LICENSE $V/LICENSE.txt; cp LICENSE.LESSER $V/LICENSE.LESSER.txt; cp game/port/third_party/sa_numeric/NOTICE.md $V/NOTICE-sa_numeric.md
echo "Put your own disc image here: the .gdi file and all its tracks." > "$V/dc/disc/PUT YOUR DISC IMAGE HERE.txt"
chmod 755 $T/Scripts/* $V/run.sh; for f in $V/von.mister $V/dc/von.mister; do [ ! -f $f ] || chmod 755 $f; done
rm -f "$O"; cd $T; zip -q -X -9 -r "$O" Scripts games; unzip -l "$O"; ls -la "$O"
