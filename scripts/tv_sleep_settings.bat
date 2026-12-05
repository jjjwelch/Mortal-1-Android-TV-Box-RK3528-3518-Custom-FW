@echo off
rem Sleep after 1 hour without input (instead of staying awake forever while plugged in).
rem The v1.10 in-place updater does this already; run it once after a fresh flash of v1.10 or later.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% shell settings put global stay_on_while_plugged_in 0
adb.exe -s %IP% shell settings put system screen_off_timeout 3600000
adb.exe -s %IP% shell settings put secure sleep_timeout -1
echo Sleep timer set to 1 hour.
pause
