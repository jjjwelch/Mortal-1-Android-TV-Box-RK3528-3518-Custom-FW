#!/system/bin/sh
# Why does Android switch the launcher's accessibility service off? Run as root.
C=dev.mortal1.launcher/dev.mortal1.launcher.SettingsSounds
echo "=== before ==="
echo "enabled=[$(settings get secure enabled_accessibility_services)] a11y=$(settings get secure accessibility_enabled)"
logcat -c
settings put secure enabled_accessibility_services $C
settings put secure accessibility_enabled 1
echo "=== right after setting ==="
echo "enabled=[$(settings get secure enabled_accessibility_services)] a11y=$(settings get secure accessibility_enabled)"
sleep 4
echo "=== 4 s later ==="
echo "enabled=[$(settings get secure enabled_accessibility_services)] a11y=$(settings get secure accessibility_enabled)"
echo "=== accessibility log ==="
logcat -d | grep -i -E 'accessib|SettingsSounds|M1Sounds|restricted' | tail -60
echo "=== installed accessibility services ==="
dumpsys accessibility | grep -i -E 'installed|SettingsSounds|Enabled services|Bound services|Binding|Crashed' | head -20
echo "=== app ops ==="
cmd appops get dev.mortal1.launcher 2>&1 | head -30
echo "=== package ==="
dumpsys package dev.mortal1.launcher | grep -i -E 'installerPackageName|initiatingPackageName|WRITE_SECURE|SettingsSounds|flags=|privateFlags' | head -20
pm list packages -i dev.mortal1.launcher
