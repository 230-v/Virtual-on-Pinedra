#!/bin/sh
# versus.sh NAME [SECONDS]: two random players in Versus on the MiSTer: out/NAME.log, .work, .miss, pictures out/NAME.png
cd "$(dirname "$0")"; n=${1:-vs1}
K="1000:S,1300:S,1500:D,1600:A,$(python3 -c "print(','.join('%d:A'%n for n in range(1750,2600,60)))")"
K2=$(python3 -c "print(','.join('%d:4:8'%n for n in range(1780,2600,60)))")
./mister.sh $n DC_KEYS2=$K2 VO_PLAY=2600 VON_BLOCKS=1 PND_VR2_SHOT=1450,1900,2300,2700,3000,3300,3700,4200,4700,5200,5700,6200 -- --seconds ${2:-120} --keys "$K"
grep -oE 'frames [0-9]+: [0-9.]+ fps, game thread [0-9.]+ ms' out/$n.log; grep 'code block Z\|no frame' out/$n.log; python3 shots.py $n 4
