@echo off
rem Updates the box in place to firmware v1.17 (Guide button, IR list, banner fixes).
rem Keeps your apps, settings and button mappings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v117
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u117
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u117.sh %U%\Mortal1-Launcher.apk /data/local/tmp/u117/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u117/u117.sh > tv_update_v117.txt 2>&1
type tv_update_v117.txt
echo.
echo If it says OK, the box is rebooting. When it's back up, run tv_v117_check.bat.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
