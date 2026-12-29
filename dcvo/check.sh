#!/bin/sh
# check.sh [-b] [SECONDS] [EVERY]: the routines by hand (von_kernel.c) against the interpreter in the played fights, one call in EVERY. -b: translate and build the checking program first
cd "$(dirname "$0")" || exit 1
B="podman run --rm --security-opt label=disable -v $(cd .. && pwd):/work -w /work/dcvo"
if [ "$1" = -b ]; then shift
  $B vo-port python3 tools/10-port/von_tr.py > /dev/null || exit 1
  c=build/native/tr/sh4_tr_conf.h; echo '#define SH4_TR_CHECK 1' >> $c
  $B -e PORT_TR=1 -e PORT_TEXT=0x50000000 -e PORT_EXE=dcvo.chk vo-port python3 tools/10-port/native_build.py 2>&1 | grep -E ' error|link|undefined' | tail -12
  sed -i '/SH4_TR_CHECK/d' $c
fi
K=$(python3 -c "print(','.join('%d:%s'%(n,'SA'[i%2]) for i,n in enumerate(range(300,1400,50))))")
./run.sh -e BIN=build/native/dcvo.chk -e VO_PLAY=1500 -e VON_NATIVE=1 -e SH4_TR_CHECK=1 -e SH4_TR_CHECK_FROM=${FROM:-0} -e SH4_TR_CHECK_EVERY=${2:-37} --seconds ${1:-150} --keys "$K" > out/chk.log 2>&1
for a in 8C015D20 8C015DF4 8C0167C0 8C017150 8C014F06 8C015B42 8C015C60 8C19D394 8C19B7D0; do echo $a the same $(grep -c "by hand $a, .*the same" out/chk.log), differs $(grep -c "by hand $a, .*DIFF" out/chk.log), too many writes $(grep -c "by hand $a, .*too many" out/chk.log); done
grep -B6 DIFF out/chk.log | head -${L:-20}; tail -1 out/chk.log | cut -c1-200
