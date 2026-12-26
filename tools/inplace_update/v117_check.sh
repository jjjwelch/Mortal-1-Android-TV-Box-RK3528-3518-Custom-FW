#!/system/bin/sh
echo "super: $(sha256sum /dev/block/by-name/super | cut -c1-16)"
echo "global_keys from: $(cmd overlay lookup android android:xml/global_keys 2>&1)"
cmd overlay list android 2>&1 | grep -i mortal
echo "ir helper: $(getprop init.svc.mortal1_irmapd)"
echo "launcher: $(dumpsys package dev.mortal1.launcher 2>/dev/null | grep -m1 versionName)"
