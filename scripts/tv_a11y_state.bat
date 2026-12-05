@echo off
rem Records the launcher's state while Settings is open (for the Settings sounds). Changes nothing.
rem Writes tv_a11y_state.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP% >nul
adb.exe -s %IP% push a11y_state.sh /data/local/tmp/a11y_state.sh >nul
adb.exe -s %IP% shell logcat -c
echo On the TV: open Settings, press DOWN three times, and LEAVE Settings open.
echo Then come back here.
pause
adb.exe -s %IP% shell su 0 sh /data/local/tmp/a11y_state.sh > tv_a11y_state.txt 2>&1
type tv_a11y_state.txt
echo.
echo Done - you can close Settings now. Tell Claude.
pause
