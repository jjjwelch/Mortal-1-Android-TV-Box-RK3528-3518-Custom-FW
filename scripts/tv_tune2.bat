@echo off
cd /d C:\platform-tools
set IP=192.168.0.61:2025
adb.exe connect %IP%
adb.exe -s %IP% push tune2.sh /data/local/tmp/tune2.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/tune2.sh > tv_tune2.txt 2>&1
echo Done. Results in C:\platform-tools\tv_tune2.txt
pause
