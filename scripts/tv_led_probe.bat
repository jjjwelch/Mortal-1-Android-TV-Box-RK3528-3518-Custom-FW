@echo off
rem LED probe: lists the box's LED controls, then sets combinations and asks what colour you see.
rem Puts everything back at the end. Writes tv_led_probe.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_led_probe.txt
adb.exe connect %IP% >nul
adb.exe -s %IP% shell su 0 setprop ctl.stop mortal1_sleepd
> %OUT% echo === leds ===
adb.exe -s %IP% push led_info.sh /data/local/tmp/led_info.sh >nul
adb.exe -s %IP% shell su 0 sh /data/local/tmp/led_info.sh >> %OUT% 2>&1
echo.
echo I'll set the LED controls four ways. Look at the box each time and type the colour you see
echo (blue, red, purple, or off).
echo.
call :try 1 0
call :try 0 1
call :try 1 1
call :try 0 0
echo.
echo Now the same with the picture off (as in sleep).
adb.exe -s %IP% shell "su 0 sh -c 'echo off > /sys/class/drm/card0-HDMI-A-1/status'"
call :try 1 0
call :try 0 1
call :try 0 0
adb.exe -s %IP% shell "su 0 sh -c 'echo on > /sys/class/drm/card0-HDMI-A-1/status'"
adb.exe -s %IP% shell "su 0 sh -c 'echo 0 > /sys/class/leds/normal/brightness; echo 0 > /sys/class/leds/standby/brightness'"
adb.exe -s %IP% shell su 0 setprop ctl.start mortal1_sleepd
type %OUT%
echo.
echo Done - tell Claude.
pause
exit /b 0

:try
adb.exe -s %IP% shell "su 0 sh -c 'echo %1 > /sys/class/leds/normal/brightness; echo %2 > /sys/class/leds/standby/brightness'"
set C=
set /p C=normal=%1 standby=%2 - what colour is the LED? 
>> %OUT% echo normal=%1 standby=%2 colour=%C%
exit /b 0
