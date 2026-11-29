#!/system/bin/sh
# Tuning step 1: make Android TV Home the default launcher; remove Google TV and Leanback launchers.
# Reversible with tune1_undo.sh
echo "=== HOME CANDIDATES ==="
cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME
HOME_ACT=$(cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME | sed 's/^ *//' | grep '^com.google.android.tvlauncher/' | head -1)
echo "Chosen: $HOME_ACT"
[ -z "$HOME_ACT" ] && { echo "ERROR: Android TV Home activity not found, nothing changed"; exit 1; }
cmd package set-home-activity "$HOME_ACT"
pm uninstall --user 0 com.google.android.apps.tv.launcherx
pm uninstall --user 0 com.google.android.leanbacklauncher
am force-stop com.google.android.apps.tv.launcherx
echo "=== REMOVED? (blank = gone) ==="; pm list packages | grep -E "launcherx|leanbacklauncher"
input keyevent KEYCODE_HOME; sleep 6
echo "=== HOME NOW ==="; cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1
echo "=== LAUNCH: Home (cold) ==="; am force-stop com.google.android.tvlauncher; sleep 1; am start -W -a android.intent.action.MAIN -c android.intent.category.HOME | grep -E 'TotalTime|WaitTime|Activity'
sleep 5
echo "=== LAUNCH: Settings (cold) ==="; am force-stop com.android.tv.settings; am start -W -a android.settings.SETTINGS | grep -E 'TotalTime|WaitTime'
input keyevent KEYCODE_HOME; sleep 5
echo "=== PSS TOP 15 ==="; dumpsys meminfo | sed -n '/Total PSS by process/,/Total PSS by OOM/p' | head -17
echo "=== RAM SUMMARY ==="; dumpsys meminfo | grep -E 'Used RAM|Free RAM|ZRAM'
echo "=== DONE ==="
