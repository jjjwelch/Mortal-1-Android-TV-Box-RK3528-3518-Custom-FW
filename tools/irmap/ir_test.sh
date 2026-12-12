#!/system/bin/sh
# Live test of the IR remote helper (before it goes into firmware v1.15).
B=/data/local/tmp/m1irmapd
pkill -f 'm1irmap[d]' 2>/dev/null; sleep 1
cp /data/local/tmp/m1irmapd.new $B && chmod 755 $B
rm -f /data/local/tmp/m1irmapd.log
setsid $B >/data/local/tmp/m1irmapd.log 2>&1 < /dev/null &
sleep 2
echo "--- helper"
ps -A | grep m1irmap
ls -l /data/misc/mortal1/
cat /data/local/tmp/m1irmapd.log
getevent -il 2>/dev/null | grep -A2 -i "Mortal1 IR" | head -4
am force-stop com.android.tv.settings
echo "--- done"
