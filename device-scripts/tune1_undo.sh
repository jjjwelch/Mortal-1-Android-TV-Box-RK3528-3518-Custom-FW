#!/system/bin/sh
pm enable com.google.android.apps.tv.launcherx
pm enable com.google.android.leanbacklauncher
cmd package set-home-activity com.google.android.apps.tv.launcherx/com.google.android.apps.tv.launcherx.home.HomeActivity 2>/dev/null
echo "Restored. If a launcher chooser appears, pick one."
