#!/system/bin/sh
O=/data/local/tmp/wakerec
p=$(cat $O/pid 2>/dev/null)
[ -n "$p" ] && [ -d /proc/$p ] && echo "recorder: running" || echo "recorder: not running (box restarted?)"
for f in $O/rec_*.txt; do [ -f $f ] && { echo "==================== $f"; cat $f; }; done
