#!/bin/sh
# pgo.sh record|merge|scene NAME BUILD SCENE [VAR=VALUE...]: the MiSTer build by a profile recorded on the MiSTer (PGO=gen ./build_arm.sh, copied to out/pgo/gen.mister)
cd "$(dirname "$0")"; M=../game/tools/m
sel() { K=$(python3 -c "print(','.join('%d:%s'%(n,'SA'[i%2]) for i,n in enumerate(range(300,1160,50))))"); t=1260; for c in $(echo $1 | sed 's/O//; s/./& /g'); do K="$K,$t:$c"; t=$((t+45)); done; K="$K,$((t+70)):A"; P=$((t+320)); }
# a scene's keys K, the random player's first frame P, what else E: demo (the game's own demonstrations), vs (two players), tr (training, any arena), or a way on the select screen (cover.sh)
scene() { E=
  case $1 in
    demo) K="9:B"; P=99999999 ;;
    vs) K="1000:S,1300:S,1500:D,1600:A,$(python3 -c "print(','.join('%d:A'%n for n in range(1750,2600,60)))")"; P=2600; E="DC_KEYS2=$(python3 -c "print(','.join('%d:4:8'%n for n in range(1780,2600,60)))")" ;;
    tr) K="1000:S,1300:S,1500:D,1700:A,1800:A,1900:A,2000:A,2100:A,2200:A"; P=2500 ;;
    *) sel $1 ;;
  esac; }
case $1 in
  scene) n=$2 b=$3 w=$4; shift 4; scene $w; BUILD=$b ./mister.sh $n VO_PLAY=$P VON_BLOCKS=1 $E "$@" PND_EVLOG=/tmp/ev.bin -- --seconds ${SECS:-150} --keys "$K" | tail -1; $M 'cat /tmp/ev.bin; rm -f /tmp/ev.bin' > out/$n.ev ;;
  record) shift; for w in ${*:-demo O DDDR UR vs tr}; do
      $M 'rm -f /tmp/p.profraw'; SECS=${SECS:-240} ./pgo.sh scene rec_$w out/pgo/gen.mister $w PND_MLOCK=0 LLVM_PROFILE_FILE=/tmp/p.profraw
      $M 'cat /tmp/p.profraw; rm -f /tmp/p.profraw' > out/pgo/$w.profraw
      echo "$w: $(grep -oE '[0-9]+ frames, [0-9]+ interrupts' out/rec_$w.log | tail -1), $(grep -oE 'frames [0-9]+: [0-9.]+ fps' out/rec_$w.log | awk '{print $3}' | tr '\n' ' ') $(stat -c %s out/pgo/$w.profraw) bytes"; done ;;
  merge) podman run --rm --security-opt label=disable -v $PWD/..:/work -w /work/dcvo vo-port-arm sh -c 'cd out/pgo; llvm-profdata-16 merge -sparse -o ../../port/mister.profdata $(ls *.profraw | grep -v qemu) && llvm-profdata-16 show ../../port/mister.profdata | tail -4'; ls -la port/mister.profdata ;;
esac
