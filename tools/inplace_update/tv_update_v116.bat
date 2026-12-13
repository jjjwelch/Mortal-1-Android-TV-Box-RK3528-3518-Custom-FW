@echo off
rem Updates the box in place to firmware v1.16 (newest launcher built in).
rem Keeps your apps, settings and button mappings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set U=custom_fw\update_v116
adb.exe connect %IP%
adb.exe -s %IP% shell mkdir -p /data/local/tmp/u116
adb.exe -s %IP% push %U%\super_blocks.bin %U%\super_runs.txt %U%\u116.sh %U%\Mortal1-Launcher.apk /data/local/tmp/u116/ || goto :fail
adb.exe -s %IP% shell su 0 sh /data/local/tmp/u116/u116.sh > tv_update_v116.txt 2>&1
type tv_update_v116.txt
echo.
echo If it says OK, the box is rebooting. When it's back up, check the IR remote and Settings.
pause
exit /b 0
:fail
echo Push failed - nothing was changed.
pause
exit /b 1
