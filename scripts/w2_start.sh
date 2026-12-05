#!/system/bin/sh
# Records for 2 minutes on the box itself: remote events, system log, kernel suspend count every 5 s.
D=/data/local/tmp
rm -f $D/w2_ev.txt $D/w2_log.txt $D/w2_tick.txt
setsid nohup sh -c "timeout 120 getevent -lt > $D/w2_ev.txt 2>&1" > /dev/null 2>&1 < /dev/null &
setsid nohup sh -c "timeout 120 logcat -v time > $D/w2_log.txt 2>&1" > /dev/null 2>&1 < /dev/null &
setsid nohup sh -c "for i in \$(seq 1 24); do echo \"\$(cat /proc/uptime) suspends=\$(cat /sys/power/suspend_stats/success)\" >> $D/w2_tick.txt; sleep 5; done" > /dev/null 2>&1 < /dev/null &
echo recording started
