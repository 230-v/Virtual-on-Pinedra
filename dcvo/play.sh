#!/bin/bash
# play.sh: the Dreamcast version in a window on this desktop, with sound; one or two players. DISC=DIR: the folder with your disc's .gdi. Extra arguments go to the program.
cd "$(dirname "$0")/.." || exit 1
[ -n "$DISC" ] || . game/out/dc/disc.sh
mkdir -p dcvo/save
RT=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
A=(--rm --init --network none --security-opt label=disable --cap-add SYS_RAWIO -e HOME=/tmp -e PND_PIN=0 -e DISPLAY="$DISPLAY"
   -v /tmp/.X11-unix:/tmp/.X11-unix -v "$PWD":/work -v "$DISC":/disc:ro -w /work/dcvo)
[ -n "$XAUTHORITY" ] && A+=(-e XAUTHORITY=/tmp/xauth -v "$XAUTHORITY":/tmp/xauth:ro)
[ -S "$RT/pulse/native" ] && A+=(-e PULSE_SERVER=unix:/tmp/pulse -v "$RT/pulse/native":/tmp/pulse)
# (the container's graphics driver may be older than the card: drawn by the processor, unless GPU=1)
if [ "$GPU" = 1 ]; then A+=(--device /dev/dri); else A+=(-e LIBGL_ALWAYS_SOFTWARE=1); fi
[ -d /dev/input ] && A+=(-v /dev/input:/dev/input:ro -v /run/udev:/run/udev:ro)
cat <<'T'
Virtual-On (Dreamcast): two gamepads, or one and the keyboard as player 2
  gamepad    d-pad move, stick left/right turn, stick up/down centre weapon, triggers = weapons, X/B (left/right button) turbo, Y (top) jump, A (bottom) crouch, Start
  keyboard   arrows move, J L turn, I K centre weapon, A S weapons, C X turbo, V jump, Z crouch, Enter start
Close the window to stop.
T
exec podman run "${A[@]}" --group-add keep-groups vo-port ${BIN:-build/native/dcvo.tr} --data /disc --vmu save "$@"
