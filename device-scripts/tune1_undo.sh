#!/system/bin/sh
# Puts the Google TV and Leanback launchers back (they still exist in /system until the next image build).
cmd package install-existing com.google.android.apps.tv.launcherx
cmd package install-existing com.google.android.leanbacklauncher
echo "Restored. If a launcher chooser appears, pick one."
