@echo off
rem Wake test 2: records on the box itself (survives the network dropping during sleep):
rem remote events, the system log and the kernel's suspend counters. Writes tv_wake_test2.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_wake_test2.txt
adb.exe connect %IP% >nul
> %OUT% echo === before ===
adb.exe -s %IP% shell "su 0 sh -c 'echo wake_lock: $(cat /sys/power/wake_lock); for f in /sys/power/suspend_stats/success /sys/power/suspend_stats/fail /sys/power/wakeup_count; do echo $f $(cat $f); done; cat /sys/power/mem_sleep'" >> %OUT%
adb.exe -s %IP% shell "su 0 sh -c 'grep -i mortal1 /sys/kernel/debug/wakeup_sources'" >> %OUT% 2>&1
adb.exe -s %IP% shell "su 0 sh -c 'rm -f /data/local/tmp/w2_*; dmesg -c > /dev/null'"
echo.
echo The box will go to sleep. Then:
echo   1. wait 10 seconds, press DOWN once
echo   2. wait 5 seconds, press HOME once
echo   3. wait 5 seconds, press POWER - count how many POWER presses it takes
echo You have about 2 minutes. When the picture is back, come back here.
pause
adb.exe -s %IP% push w2_start.sh /data/local/tmp/w2_start.sh >nul
adb.exe -s %IP% shell su 0 sh /data/local/tmp/w2_start.sh
adb.exe -s %IP% shell input keyevent KEYCODE_SLEEP
echo Box is going to sleep now.
set /p NP=How many POWER presses did it take? (number): 
>> %OUT% echo power_presses=%NP%
echo Waiting for the recording to finish (2 minutes from when it slept)...
timeout /t 100 /nobreak >nul
adb.exe connect %IP% >nul
>> %OUT% echo === after ===
adb.exe -s %IP% shell "su 0 sh -c 'for f in /sys/power/suspend_stats/success /sys/power/suspend_stats/fail /sys/power/suspend_stats/last_failed_errno /sys/power/suspend_stats/last_failed_step; do echo $f $(cat $f); done'" >> %OUT%
>> %OUT% echo === ticks (uptime, suspend count) ===
adb.exe -s %IP% shell "su 0 cat /data/local/tmp/w2_tick.txt" >> %OUT%
>> %OUT% echo === remote events ===
adb.exe -s %IP% shell "su 0 cat /data/local/tmp/w2_ev.txt" >> %OUT%
>> %OUT% echo === kernel log ===
adb.exe -s %IP% shell "su 0 dmesg" >> %OUT%
>> %OUT% echo === system log (power/input) ===
adb.exe -s %IP% shell "su 0 grep -i -E 'sleep|wak|PowerManager|suspend|interceptKey|InputDispatcher|DisplayPowerController|screen' /data/local/tmp/w2_log.txt | tail -80" >> %OUT%
echo Done - tell Claude.
pause
