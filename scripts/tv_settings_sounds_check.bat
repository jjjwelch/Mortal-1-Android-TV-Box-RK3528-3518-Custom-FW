@echo off
rem Settings sounds check: installs the launcher build with diagnostic logging, then records what the
rem "Solaros menu sounds" service sees while you use Settings. Writes tv_settings_sounds_check.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_settings_sounds_check.txt
echo Installing the latest launcher build first...
call tv_launcher_install.bat
adb.exe connect %IP% >nul
> %OUT% echo === settings ===
adb.exe -s %IP% shell settings get secure enabled_accessibility_services >> %OUT%
adb.exe -s %IP% shell settings get secure accessibility_enabled >> %OUT%
adb.exe -s %IP% shell settings get system sound_effects_enabled >> %OUT%
>> %OUT% echo === accessibility ===
adb.exe -s %IP% shell "dumpsys accessibility | grep -i -E 'Bound services|enabled services|SettingsSounds|isFiltering|mIsAccessibilityEnabled|Services:|crash' | head -30" >> %OUT%
adb.exe -s %IP% shell logcat -c
echo.
echo Now on the TV:
echo   1. Press HOME once, then open Settings (the gear in the top-right of the home screen).
echo   2. Press DOWN three times, then OK once, then BACK once.
echo   3. Come back here.
pause
>> %OUT% echo === service log ===
adb.exe -s %IP% shell "logcat -d -s M1Sounds:V AccessibilityManagerService:V | tail -80" >> %OUT%
>> %OUT% echo === package ===
adb.exe -s %IP% shell "dumpsys package dev.mortal1.launcher | grep -E 'versionName|codePath'" >> %OUT%
type %OUT%
echo.
echo Done - tell Claude.
pause
