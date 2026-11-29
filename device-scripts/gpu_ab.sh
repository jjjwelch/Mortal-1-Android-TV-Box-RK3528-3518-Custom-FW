#!/system/bin/sh
# A/B test: GPU governor simple_ondemand (stock) vs performance (fixed 800 MHz).
# Leaves the GPU on 'performance' until the next reboot.
G=/sys/class/devfreq/ff700000.gpu
L=com.google.android.tvlauncher
run_load() {
  input keyevent KEYCODE_HOME; sleep 3
  dumpsys gfxinfo $L reset >/dev/null
  for r in 1 2 3; do
    for i in $(seq 1 12); do input keyevent KEYCODE_DPAD_RIGHT; done
    input keyevent KEYCODE_DPAD_DOWN
    for i in $(seq 1 12); do input keyevent KEYCODE_DPAD_LEFT; done
    input keyevent KEYCODE_DPAD_DOWN
  done
  for i in 1 2 3 4 5 6; do input keyevent KEYCODE_DPAD_UP; done
  sleep 1
  dumpsys gfxinfo $L | grep -E 'Total frames rendered|Janky frames:|50th|90th|95th|99th' | head -6
}
for gov in simple_ondemand performance; do
  echo $gov > $G/governor; sleep 2
  echo "=== GPU governor: $(cat $G/governor)  freq: $(cat $G/cur_freq) ==="
  run_load
  echo "temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
done
echo "=== GPU left at: $(cat $G/governor) $(cat $G/cur_freq) (resets on reboot) ==="
