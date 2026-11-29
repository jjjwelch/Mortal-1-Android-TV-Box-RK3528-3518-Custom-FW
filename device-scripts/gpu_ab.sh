#!/system/bin/sh
# Fair GPU A/B: stock (simple_ondemand, mostly 700 MHz) vs performance (fixed 800 MHz).
# 6 rounds in order A B B A A B, two workloads per round, each starting cold so content reloads.
G=/sys/class/devfreq/ff700000.gpu
S=com.android.tv.settings; L=com.google.android.tvlauncher
stats() { # pkg -> "frames janky% p50 p90 p99"
  dumpsys gfxinfo $1 | awk '/Total frames rendered/{f=$4} /Janky frames:/{gsub(/[()%]/,"",$4); j=$4} /^50th percentile:/{p50=$3} /^90th percentile:/{p90=$3} /^99th percentile:/{p99=$3}
    END{gsub(/ms/,"",p50);gsub(/ms/,"",p90);gsub(/ms/,"",p99); print f, j, p50, p90, p99}'
}
settings_list() {
  am force-stop $S; sleep 1
  am start -a android.settings.MANAGE_APPLICATIONS_SETTINGS >/dev/null 2>&1; sleep 4
  dumpsys gfxinfo $S reset >/dev/null
  for i in $(seq 1 30); do input keyevent KEYCODE_DPAD_DOWN; done
  for i in $(seq 1 30); do input keyevent KEYCODE_DPAD_UP; done
  sleep 1; stats $S
}
home_rows() {
  input keyevent KEYCODE_HOME; sleep 1
  am force-stop $L; sleep 1
  input keyevent KEYCODE_HOME; sleep 6           # cold launcher: rows/artwork load fresh
  dumpsys gfxinfo $L reset >/dev/null
  for r in 1 2 3; do
    for i in $(seq 1 10); do input keyevent KEYCODE_DPAD_RIGHT; done
    input keyevent KEYCODE_DPAD_DOWN
    for i in $(seq 1 10); do input keyevent KEYCODE_DPAD_LEFT; done
    input keyevent KEYCODE_DPAD_DOWN
  done
  for i in 1 2 3 4 5 6; do input keyevent KEYCODE_DPAD_UP; done
  sleep 1; stats $L
}
echo "round governor workload frames janky% p50ms p90ms p99ms temp"
n=0
for gov in simple_ondemand performance performance simple_ondemand simple_ondemand performance; do
  n=$((n+1)); echo $gov > $G/governor; sleep 2
  echo "$n $gov settings $(settings_list) $(cat /sys/class/thermal/thermal_zone0/temp)"
  echo "$n $gov home $(home_rows) $(cat /sys/class/thermal/thermal_zone0/temp)"
done > /data/local/tmp/gpu_ab_rows.txt
cat /data/local/tmp/gpu_ab_rows.txt
echo
echo "=== AVERAGES (per governor, per workload) ==="
awk 'NF==9{k=$2" "$3; c[k]++; f[k]+=$4; j[k]+=$5; a[k]+=$6; b[k]+=$7; d[k]+=$8}
  END{printf "%-16s %-9s %7s %7s %6s %6s %6s\n","governor","workload","frames","janky%","p50","p90","p99";
      for (k in c){split(k,x," "); printf "%-16s %-9s %7.0f %7.1f %6.1f %6.1f %6.1f\n",x[1],x[2],f[k]/c[k],j[k]/c[k],a[k]/c[k],b[k]/c[k],d[k]/c[k]}}' /data/local/tmp/gpu_ab_rows.txt | sort
echo simple_ondemand > $G/governor
echo "GPU set back to stock: $(cat $G/governor)"
input keyevent KEYCODE_HOME
