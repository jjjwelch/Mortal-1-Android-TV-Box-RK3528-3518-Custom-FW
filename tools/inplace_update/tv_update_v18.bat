@echo off
rem Updates the box in place to firmware v1.8: volume fixed at maximum (the TV controls loudness),
rem volume keys/panel disabled, notifications silenced and hidden. Keeps your apps and settings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v18
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u18
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u18.sh /data/local/tmp/u18/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u18/u18.sh > tv_update_v18.txt 2>&1
type tv_update_v18.txt
echo.
echo If it says OK, the box is rebooting. Turn your TV volume down first - the box will now send full volume.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
