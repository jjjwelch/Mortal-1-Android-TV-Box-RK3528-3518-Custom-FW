@echo off
rem Checks the box after the v1.15 update.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\v115_check.sh /data/local/tmp/v115_check.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/v115_check.sh" > tv_v115_check.txt 2>&1
type tv_v115_check.txt
pause
