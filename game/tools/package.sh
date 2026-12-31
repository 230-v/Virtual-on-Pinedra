#!/bin/sh
# package.sh VERSION: from the built programs, virtual-on-mister-VERSION.zip, as it goes onto the SD card, and virtualon-mister-VERSION.tar.gz for Pinedra Collection. No game files, no Pinedra files.
set -e
export LC_ALL=C TZ=UTC; umask 022
cd "$(dirname "$0")/../.."; O=$PWD; N=${1:?a version}; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
A=game/build/native/von.mister; D=dcvo/build/native/dcvo.mister; [ -f $A ] && [ -f $D ] || { echo "not built yet: make.sh first"; exit 1; }
lic() { cp LICENSE "$1/LICENSE.txt"; cp LICENSE.LESSER "$1/LICENSE.LESSER.txt"; cp game/port/third_party/sa_numeric/NOTICE.md "$1/NOTICE-sa_numeric.md"; }
V=$T/zip/games/virtualon; mkdir -p $T/zip/Scripts $V/dc/disc
cp game/mister/run.sh game/mister/Virtual-On.mgl game/mister/make_data.py game/mister/osd.txt game/mister/osd_put.py $V/; cp game/mister/PLAY.md $V/README.md; lic $V
cp $A $V/von.mister; cp $D $V/dc/von.mister; cp game/mister/virtual-on.sh game/mister/virtual-on-dreamcast.sh $T/zip/Scripts/
echo "Put your own disc image here: the .gdi file and all its tracks." > "$V/dc/disc/PUT YOUR DISC IMAGE HERE.txt"
echo "$N" > $V/VERSION
C=$T/tar; mkdir -p $C/arcade $C/dc; cp $A $C/arcade/von.mister; cp $D $C/dc/von.mister; cp game/mister/make_data.py $C/arcade/; lic $C
chmod 644 $(find $T -type f | grep -v ' '); chmod 755 $T/zip/Scripts/* $V/run.sh $V/von.mister $V/dc/von.mister $C/*/von.mister
find $T -exec touch -d '2026-12-31 00:00:00' {} +
rm -f "$O/virtual-on-mister-$N.zip" "$O/virtualon-mister-$N.tar.gz"
(cd $T/zip; find Scripts games | sort | zip -q -X -9 "$O/virtual-on-mister-$N.zip" -@)
tar --sort=name --owner=0 --group=0 --numeric-owner -C $C -cf - . | gzip -9n > "$O/virtualon-mister-$N.tar.gz"
sha256sum $A $D "virtual-on-mister-$N.zip" "virtualon-mister-$N.tar.gz"
