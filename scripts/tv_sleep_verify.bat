@echo off
rem Checks the v1.10 sleep setup: settings, light-sleep wakelock, and remote wake flags. Writes tv_sleep_verify.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_sleep_verify.txt
adb.exe connect %IP% >nul
> %OUT% echo === settings ===
<nul set /p "=stay_on_while_plugged_in = " >> %OUT%
adb.exe -s %IP% shell settings get global stay_on_while_plugged_in >> %OUT%
<nul set /p "=screen_off_timeout = " >> %OUT%
adb.exe -s %IP% shell settings get system screen_off_timeout >> %OUT%
adb.exe -s %IP% shell "dumpsys power | grep -E 'mStayOn=|mScreenOffTimeoutSetting'" >> %OUT%
>> %OUT% echo === light sleep wakelock ===
adb.exe -s %IP% shell "su 0 cat /sys/power/wake_lock" >> %OUT%
>> %OUT% echo === remote wake flags (keys marked WAKE / keys total) ===
adb.exe -s %IP% shell "grep -c WAKE /vendor/usr/keylayout/ffa90030_pwm.kl; grep -c '^key' /vendor/usr/keylayout/ffa90030_pwm.kl" >> %OUT%
type %OUT%
echo.
echo Putting the box to sleep now to test it. Wait 30 seconds, then press DOWN on the remote.
pause
adb.exe -s %IP% shell input keyevent KEYCODE_SLEEP
pause
