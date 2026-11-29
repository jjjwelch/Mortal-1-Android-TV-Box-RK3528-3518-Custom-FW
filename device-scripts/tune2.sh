#!/system/bin/sh
# Tuning step 2: run Android's background app compilation now instead of waiting for idle maintenance.
echo "=== BEFORE: compiled state of key apps ==="
for p in com.google.android.tvlauncher com.android.tv.settings com.android.vending com.google.android.gms com.android.systemui; do
  echo "$p: $(dumpsys package dexopt | grep -A3 "\[$p\]" | grep -m1 -oE 'status=[a-z-]+')"
done
echo "=== RUNNING bg-dexopt (can take 10-30 minutes; do not unplug) ==="
date
cmd package bg-dexopt-job
date
echo "=== AFTER ==="
for p in com.google.android.tvlauncher com.android.tv.settings com.android.vending com.google.android.gms com.android.systemui; do
  echo "$p: $(dumpsys package dexopt | grep -A3 "\[$p\]" | grep -m1 -oE 'status=[a-z-]+')"
done
echo "=== DONE ==="
