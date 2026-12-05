@echo off
rem Accessibility probe for the launcher's Settings sounds service. Changes nothing else.
rem Writes tv_a11y_probe.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP% >nul
adb.exe -s %IP% push a11y_probe.sh /data/local/tmp/a11y_probe.sh >nul
adb.exe -s %IP% shell su 0 sh /data/local/tmp/a11y_probe.sh > tv_a11y_probe.txt 2>&1
type tv_a11y_probe.txt
echo.
echo Done - tell Claude.
pause
