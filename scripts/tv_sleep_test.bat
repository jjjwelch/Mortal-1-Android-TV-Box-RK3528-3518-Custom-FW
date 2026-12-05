@echo off
rem Live test of the Mortal-1 sleep service (LED fix) with a 1-minute timer. Changes nothing permanent:
rem the service stops at the end of the test (or at the next reboot). Writes tv_sleep_test.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_sleep_test.txt
adb.exe connect %IP% >nul
> %OUT% echo === box ===
adb.exe -s %IP% shell "su 0 sh -c 'echo selinux=$(getenforce) product=$(getprop ro.target.product) build=$(getprop ro.build.type) su_context=$(id -Z); echo hdmi=$(cat /sys/class/drm/card0-HDMI-A-1/status) led_normal=$(cat /sys/class/leds/normal/brightness) led_standby=$(cat /sys/class/leds/standby/brightness)'" >> %OUT%
rem Android must never sleep on its own on this box (its sleep ignores every key but Power)
adb.exe -s %IP% shell settings put global stay_on_while_plugged_in 3
adb.exe -s %IP% shell settings put system screen_off_timeout 2147483647
adb.exe -s %IP% shell su 0 setprop ctl.stop mortal1_sleepd
adb.exe -s %IP% push sleepd.sh /data/local/tmp/sleepd.sh >nul
adb.exe -s %IP% push sd_start.sh /data/local/tmp/sd_start.sh >nul
adb.exe -s %IP% shell su 0 sh /data/local/tmp/sd_start.sh > sd_start.txt 2>&1
type sd_start.txt
type sd_start.txt >> %OUT%
echo.
echo The sleep service is running with a 1-minute timer.
echo   1. Put the remote down and don't touch anything for 1 minute.
echo      The TV should lose the picture and the box LED should go red.
echo   2. Press DOWN once. The picture should come back.
echo   3. Press POWER once. It should go to sleep straight away. Watch the LED for 10 seconds.
echo   4. Press POWER again. It should wake up (no boot animation).
echo When you've done all four, come back here.
pause
set /p R1=Step 1 - did the picture go off and the LED go red after a minute? (y/n): 
set /p R2=Step 2 - did DOWN bring the picture back? (y/n): 
set /p R3=Step 3 - did POWER put it to sleep, and what colour was the LED after 10 s? (e.g. y red): 
set /p R4=Step 4 - did POWER wake it without a reboot, and what colour is the LED now? (e.g. y blue): 
>> %OUT% echo idle_sleep=%R1% down_wake=%R2% power_sleep=%R3% power_wake=%R4%
adb.exe connect %IP% >nul
adb.exe -s %IP% shell "su 0 pkill -f 'sleep[d]\.sh'"
adb.exe -s %IP% shell su 0 setprop ctl.start mortal1_sleepd
>> %OUT% echo === service log ===
adb.exe -s %IP% shell "su 0 cat /data/local/tmp/sleepd.log" >> %OUT%
adb.exe -s %IP% shell "su 0 sh -c 'echo hdmi=$(cat /sys/class/drm/card0-HDMI-A-1/status) led_normal=$(cat /sys/class/leds/normal/brightness) led_standby=$(cat /sys/class/leds/standby/brightness) fake_shutdown=$(getprop sys.target.fake.shutdown)'" >> %OUT%
type %OUT%
echo.
echo Done - tell Claude.
pause
