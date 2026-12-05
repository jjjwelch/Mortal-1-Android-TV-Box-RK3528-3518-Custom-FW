@echo off
rem Wake test: reads Android's wake-key settings, then records what the remote sends while the box sleeps.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_wake_test.txt
adb.exe connect %IP% >nul
> %OUT% echo === wake key settings ===
for %%r in (config_wakeOnDpadKeyPress config_wakeOnBackKeyPress config_wakeOnAssistKeyPress) do (
  <nul set /p "=%%r = " >> %OUT%
  adb.exe -s %IP% shell cmd overlay lookup android android:bool/%%r >> %OUT% 2>&1
)
>> %OUT% echo === overlays on android ===
adb.exe -s %IP% shell "cmd overlay list android" >> %OUT% 2>&1
adb.exe -s %IP% shell logcat -c
echo.
echo The box will go to sleep. Then:
echo   1. wait 5 seconds, press DOWN once
echo   2. wait 5 seconds, press HOME once
echo   3. if it's still asleep, wait 5 seconds, press OK once
echo   4. if it's STILL asleep, press POWER
echo Note which button brought the picture back. This takes about 40 seconds.
pause
adb.exe -s %IP% shell input keyevent KEYCODE_SLEEP
adb.exe -s %IP% shell "su 0 sh -c 'timeout 40 getevent -lt > /data/local/tmp/ev.txt 2>&1'"
set /p WB=Which button brought the picture back? (down/home/ok/power): 
>> %OUT% echo woke_with=%WB%
>> %OUT% echo === remote events while asleep ===
adb.exe -s %IP% shell "su 0 cat /data/local/tmp/ev.txt" >> %OUT%
>> %OUT% echo === power log ===
adb.exe -s %IP% shell "logcat -d | grep -i -E 'Going to sleep|Waking up|wakeUp|PowerManagerService|interceptKey|WindowManager.*wake' | tail -30" >> %OUT%
type %OUT%
echo.
echo Done - tell Claude.
pause
