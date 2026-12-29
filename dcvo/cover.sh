#!/bin/sh
# cover.sh [NAME...]: each machine chosen on the MiSTer in the one-player mode and played by the random player for SECS (150) s: out/c_NAME.log, .work, .miss and pictures out/c_NAME.png
cd "$(dirname "$0")"
# NAME: the way to it on the select screen from Temjin, as letters (O: Temjin himself): two columns, seven rows, not quite the arcade's order; the first picture says who it is
way() { echo $1 | sed 's/O//; s/./& /g'; }
[ $# -gt 0 ] || set -- O R U UR UU UUR UUU UUUR D DR DD DDR DDD DDDR
for n; do
  K=$(python3 -c "print(','.join('%d:%s'%(n,'SA'[i%2]) for i,n in enumerate(range(300,1160,50))))"); t=1260; for c in $(way $n); do K="$K,$t:$c"; t=$((t+45)); done; K="$K,$((t+70)):A"; f=$((t+70))
  ./mister.sh c_$n VO_PLAY=$((f+250)) VON_BLOCKS=1 PND_VR2_SHOT=$((f-10)),$((f+700)),$((f+1500)),$((f+2500)),$((f+3500)),$((f+4500)),$((f+5500)),$((f+6500)),$((f+7200)) -- --seconds ${SECS:-150} --keys "$K" > /dev/null
  python3 shots.py c_$n 3 2>/dev/null
  echo "$n: $(grep -oE 'frames [0-9]+: [0-9.]+ fps' out/c_$n.log | awk '{print $3}' | tr '\n' ' ') watchdog $(grep -c 'no frame' out/c_$n.log)"
done
