#!/system/bin/sh
# Watches the accessibility settings for 25 s while Settings is opened. Run as root.
for i in $(seq 1 25); do
  echo "$(date +%T) enabled=[$(settings get secure enabled_accessibility_services)] a11y=$(settings get secure accessibility_enabled) top=$(dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity' | grep -oE '[a-z0-9_.]+/[A-Za-z0-9_.]+' | head -1)"
  sleep 1
done
echo "=== log ==="
logcat -d | grep -i -E 'accessib|M1Sounds|enabled_accessibility|SettingsProvider|secure' | grep -v -i 'avc:' | tail -60
