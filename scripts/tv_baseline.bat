@echo off
cd /d C:\platform-tools
set IP=192.168.0.61:2025
adb.exe connect %IP%
set A=adb.exe -s %IP%
set R=tv_baseline.txt
echo === REAL RAM (device tree memory node, hex base/size pairs) === > %R%
%A% shell "su 0 sh -c 'xxd -p /proc/device-tree/memory*/reg 2>/dev/null || od -An -tx1 /proc/device-tree/memory*/reg'" >> %R% 2>&1
echo === KERNEL BOOT MEMORY LINE === >> %R%
%A% shell "su 0 dmesg | grep -iE 'Memory:|totalram|ddr|lowmem|highmem' | head -20" >> %R% 2>&1
echo === MEMINFO === >> %R%
%A% shell "cat /proc/meminfo | head -20" >> %R% 2>&1
%A% shell "dumpsys meminfo | tail -12" >> %R% 2>&1
echo === ZRAM / SWAP === >> %R%
%A% shell "cat /proc/swaps; cat /sys/block/zram0/disksize /sys/block/zram0/comp_algorithm 2>/dev/null" >> %R% 2>&1
echo === CPU === >> %R%
%A% shell "cat /proc/cpuinfo | head -12; for c in 0 1 2 3; do echo cpu$c $(cat /sys/devices/system/cpu/cpu$c/cpufreq/scaling_governor) $(cat /sys/devices/system/cpu/cpu$c/cpufreq/scaling_cur_freq) max=$(cat /sys/devices/system/cpu/cpu$c/cpufreq/scaling_max_freq); done; cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_frequencies /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors" >> %R% 2>&1
echo === GPU === >> %R%
%A% shell "su 0 sh -c 'for d in /sys/class/devfreq/*; do echo $d $(cat $d/governor) cur=$(cat $d/cur_freq) avail=$(cat $d/available_frequencies); done'" >> %R% 2>&1
echo === THERMAL === >> %R%
%A% shell "for t in /sys/class/thermal/thermal_zone*; do echo $t $(cat $t/type) $(cat $t/temp); done" >> %R% 2>&1
echo === DISPLAY / UI === >> %R%
%A% shell "wm size; wm density; dumpsys display | grep -m3 -iE 'mode|fps|refresh'; settings get global window_animation_scale; settings get global transition_animation_scale; settings get global animator_duration_scale" >> %R% 2>&1
echo === LMK / RAM CONFIG === >> %R%
%A% shell "getprop | grep -iE 'lmk|low_ram|dalvik.vm.heap|zram|swap|dex2oat|jit'" >> %R% 2>&1
echo === STORAGE SPEED (read 64MB from super) === >> %R%
%A% shell "su 0 sh -c 'echo 3 > /proc/sys/vm/drop_caches; time dd if=/dev/block/by-name/super of=/dev/null bs=1M count=64'" >> %R% 2>&1
echo === TOP CPU / MEMORY USERS === >> %R%
%A% shell "top -b -n 1 -m 15" >> %R% 2>&1
%A% shell "dumpsys meminfo -s | head -45" >> %R% 2>&1
echo Done. Results in C:\platform-tools\%R%
pause
