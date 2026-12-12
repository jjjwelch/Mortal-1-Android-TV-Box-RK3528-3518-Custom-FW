@echo off
rem Restarts the IR remote helper (updated build) and checks it hears both remotes.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\m1irmapd /data/local/tmp/m1irmapd.new
adb.exe -s %IP% push ir_test\ir_test.sh /data/local/tmp/ir_test.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/ir_test.sh" > tv_ir_test.txt
type tv_ir_test.txt
pause
