@echo off
rem Updates the box in place to firmware v1.7 (boot video: "Initializing Firmware", "Calibrating System"). Keeps your apps and settings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v17
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u17
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u17.sh /data/local/tmp/u17/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u17/u17.sh > tv_update_v17.txt 2>&1
type tv_update_v17.txt
echo.
echo If it says OK, the box is rebooting - watch the new boot text.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
