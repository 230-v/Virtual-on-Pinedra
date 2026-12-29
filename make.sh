#!/bin/sh
# make.sh [ZIPS_FOLDER] [DISC.gdi]: from your own game files to virtual-on-pinedra-install.zip, ready for the SD card.
#   ZIPS_FOLDER: where vonot.zip and naomi.zip from a current MAME set lie (the arcade version); DISC.gdi: your disc image of the US release, its tracks beside it (the Dreamcast version)
# Give one or both. Needs Linux, podman, python3 and zip; about 10 GB of disk and some 15 minutes for both.
# The zip holds the game's own program, translated from your files: it is for you alone, do not pass it on.
set -e
A=; D=
for x; do case $x in *.gdi) D=$(realpath "$x") ;; *) [ -f "$x/vonot.zip" ] && [ -f "$x/naomi.zip" ] || { echo "vonot.zip and naomi.zip are not both in $x"; exit 1; }; A=$(realpath "$x") ;; esac; done
cd "$(dirname "$0")"; [ "$A$D" ] || { sed -n '2,6s/^# *//p' make.sh; exit 1; }
podman image exists vo-port || podman build -t vo-port game/port
podman image exists vo-port-arm || podman build -t vo-port-arm game/port/arm
[ -z "$A" ] || { echo "== the arcade version"; (cd game && python3 tools/10-port/make_inputs.py "$A" && ./build_arm.sh -t); }
[ -z "$D" ] || { echo "== the Dreamcast version"; python3 dcvo/make_inputs.py "$D"; dcvo/build_arm.sh -t; }
game/tools/package.sh virtual-on-pinedra-install.zip
