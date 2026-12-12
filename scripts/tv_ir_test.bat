@echo off
rem Live test of Settings > IR remote: installs the latest launcher and starts the IR helper
rem (it runs until the box restarts; the firmware update will start it automatically).
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
call tv_launcher_install.bat
adb.exe -s %IP% shell "su 0 pm enable dev.mortal1.launcher/.SettingsPartner"
adb.exe -s %IP% push ir_test\m1irmapd /data/local/tmp/m1irmapd.new
adb.exe -s %IP% push ir_test\ir_test.sh /data/local/tmp/ir_test.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/ir_test.sh" > tv_ir_test.txt 2>&1
type tv_ir_test.txt
echo.
echo Now open Settings on the TV and choose "IR remote" (under Remotes ^& Accessories).
pause
