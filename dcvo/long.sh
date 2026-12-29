#!/bin/sh
# long.sh NAME SECONDS [VAR=VALUE...]: the whole game over and over on the MiSTer (VON_WIN=1): out/NAME.log. The player's memory card is put back at the end
cd "$(dirname "$0")"; n=$1 s=$2; shift 2; M=../game/tools/m; S=/media/fat/games/virtualon/dc/save
$M "[ -f $S/vmu.before-test ] || cp $S/vmu.bin $S/vmu.before-test"
K=$(python3 -c "print(','.join('%d:%s'%(n,'SA'[i%2]) for i,n in enumerate(range(300,1160,50)))+',1330:A')")
BUILD=${BUILD:-build/native/dcvo.mister} ./mister.sh $n VO_PLAY=1580 VON_WIN=1 VON_BLOCKS=1 PND_STATS=3600 "$@" -- --seconds $s --keys "$K"
$M "cat $S/vmu.bin" > out/$n.vmu; $M "mv $S/vmu.before-test $S/vmu.bin; sync; md5sum $S/vmu.bin"
