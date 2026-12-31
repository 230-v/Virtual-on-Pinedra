#!/bin/sh
# by the profile recorded on the MiSTer (port/mister.profdata, pgo.sh); PGO=gen: a recording build; PGO=: without
# build_arm.sh [-t]: the Dreamcast version for the MiSTer: build/native/dcvo.mister. -t: translate first (after a change of sh4.c or the translator)
cd "$(dirname "$0")/.." || exit 1
[ -n "${PGO+x}" ] || { [ -f dcvo/port/mister.profdata ] && PGO=port/mister.profdata; }
b() { podman run --rm --security-opt label=disable -v "$PWD":/work -w /work/dcvo "$@"; }
[ "$1" = "-t" ] && { b vo-port python3 tools/10-port/von_tr.py || exit 1; }
b -e PORT_TR=1 -e PORT_ARM=1 -e PORT_TR_THUMB=1 -e PORT_PGO=$PGO -e PORT_EXE=dcvo.arm $([ "$PGO" = gen ] && echo vo-port-arm-pgo || echo vo-port-arm) python3 tools/10-port/native_build.py | tail -1
b vo-port-arm sh -c '(llvm-strip-16 -o build/native/dcvo.mister build/native/dcvo.arm || llvm-objcopy --strip-all build/native/dcvo.arm build/native/dcvo.mister) 2>/dev/null; (llvm-nm-16 -n build/native/dcvo.arm || llvm-nm -n build/native/dcvo.arm) 2>/dev/null > out/arm.nm'
