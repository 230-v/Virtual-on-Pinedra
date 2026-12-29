#!/bin/sh
# package.sh OUT.zip: the versions that are built, as they go onto the SD card (game/build/native/von.mister, dcvo/build/native/dcvo.mister). No game files, no Pinedra files.
set -e
cd "$(dirname "$0")/../.."; O=$(realpath "$1"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
V=$T/games/virtualon; mkdir -p $T/Scripts $V/dc/disc
cp game/mister/run.sh game/mister/Virtual-On.mgl game/mister/make_data.py $V/; cp game/mister/PLAY.md $V/README.md
A=game/build/native/von.mister; D=dcvo/build/native/dcvo.mister; [ -f $A ] || [ -f $D ] || { echo "nothing is built yet: make.sh first"; exit 1; }
[ ! -f $A ] || { cp $A $V/; cp game/mister/virtual-on.sh $T/Scripts/; }
[ ! -f $D ] || { cp $D $V/dc/von.mister; cp game/mister/virtual-on-dreamcast.sh $T/Scripts/; }
cp LICENSE $V/LICENSE.txt; cp LICENSE.LESSER $V/LICENSE.LESSER.txt; cp game/port/third_party/sa_numeric/NOTICE.md $V/NOTICE-sa_numeric.md
echo "Put your own disc image here: the .gdi file and all its tracks." > "$V/dc/disc/PUT YOUR DISC IMAGE HERE.txt"
chmod 755 $T/Scripts/* $V/run.sh; for f in $V/von.mister $V/dc/von.mister; do [ ! -f $f ] || chmod 755 $f; done
rm -f "$O"; cd $T; zip -q -X -9 -r "$O" Scripts games; unzip -l "$O"; ls -la "$O"
