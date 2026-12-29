#!/bin/sh
# run.sh [-e NAME=VALUE ...] ARGS...: the Dreamcast version on the PC with a virtual display. DISC=DIR: the folder with the disc's .gdi (read only). e.g. ./run.sh --seconds 60 --screenshot-every 300 out/f
cd "$(dirname "$0")/.." || exit 1
ENVS="-e PND_PIN=0"
while [ "$1" = "-e" ]; do ENVS="$ENVS -e $2"; shift 2; done
[ -n "$DISC" ] || . game/out/dc/disc.sh
mkdir -p dcvo/out dcvo/save
exec podman run --rm --init --security-opt label=disable --cap-add SYS_RAWIO -e HOME=/tmp $ENVS -v "$PWD":/work -v "${DISC:?the folder with your disc image}":/disc:ro -w /work/dcvo vo-port sh -c 'Xvfb :99 -screen 0 1280x960x24 -nolisten tcp >/dev/null 2>&1 & sleep 1; DISPLAY=:99 ${BIN:-build/native/dcvo} --data /disc --vmu save "$@"' dcvo "$@"
