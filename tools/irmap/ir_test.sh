#!/system/bin/sh
# Live test of the IR remote helper (before it goes into firmware v1.15).
B=/data/local/tmp/m1irmapd
old=$(pgrep -f 'm1irmap[d]')
[ -n "$old" ] && echo "old helper cpu (utime stime): $(cut -d' ' -f14,15 /proc/$old/stat)"
pkill -f 'm1irmap[d]' 2>/dev/null; sleep 1
cp /data/local/tmp/m1irmapd.new $B && chmod 755 $B
setsid $B >/data/local/tmp/m1irmapd.log 2>&1 < /dev/null &
sleep 2
echo "--- helper"
ps -A | grep m1irmap
echo "code_print=$(cat /sys/module/rockchip_pwm_remotectl/parameters/code_print)"
echo
echo ">>> Press a few buttons on BOTH remotes now (15 seconds)..." >&2
sleep 15
echo "--- ir_last: $(cat /data/misc/mortal1/ir_last)"
ls -l /data/misc/mortal1/
pid=$(pgrep -f 'm1irmap[d]'); echo "helper cpu (utime stime): $(cut -d' ' -f14,15 /proc/$pid/stat)"
echo "--- kernel log"
dmesg | grep -E "USERCODE|RMC_GETDATA|m1irmapd" | tail -n 30
am force-stop com.android.tv.settings
echo "--- done"
