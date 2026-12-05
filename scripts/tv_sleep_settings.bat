@echo off
rem Android's own sleep must stay off on this box: its vendor code ignores every key but Power while
rem asleep and reboots on the second Power press. The firmware's sleep service (v1.11+) sleeps instead.
rem Optional: set the idle time in minutes (default 60, 0 = never), e.g. tv_sleep_settings.bat 30
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% shell settings put global stay_on_while_plugged_in 3
adb.exe -s %IP% shell settings put system screen_off_timeout 2147483647
if not "%1"=="" adb.exe -s %IP% shell su 0 setprop persist.mortal1.sleep_minutes %1
echo Done. Sleep after: 
adb.exe -s %IP% shell getprop persist.mortal1.sleep_minutes
echo (blank = 60 minutes)
pause
