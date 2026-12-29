#!/bin/sh
# sheet.sh NAME SECONDS EVERY KEYS [run.sh's -e ...]: a run on the PC with pictures every EVERY frames, one sheet: out/NAME.png
cd "$(dirname "$0")" || exit 1; n=$1 s=$2 e=$3 k=$4; shift 4; rm -f out/$n*.ppm
timeout $((s+25)) ./run.sh "$@" --seconds $s --screenshot-every $e out/$n --keys "$k" > out/$n.log 2>&1
grep -v 'ALSA\|saved\|pnd_clock' out/$n.log | cut -c1-220 | tail -${TAIL:-8}; ls out/$n*.ppm | wc -l; python3 -I ../tools/ppmsheet.py out/$n.png ${COLS:-5} out/$n*.ppm
