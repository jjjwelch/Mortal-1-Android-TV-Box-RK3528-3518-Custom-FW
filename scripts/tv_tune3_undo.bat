@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push tune3_undo.sh /data/local/tmp/tune3_undo.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/tune3_undo.sh > tv_tune3_undo.txt 2>&1
echo Done. Results in C:\platform-tools\tv_tune3_undo.txt
pause
