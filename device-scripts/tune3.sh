#!/system/bin/sh
# Tuning step 3: compile SystemUI and Google Play services; run the CPU at full speed.
# The CPU setting lasts until reboot (it will be made permanent in the next image build). Undo: tune3_undo.sh
echo "=== BEFORE ==="
for p in com.android.systemui com.google.android.gms; do
  echo "$p: $(dumpsys package dexopt | grep -A3 "\[$p\]" | grep -m1 -oE 'status=[a-z-]+')"
done
for p in /sys/devices/system/cpu/cpufreq/policy*; do echo "$p governor=$(cat $p/scaling_governor) cur=$(cat $p/scaling_cur_freq) max=$(cat $p/scaling_max_freq)"; done
echo "temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
echo "=== COMPILING SystemUI (speed) ==="; date
cmd package compile -m speed -f com.android.systemui
echo "=== COMPILING Google Play services (speed-profile; can take several minutes) ==="; date
cmd package compile -m speed-profile -f com.google.android.gms
date
echo "=== CPU GOVERNOR -> performance ==="
for p in /sys/devices/system/cpu/cpufreq/policy*; do echo performance > $p/scaling_governor; done
sleep 2
echo "=== AFTER ==="
for p in com.android.systemui com.google.android.gms; do
  echo "$p: $(dumpsys package dexopt | grep -A3 "\[$p\]" | grep -m1 -oE 'status=[a-z-]+')"
done
for p in /sys/devices/system/cpu/cpufreq/policy*; do echo "$p governor=$(cat $p/scaling_governor) cur=$(cat $p/scaling_cur_freq)"; done
echo "temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
am force-stop com.android.systemui 2>/dev/null
echo "=== DONE (run tv_bench.bat next) ==="
