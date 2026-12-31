#!/bin/sh
# run.sh [dc] [args]: Virtual-On on the Pinedra SPEC VR2 core. Loads the core, sets the ARM's clock, runs the game, puts the clock
# back and returns to the menu. Log: log.txt here
# The clock: 1000 MHz, or cpu_mhz=800|1000|1200 in Pinedra Collection's file for this game (pinedra/settings/virtualon.cfg), else a
# clock.txt here with the number in it; "CPU Clock" in the OSD, when it is not at its first choice, goes before both. VON_MHZ=1200 for a test. (Collection's clock for all games, all.cfg, is not followed yet)
cd "$(dirname "$0")" || exit 1
D=$PWD
pidof von.mister > /dev/null && { echo "run.sh: already running"; exit 1; }
clock() {
    python3 - "$1" 2> /dev/null << 'PY'
import ctypes, sys
try:
    lib = ctypes.CDLL("/media/fat/pinedra/lib/libGL.so.1")
    was = lib.pnd_gl_cpu_mhz()
    want = int(sys.argv[1]) if sys.argv[1].isdigit() else 0
    if want in (800, 1000, 1200) and want != was:
        lib.pnd_gl_cpu_set(want)
    print(was)
except Exception:
    pass
PY
}
# MiSTer's main program makes its command pipe anew whenever it loads a core: a line written at that moment waits on the old
# pipe for ever, so each has 3 seconds
core() { timeout 3 sh -c "echo 'load_core $1' > /dev/MiSTer_cmd"; }
up=
for try in 1 2 3; do
    devmem 0x31000010 32 0
    core "$D/Virtual-On.mgl"
    for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
        sleep 1
        [ $(( $(devmem 0x31000010 32) )) = $(( 0x32525650 )) ] && { up=1; break 2; }
    done
done
[ "$up" ] || { echo "run.sh: the SPEC VR2 core did not start"; core /media/fat/menu.rbf; exit 7; }
sleep 1
mhz=${VON_MHZ:-$(sed -n 's/^cpu_mhz=\([0-9]*\).*/\1/p' /media/fat/pinedra/settings/virtualon.cfg 2> /dev/null | tail -n 1)}
[ "$mhz" ] || mhz=$(cat clock.txt 2> /dev/null | tr -cd 0-9)
case $mhz in 800|1000|1200) ;; *) mhz=1000 ;; esac
was=$(clock $mhz)
echo "run.sh: core up; ARM $was -> $(clock 0) MHz"
back() { [ -z "$was" ] || clock "$was" > /dev/null; was=; }
# another clock chosen in the OSD while the game runs (aim.c writes it down): set at once. Should this script itself be killed outright, the clock goes back all the same once the game is gone
rm -f /tmp/pnd_clock /tmp/von_clock
if [ "$was" ]; then
    me=$$ now=$was
    ( trap '' HUP INT TERM; while kill -0 $me 2> /dev/null; do sleep 1; [ -f /tmp/pnd_clock ] && { n=$(cat /tmp/pnd_clock); rm -f /tmp/pnd_clock; clock "$n" > /dev/null; echo "run.sh: ARM $(clock 0) MHz, by the OSD" >> /tmp/von_clock; }; done
      while pidof von.mister > /dev/null; do sleep 2; done; clock "$now" > /dev/null ) > /dev/null 2>&1 < /dev/null &
