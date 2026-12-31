#!/bin/sh
# build.sh [-t] [-1]: the Dreamcast version for the PC: all interpreted (build/native/dcvo) and translated (build/native/dcvo.tr). -t: translate first; -1: only the translated one.
# Run in port/, so that the links to ../game work
cd "$(dirname "$0")/.." || exit 1
b() { podman run --rm --security-opt label=disable -v "$PWD":/work -w /work/dcvo "$@"; }
[ "$1" = "-t" ] && { b vo-port python3 tools/10-port/von_tr.py || exit 1; shift; }
[ "$1" = "-1" ] || b vo-port python3 tools/10-port/native_build.py
b -e PORT_TR=1 -e PORT_EXE=dcvo.tr vo-port python3 tools/10-port/native_build.py
