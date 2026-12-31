#!/bin/sh
# build_arm.sh [-t]: the Dreamcast version for the MiSTer: build/native/dcvo.mister. -t: its translator's parts first (always after a change of sh4.c or the translator). No code of the game's in it: see game/build_arm.sh
# By the profile recorded on the MiSTer (port/mister.profdata, pgo.sh); PGO=gen: a recording build; PGO=: without
cd "$(dirname "$0")/.." || exit 1
[ -n "${PGO+x}" ] || { [ -f dcvo/port/mister.profdata ] && PGO=port/mister.profdata; }
b() { podman run --rm --network none --security-opt label=disable -v "$PWD":/work -w /work/dcvo "$@"; }
[ "$1" = "-t" ] && { b -e VON_JIT=1 vo-port-arm python3 -B tools/10-port/von_tr.py || exit 1; }
b -e PORT_TR=1 -e PORT_ARM=1 -e PORT_TR_THUMB=1 -e PORT_PGO=$PGO -e PORT_EXE=dcvo.arm $([ "$PGO" = gen ] && echo vo-port-arm-pgo || echo vo-port-arm) python3 tools/10-port/native_build.py | tail -1
b vo-port-arm sh -c 'mkdir -p out; llvm-strip-16 -o build/native/dcvo.mister build/native/dcvo.arm; llvm-nm-16 -n build/native/dcvo.arm > out/arm.nm'
