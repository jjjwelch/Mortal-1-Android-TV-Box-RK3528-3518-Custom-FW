#!/system/bin/sh
for p in /sys/devices/system/cpu/cpufreq/policy*; do echo interactive > $p/scaling_governor; echo "$p governor=$(cat $p/scaling_governor)"; done
echo "CPU back to on-demand (interactive). App compilation is left as is (harmless)."
