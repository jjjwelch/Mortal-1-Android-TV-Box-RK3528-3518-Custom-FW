#!/system/bin/sh
# Starts the sleep service in the background for a live test (1-minute timer).
pkill -f 'sleep[d]\.sh'
MORTAL1_SLEEP_MINUTES=1 setsid nohup sh /data/local/tmp/sleepd.sh > /data/local/tmp/sleepd.log 2>&1 < /dev/null &
sleep 2
if pgrep -f 'sleep[d]\.sh' > /dev/null; then echo "service running"; else echo "service FAILED to start"; cat /data/local/tmp/sleepd.log; fi
