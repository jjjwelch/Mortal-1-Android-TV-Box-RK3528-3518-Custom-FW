@echo off
rem Switches the IR remote Settings entry off again and checks which Settings layout the box uses.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\flavor.sh /data/local/tmp/flavor.sh
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/flavor.sh" > tv_settings_flavor.txt 2>&1
type tv_settings_flavor.txt
pause
