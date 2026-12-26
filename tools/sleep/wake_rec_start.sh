#!/system/bin/sh
D=/data/local/tmp
[ -f $D/wakerec/pid ] && kill $(cat $D/wakerec/pid) 2>/dev/null
setsid sh $D/wake_recorder.sh > /dev/null 2>&1 < /dev/null &
sleep 2
p=$(cat $D/wakerec/pid 2>/dev/null)
if [ -n "$p" ] && [ -d /proc/$p ]; then echo "RECORDER RUNNING (pid $p)"; else echo "RECORDER DID NOT START"; fi
