#!/system/bin/sh
# Repeatable benchmark: 3 cold launches each, after the box has settled.
launch() { am force-stop $2; sleep 2; am start -W $3 2>/dev/null | grep -oE 'TotalTime: [0-9]+' | grep -oE '[0-9]+'; }
for app in home settings; do
  t=""
  for i in 1 2 3; do
    input keyevent KEYCODE_HOME; sleep 4
    case $app in
      home) am start -a android.settings.SETTINGS >/dev/null 2>&1; sleep 3
            v=$(launch home com.google.android.tvlauncher "-a android.intent.action.MAIN -c android.intent.category.HOME");;
      settings) v=$(launch settings com.android.tv.settings "-a android.settings.SETTINGS");;
    esac
    t="$t $v"
  done
  echo "$app cold launch ms:$t"
done
input keyevent KEYCODE_HOME; sleep 8
dumpsys meminfo | grep -E 'Used RAM|Free RAM|ZRAM'
echo "governor: $(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor)  freq: $(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq)  temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
echo "uptime: $(uptime)"
