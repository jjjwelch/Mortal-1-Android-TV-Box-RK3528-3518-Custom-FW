@echo off
rem Updates the box in place to firmware v1.3 (Starport boot logo + boot video). Keeps your apps and settings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v13
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u13
adb.exe -s %IP% push %U%\boot.img %U%\super_blocks.bin %U%\super_runs.txt %U%\u13.sh /data/local/tmp/u13/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u13/u13.sh > tv_update_v13.txt 2>&1
type tv_update_v13.txt
echo.
echo If it says OK, the box is rebooting into the new boot screen.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
