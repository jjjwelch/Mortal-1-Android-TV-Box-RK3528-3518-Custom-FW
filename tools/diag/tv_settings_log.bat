@echo off
rem Collects the Settings crash details for the IR remote entry.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\settings_log.sh /data/local/tmp/settings_log.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/settings_log.sh" > tv_settings_log.txt 2>&1
echo Saved tv_settings_log.txt
pause
