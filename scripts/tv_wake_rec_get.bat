@echo off
rem Fetches the wake recordings.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/wake_rec_get.sh" > tv_wake_rec.txt 2>&1
findstr /b /c:"recorder" /c:"====" /c:"###" tv_wake_rec.txt
echo Saved tv_wake_rec.txt
pause
