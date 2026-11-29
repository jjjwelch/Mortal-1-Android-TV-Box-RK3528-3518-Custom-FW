#!/system/bin/sh
# Starts (or reports on) a background memtester run. usage: ddr_test.sh start|status|stop
D=/sys/class/devfreq/dmc; T=/data/local/tmp; LOG=$T/memtester.log
case "$1" in
start)
  pkill -f memtester 2>/dev/null
  chmod 755 $T/memtester
  echo "DDR: cur=$(cat $D/cur_freq) avail=[$(cat $D/available_frequencies)] gov=$(cat $D/governor)"
  echo "MemAvailable: $(grep MemAvailable /proc/meminfo)"
  echo "temp: $(cat /sys/class/thermal/thermal_zone0/temp)"
  # 380 MB, 10 loops (~1-2 hours). Runs detached so the PC can disconnect.
  nohup $T/memtester 380M 10 > $LOG 2>&1 &
  sleep 5; echo "started, pid $(pgrep -f 'memtester 380M')"; head -5 $LOG
  ;;
status)
  echo "running: $(pgrep -f 'memtester 380M' >/dev/null && echo yes || echo no)   DDR cur=$(cat $D/cur_freq)   temp=$(cat /sys/class/thermal/thermal_zone0/temp)   uptime: $(uptime)"
  echo "loops completed: $(grep -c '^Loop' $LOG)   FAILURES: $(grep -ciE 'fail' $LOG)"
  tr '\b' '\n' < $LOG | grep -E 'Loop|FAIL|ok$|Done|error' | tail -25
  ;;
stop) pkill -f memtester; echo stopped;;
esac
