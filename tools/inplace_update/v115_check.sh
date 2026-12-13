#!/system/bin/sh
echo "service: $(getprop init.svc.mortal1_irmapd)"
ps -A | grep m1irmap
ls -l /system/bin/m1irmapd /data/misc/mortal1/
dmesg | grep m1irmapd | tail -5
echo "sleep service: $(getprop init.svc.mortal1_sleepd)"
echo "launcher: $(dumpsys package dev.mortal1.launcher | grep -m1 versionName)"