fi
trap 'kill $pid 2> /dev/null' TERM HUP INT
# whole frames: half frames (fields), the default on an interlaced analog output, flicker while the game is below 60
export PND_SLOW=1 PND_FFST_SPIN="${PND_FFST_SPIN:-40}" PND_SWAP_CORES="${PND_SWAP_CORES:-1}" PND_HOLD="${PND_HOLD:-0}" PND_VR2=1 PND_WAIT_NAP=100 PND_TICK_US="${PND_TICK_US:-4000}" PND_TICK_IDLE_US="${PND_TICK_IDLE_US:-8000}" PND_GAME_RT=4 PND_VR2_FIELD="${PND_VR2_FIELD:-0}"
# the graphics, optimised or original: Pinedra Collection's file for this game, should it have one; else settings.cfg here (von_mips.c)
front() { sed -n "s/^$1=\([a-z]*\).*/\1/p" /media/fat/pinedra/settings/virtualon.cfg 2> /dev/null | tail -n 1; }
export VON_GRAPHICS="${VON_GRAPHICS-$(front graphics)}"
# the game's lines in MiSTer's OSD (osd.txt), put there by Pinedra Collection's tool as it does for its own games
# (pinedrad.sh osd_lines, osd_rest); started by Collection itself they are there already. Without the tool: none
if [ -z "$PND_OSD_MAP" ] && [ -f osd.txt ] && [ -f /media/fat/pinedra/pinedra_osd.py ]; then
    lo=$(devmem 0x31000058 32 2> /dev/null); hi=$(devmem 0x3100005C 32 2> /dev/null)
    printf '%s\n' 'P1,Video;' 'P1-,Set in Pinedra Collection;' 'P1-,(Settings: Display);' '-;' 'J,A,B,X,Y,L,R,Select,Start,L2,R2,L3,R3;' 'jn,A,B,X,Y,L,R,Select,Start;' \
        "V,v$(( ${hi:-0} & 0xFFFF )).$(( ${lo:-0} >> 16 & 0xFFFF )).$(( ${lo:-0} & 0xFFFF ));" > /tmp/von_osd_rest
    o=; [ "$1" = dc ] && o=--without=region        # (the region is the arcade board's)
    python3 osd_put.py osd.txt /tmp/von_osd_rest $o > /tmp/von_osd 2> /tmp/von_osd_err || : > /tmp/von_osd
    while IFS= read -r l; do case $l in PND_OSD_*=*) export "$l" ;; esac; done < /tmp/von_osd
    echo "run.sh: OSD lines: ${PND_OSD_MAP:-none} $(cat /tmp/von_osd_err)"
fi
[ "$VON_MHZ" ] || case $PND_OSD_CLOCK in 1) clock 800 > /dev/null ;; 2) clock 1200 > /dev/null ;; esac
# "dc" first: the Dreamcast version, in dc/ here with the disc's .gdi and its tracks in dc/disc/; its memory card is dc/save/vmu.bin
# save states on the card: where MiSTer's own cores have theirs, /media/fat/savestates/$sub, or that folder on a drive or the network should it be there (MiSTer's order for its games folders). Not with SAVE=DIR (tests)
if [ -z "$STATE_FILES" ] && [ -z "$SAVE" ]; then
    sub=Arcade; [ "$1" = dc ] && sub=Virtual-On
    d=/media/fat/savestates/$sub
    for r in /media/usb0 /media/usb1 /media/usb2 /media/usb3 /media/usb4 /media/usb5 /media/network /media/fat/cifs; do [ -d "$r/savestates/$sub" ] && { d="$r/savestates/$sub"; break; }; done
    mkdir -p "$d" && export STATE_FILES="$d/Virtual-On"
fi
SAVE=${SAVE:-save}                             # (another folder for tests: SAVE=DIR)
DATA="--data data"; V=arcade
[ "$1" = dc ] && { shift; cd dc || exit 1; mkdir -p "$SAVE"; DATA="--data disc --vmu $SAVE"; V=dc; }
while :; do
    ./von.mister $DATA --headless "$@" > log.txt 2>&1 &
    pid=$!
    wait $pid; s=$?
    kill -0 $pid 2> /dev/null && { wait $pid; s=$?; }
    case $s in
    9) unset STATE_LOAD STATE_REFUSED; echo "run.sh: reset" ;;                  # "Reset" in the OSD (aim.c): once more
    10) unset STATE_REFUSED; STATE_LOAD="$(cat /tmp/$([ $V = dc ] && echo dcvo || echo von)_load)"; export STATE_LOAD; echo "run.sh: $STATE_LOAD" ;;     # "Restore state" (state.c)
    2) [ "$STATE_LOAD" ] || break; unset STATE_LOAD; export STATE_REFUSED=1; echo "run.sh: the state could not be loaded: from the beginning" ;;     # (state.c)
    *) break ;;
    esac
done
back
echo "run.sh: the game ended with $s; ARM $(clock 0) MHz"
[ "$s" = 3 ] || core /media/fat/menu.rbf      # 3: another core was loaded already
exit $s
