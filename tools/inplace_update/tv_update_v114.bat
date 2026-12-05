@echo off
rem Updates the box in place to firmware v1.14 (Settings sounds stay on).
rem Keeps your apps and settings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v114
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u114
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u114.sh %U%\Mortal1-Launcher.apk /data/local/tmp/u114/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u114/u114.sh > tv_update_v114.txt 2>&1
type tv_update_v114.txt
echo.
echo If it says OK, the box is rebooting. When it's back up, run tv_sleep_verify.bat.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
