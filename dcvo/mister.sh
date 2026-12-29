#!/bin/sh
# mister.sh NAME [VAR=VALUE...] -- ARGS: the Dreamcast version on the MiSTer (a changed build is sent first): out/NAME.log, .work, .miss and its pictures out/NAME/. BUILD=FILE: that program
cd "$(dirname "$0")"; M=../game/tools/m; n=$1; shift; V=; while [ "$1" != -- ]; do V="$V $1"; shift; done; shift
for i in 1 2 3 4 5 6 7 8 9 10; do [ "$($M 'pidof von.mister > /dev/null || cat /tmp/CORENAME')" = MENU ] && break; sleep 2; done
[ "$($M 'cat /tmp/CORENAME')" = MENU ] || { echo "the MiSTer is in use (not at its menu): not run"; exit 1; }
D=/media/fat/games/virtualon; B=${BUILD:-build/native/dcvo.mister}
[ "$(md5sum < $B)" = "$($M "md5sum < $D/dc/von.mister")" ] || gzip -1 -c $B | $M "cd $D/dc && gzip -dc > von.new && chmod 755 von.new && mv von.new von.mister && sync"
$M "cd $D; mkdir -p dc/shots; rm -f dc/shots/*; export PND_STATS=300 PND_SPLASH=0 PND_TADUMP_DIR=shots PND_WORK=shots/work.txt SH4_TR_MISSES=shots/miss.txt $V; sh run.sh dc $*" | tail -1
$M "cat $D/dc/log.txt" > out/$n.log; $M "cat $D/dc/shots/work.txt" > out/$n.work 2>/dev/null; $M "cat $D/dc/shots/miss.txt" > out/$n.miss 2>/dev/null
rm -rf out/$n; mkdir -p out/$n; $M "cd $D/dc/shots; tar -cf - vr2shot_*; rm -f vr2shot_*" 2>/dev/null | tar -xf - -C out/$n 2>/dev/null; ls out/$n | wc -l
