#!/bin/sh
# build.sh: the PC version, translated (build/native/von.tr) and all interpreted (build/native/von)
cd "$(dirname "$0")" || exit 1
b() { podman run --rm --security-opt label=disable -v "$PWD":/work -w /work "$@"; }
[ "$1" = "-t" ] && { python3 tools/10-port/von_tr.py || exit 1; shift; }
b -e PORT_TR=1 -e PORT_EXE=von.tr vo-port python3 tools/10-port/native_build.py | tail -3 && [ "$1" = "-1" ] || b vo-port python3 tools/10-port/native_build.py | tail -1
