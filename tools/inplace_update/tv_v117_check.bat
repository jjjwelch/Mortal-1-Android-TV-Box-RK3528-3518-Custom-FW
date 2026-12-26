@echo off
rem Checks the box after the v1.17 update.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push custom_fw\update_v117\v117_check.sh /data/local/tmp/v117_check.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/v117_check.sh" > tv_v117_check.txt 2>&1
type tv_v117_check.txt
pause
