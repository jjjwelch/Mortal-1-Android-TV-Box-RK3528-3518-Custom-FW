@echo off
rem IR probe: records what the box's IR receiver sees from another remote. Changes nothing
rem permanently. Writes tv_ir_probe.txt.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP% >nul
adb.exe -s %IP% push ir_probe.sh /data/local/tmp/ir_probe.sh >nul
echo When you press a key, the box listens for 30 seconds. During that time, pointing at the box:
echo   1. On your OTHER remote, press OK, then UP, then 1, then MENU (a second apart).
echo   2. On the box's OWN remote, press OK once.
echo Your box may react to some presses; that's part of what this records.
pause
adb.exe -s %IP% shell su 0 sh /data/local/tmp/ir_probe.sh > tv_ir_probe.txt 2>&1
type tv_ir_probe.txt
echo.
echo Done - tell Claude.
pause
