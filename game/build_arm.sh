#!/bin/sh
# build_arm.sh [-t]: the arcade version's program for the MiSTer: build/native/von.arm (with symbols; out/arm.nm) and von.mister (stripped). -t: its translator's parts first (always after a change of sh4.c or translator/)
# It holds no code of the game's: that is translated on the MiSTer, from the player's own files, while it runs (translator/rt/sh4_jit.c)
cd "$(dirname "$0")/.." || exit 1
b() { podman run --rm --network none --security-opt label=disable -v "$PWD":/work -w /work/game "$@"; }
[ "$1" = "-t" ] && { b -e VON_JIT=1 vo-port-arm python3 -B tools/10-port/von_tr.py || exit 1; }
b -e PORT_TR=1 -e PORT_ARM=1 -e PORT_TR_THUMB=1 -e PORT_EXE=von.arm vo-port-arm python3 tools/10-port/native_build.py | tail -1
b vo-port-arm sh -c 'mkdir -p out; llvm-strip-16 -o build/native/von.mister build/native/von.arm; llvm-nm-16 -n build/native/von.arm > out/arm.nm'
