@echo off
rem Watches whether opening Settings switches the launcher's sound service off. Changes nothing.
rem Writes tv_a11y_watch.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP% >nul
adb.exe -s %IP% push a11y_watch.sh /data/local/tmp/a11y_watch.sh >nul
echo On the TV, go to the HOME screen first. Then come back here and press a key.
pause
adb.exe -s %IP% shell logcat -c
echo Recording for 25 seconds. NOW: open Settings on the TV, press DOWN a few times, then stay there.
adb.exe -s %IP% shell su 0 sh /data/local/tmp/a11y_watch.sh > tv_a11y_watch.txt 2>&1
type tv_a11y_watch.txt
echo.
echo Done - tell Claude.
pause
