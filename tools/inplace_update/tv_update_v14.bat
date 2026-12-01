@echo off
rem Updates the box in place to firmware v1.4 (Settings theme). Keeps your apps and settings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v14
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u14
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u14.sh /data/local/tmp/u14/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u14/u14.sh > tv_update_v14.txt 2>&1
type tv_update_v14.txt
echo.
echo If it says OK, the box is rebooting. Then open Settings to see the theme.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
