@echo off
rem Starts recording what the display does across real sleeps (until the box restarts). Only watches.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push wake_rec\wake_recorder.sh wake_rec\wake_rec_start.sh wake_rec\wake_rec_get.sh /data/local/tmp/
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/wake_rec_start.sh"
echo.
echo Use the box as normal. After the screen flickers on waking, wait a minute, then run tv_wake_rec_get.bat.
pause
