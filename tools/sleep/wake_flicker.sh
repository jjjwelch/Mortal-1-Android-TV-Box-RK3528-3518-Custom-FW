#!/system/bin/sh
# One sleep/wake cycle with the sleep service paused, recording what the display and CPU do.
# $1 = 1: today's wake (HDMI forced "on", launcher resumes at once)
#      2: HDMI set to "detect" (normal TV detection), launcher resumes at once
#      3: HDMI forced "on", launcher resumes 6 s later
T=$1
C=/sys/class/drm/card0-HDMI-A-1
LN=/sys/class/leds/normal/brightness; LS=/sys/class/leds/standby/brightness
DBG=/sys/module/drm/parameters/debug
L=dev.mortal1.launcher
O=/data/local/tmp/wf; mkdir -p $O
N0=$(cat $LN); S0=$(cat $LS); D0=$(cat $DBG 2>/dev/null)
now() { cut -d' ' -f1 /proc/uptime; }
mark() { echo "### $(now) $*"; }

cleanup() {
    trap - EXIT HUP INT TERM
    [ -n "$KP" ] && kill $KP 2>/dev/null
    [ -n "$LP" ] && kill $LP 2>/dev/null
    [ -n "$D0" ] && echo $D0 > $DBG 2>/dev/null
    [ -n "$WOKE" ] || echo on > $C/status
    am broadcast -a $L.WAKE -p $L > /dev/null 2>&1
    echo $N0 > $LN; echo $S0 > $LS      # before sleepd starts: it records the awake LEDs
    start mortal1_sleepd
}
trap 'cleanup; exit 1' HUP INT TERM
trap cleanup EXIT

stop mortal1_sleepd
echo "==================== TEST $T"
echo "status=$(cat $C/status) enabled=$(cat $C/enabled) dpms=$(cat $C/dpms)"
echo 4 > $DBG 2>/dev/null
cat /dev/kmsg > $O/k$T.txt 2>/dev/null &
KP=$!
logcat -T 1 -v uptime > $O/l$T.txt 2>/dev/null &
LP=$!
am broadcast -a $L.SLEEP -p $L > /dev/null 2>&1
mark "HDMI off"
echo off > $C/status
sleep 12
if [ "$T" = 2 ]; then W=detect; else W=on; fi
mark "HDMI $W"
echo $W > $C/status
WOKE=1
[ "$T" = 3 ] || am broadcast -a $L.WAKE -p $L > /dev/null 2>&1
mark "wake done"
i=0; prev=""
set -- $(head -1 /proc/stat); b0=$(($2+$3+$4+$7+$8)); t0=$(($b0+$5+$6))
while [ $i -lt 40 ]; do
    set -- $(head -1 /proc/stat); b=$(($2+$3+$4+$7+$8)); t=$(($b+$5+$6))
    d=$((t-t0)); [ $d -gt 0 ] && cpu=$(( (b-b0)*100/d )) || cpu=0
    b0=$b; t0=$t
    echo "$(now) cpu=$cpu% status=$(cat $C/status) enabled=$(cat $C/enabled) dpms=$(cat $C/dpms) $(grep -m1 -iE 'bus_format' /sys/kernel/debug/dri/0/summary 2>/dev/null | tr -s ' \t' ' ')"
    if [ $i = 18 ] && [ "$T" = 3 ]; then mark "launcher resumes"; am broadcast -a $L.WAKE -p $L > /dev/null 2>&1; fi
    i=$((i+1)); sleep 0.3
done
kill $KP $LP 2>/dev/null; KP=""; LP=""
echo "--- kernel (display only)"
grep -iE 'hdmi|vop|drm|hotplug|hpd|phy|hdcp|cec' $O/k$T.txt | grep -viE 'usb|aic|rwnx' | sed 's/^[0-9]*,[0-9]*,\([0-9]*\),[^;]*;/[\1] /' | tail -n 400
echo "--- android (display only)"
grep -iE 'hwc|hotplug|hdmi|DisplayManager|SurfaceFlinger|DisplayDevice|onDisplay|fake.shutdown|ActivityTaskManager: Config|Choreographer|ANR' $O/l$T.txt | grep -v 'avc:' | tail -n 200
rm -f $O/k$T.txt $O/l$T.txt
