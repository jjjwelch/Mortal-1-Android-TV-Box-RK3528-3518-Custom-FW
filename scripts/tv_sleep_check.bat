@echo off
rem Sleep check: reads the box's sleep settings and remote setup, then puts the box to sleep twice
rem and records whether a normal remote button (not Power) wakes it. Writes tv_sleep_check.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_sleep_check.txt
adb.exe connect %IP% >nul
adb.exe -s %IP% get-state >nul 2>&1 || ( echo Box not reachable at %IP%. & pause & exit /b 1 )

echo Reading settings...
> %OUT% echo === settings ===
for %%k in ("system screen_off_timeout" "secure sleep_timeout" "secure attentive_timeout" "global stay_on_while_plugged_in" "secure screensaver_enabled" "global hdmi_control_enabled" "global hdmi_control_auto_device_off_enabled") do (
  for /f "tokens=1,2" %%a in (%%k) do (
    <nul set /p "=%%a %%b = " >> %OUT%
    adb.exe -s %IP% shell settings get %%a %%b >> %OUT%
  )
)
>> %OUT% echo === power ===
adb.exe -s %IP% shell "dumpsys power | grep -i -E 'mWakefulness=|mScreenOffTimeoutSetting|mSleepTimeoutSetting|mAttentiveTimeout|mStayOn|mMaximumScreenOffTimeout|mUserActivityTimeoutOverride|mIsPowered|mDecoupleHalAutoSuspend|mDecoupleHalInteractive'" >> %OUT%
adb.exe -s %IP% shell "dumpsys power | sed -n '/Wake Locks:/,/Suspend Blockers:/p'" >> %OUT%
>> %OUT% echo === deviceidle ===
adb.exe -s %IP% shell "dumpsys deviceidle enabled" >> %OUT%
>> %OUT% echo === wake key policy ===
adb.exe -s %IP% shell "dumpsys window policy | grep -i -E 'wake|shortpress|power'" >> %OUT%
>> %OUT% echo === input devices ===
adb.exe -s %IP% shell "dumpsys input | grep -E '^  [0-9]+: |Classes:|External:|KeyLayoutFile:|KeyCharacterMapFile:|ConfigurationFile:'" >> %OUT%
>> %OUT% echo === remote key layouts ===
adb.exe -s %IP% shell "for f in $(dumpsys input | grep KeyLayoutFile: | sed 's/.*KeyLayoutFile: //' | sort -u); do echo \"--- $f\"; cat $f | grep -v '^#' | grep -v '^ *$'; done" >> %OUT%
>> %OUT% echo === kernel sleep ===
adb.exe -s %IP% shell "su 0 sh -c 'cat /sys/power/state /sys/power/mem_sleep /sys/power/autosleep 2>&1; echo wake_lock: $(cat /sys/power/wake_lock 2>&1); echo suspend_success: $(cat /sys/power/suspend_stats/success 2>/dev/null || grep -m1 success /sys/kernel/debug/suspend_stats)'" >> %OUT%

echo.
echo ===== TEST 1: a normal button =====
echo The box will go to sleep in a moment (screen goes black / no signal).
echo Wait about 30 seconds, then press the DOWN arrow on the remote ONCE.
echo Do NOT press Power. Then come back here.
pause
adb.exe -s %IP% shell "su 0 sh -c 'echo before_sleep_suspend_success: $(cat /sys/power/suspend_stats/success 2>/dev/null || grep -m1 success /sys/kernel/debug/suspend_stats)'" >> %OUT%
adb.exe -s %IP% shell input keyevent KEYCODE_SLEEP
echo Box is going to sleep. Wait 30 s, press DOWN on the remote once, then:
set /p W1=Did the picture come back after DOWN? (y/n):
>> %OUT% echo TEST1 down_woke_it=%W1%
if /i not "%W1%"=="y" ( echo Press POWER on the remote now to wake it, then & pause )
adb.exe connect %IP% >nul
adb.exe -s %IP% shell "dumpsys power | grep -m1 mWakefulness=" >> %OUT%
adb.exe -s %IP% shell "su 0 sh -c 'echo after_test1_suspend_success: $(cat /sys/power/suspend_stats/success 2>/dev/null || grep -m1 success /sys/kernel/debug/suspend_stats)'" >> %OUT%
adb.exe -s %IP% shell "su 0 dmesg | grep -i -E 'PM: suspend|PM: resume|remotectl|wakeup' | tail -20" >> %OUT%
adb.exe -s %IP% shell input keyevent KEYCODE_WAKEUP

echo.
echo ===== TEST 2: Power button =====
echo Now the same with the POWER button: wait 30 s after it sleeps, press POWER once.
pause
adb.exe -s %IP% shell input keyevent KEYCODE_SLEEP
set /p W2=Did the picture come back after POWER? (y/n):
>> %OUT% echo TEST2 power_woke_it=%W2%
if /i not "%W2%"=="y" ( echo Wake it any way you can, unplug and replug if needed, then & pause )
adb.exe connect %IP% >nul
adb.exe -s %IP% shell "dumpsys power | grep -m1 mWakefulness=" >> %OUT%
adb.exe -s %IP% shell input keyevent KEYCODE_WAKEUP

echo.
set /p W3=Is a USB or Bluetooth keyboard/gamepad/remote connected to the box? (type which, or n):
>> %OUT% echo extra_devices=%W3%
echo.
echo Done. Results are in %OUT% - tell Claude.
pause
