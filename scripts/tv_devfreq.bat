@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push devfreq_check.sh /data/local/tmp/devfreq_check.sh
echo The TV screen will move around by itself for about 30 seconds - that's the test.
adb.exe -s %IP% shell su 0 sh /data/local/tmp/devfreq_check.sh > tv_devfreq.txt 2>&1
echo Done. Results in C:\platform-tools\tv_devfreq.txt
pause
