@echo off
rem Checks the v1.11 sleep service is running and Android's own sleep is off. Writes tv_sleep_verify.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_sleep_verify.txt
adb.exe connect %IP% >nul
> %OUT% echo === sleep service ===
adb.exe -s %IP% shell "getprop init.svc.mortal1_sleepd" >> %OUT%
adb.exe -s %IP% shell "su 0 sh -c 'ps -A -o PID,LABEL,ARGS | grep [m]ortal1_sleepd'" >> %OUT%
adb.exe -s %IP% shell "logcat -d -s mortal1_sleep" >> %OUT%
>> %OUT% echo === Android sleep (should be 3 and 2147483647) ===
adb.exe -s %IP% shell settings get global stay_on_while_plugged_in >> %OUT%
adb.exe -s %IP% shell settings get system screen_off_timeout >> %OUT%
>> %OUT% echo === sleep minutes (blank = 60) ===
adb.exe -s %IP% shell getprop persist.mortal1.sleep_minutes >> %OUT%
type %OUT%
echo.
echo To try it now, press POWER on the remote: the picture goes off and the LED red.
echo Then press any button (DOWN, OK, BACK...) to wake it.
pause
