@echo off
rem Checks whether the box's IR receiver hears the other remote.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\ir_probe2.sh /data/local/tmp/ir_probe2.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/ir_probe2.sh" > tv_ir_probe2.txt
echo Saved tv_ir_probe2.txt
pause
