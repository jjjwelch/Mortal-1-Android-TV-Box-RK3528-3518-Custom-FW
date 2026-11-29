#!/system/bin/sh
# Read-only: shows which GPU / DDR / CPU frequencies are actually used during UI activity.
G=/sys/class/devfreq/ff700000.gpu; D=/sys/class/devfreq/dmc; C=/sys/devices/system/cpu/cpufreq/policy0
show() {
  echo "--- GPU: governor=$(cat $G/governor) cur=$(cat $G/cur_freq) min=$(cat $G/min_freq) max=$(cat $G/max_freq) avail=[$(cat $G/available_frequencies)] load=$(cat $G/load 2>/dev/null)"
  echo "--- DDR: governor=$(cat $D/governor) cur=$(cat $D/cur_freq) min=$(cat $D/min_freq) max=$(cat $D/max_freq) avail=[$(cat $D/available_frequencies)] status=$(cat $D/system_status 2>/dev/null)"
  echo "--- CPU: governor=$(cat $C/scaling_governor) cur=$(cat $C/scaling_cur_freq) avail=[$(cat $C/scaling_available_frequencies)] hw_max=$(cat $C/cpuinfo_max_freq)"
}
echo "=== IDLE ==="; show
echo "=== GPU time-in-state BEFORE ==="; cat $G/trans_stat
echo "=== DDR time-in-state BEFORE ==="; cat $D/trans_stat 2>/dev/null | head -12
echo "=== generating UI load for ~25 s (Settings, scrolling, home rows) ==="
am start -a android.settings.SETTINGS >/dev/null 2>&1; sleep 2
for i in $(seq 1 20); do input keyevent KEYCODE_DPAD_DOWN; done
for i in $(seq 1 20); do input keyevent KEYCODE_DPAD_UP; done
input keyevent KEYCODE_HOME; sleep 2
for i in $(seq 1 15); do input keyevent KEYCODE_DPAD_RIGHT; done
for i in $(seq 1 6); do input keyevent KEYCODE_DPAD_DOWN; for j in 1 2 3 4 5 6; do input keyevent KEYCODE_DPAD_RIGHT; done; done
for k in 1 2 3 4 5; do echo "   during load: GPU cur=$(cat $G/cur_freq) load=$(cat $G/load 2>/dev/null)  DDR cur=$(cat $D/cur_freq)  CPU cur=$(cat $C/scaling_cur_freq)"; input keyevent KEYCODE_DPAD_LEFT; input keyevent KEYCODE_DPAD_LEFT; done
input keyevent KEYCODE_HOME
echo "=== GPU time-in-state AFTER ==="; cat $G/trans_stat
echo "=== DDR time-in-state AFTER ==="; cat $D/trans_stat 2>/dev/null | head -12
echo "=== DDR details ==="
ls /sys/class/devfreq/dmc/ ; cat /sys/kernel/debug/dmcfreq/* 2>/dev/null | head -20
dmesg | grep -iE 'dmc|ddr|dfi' | head -20
cat /proc/device-tree/dmc/compatible 2>/dev/null; echo
echo "=== GPU driver / temps ==="; dmesg | grep -iE 'mali|gpu' | head -15; echo "temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
echo "=== DONE ==="
