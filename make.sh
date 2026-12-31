#!/bin/sh
# make.sh [VERSION]: both programs from this source, and the two files of a release: virtual-on-mister-VERSION.zip (for the SD card) and virtualon-mister-VERSION.tar.gz (what Pinedra Collection fetches)
# No game files are needed: the programs hold nothing of the game. Linux with podman and zip; the first time it makes the build containers (Debian's packages are fetched).
set -e
cd "$(dirname "$0")"
podman image exists vo-port || podman build -t vo-port game/port
podman image exists vo-port-arm || podman build -t vo-port-arm game/port/arm
game/build_arm.sh -t
dcvo/build_arm.sh -t
game/tools/package.sh "${1:-test}"
