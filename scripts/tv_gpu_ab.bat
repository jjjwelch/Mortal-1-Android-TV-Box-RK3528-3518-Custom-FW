@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push gpu_ab.sh /data/local/tmp/gpu_ab.sh
echo The TV will scroll through Settings and the home screen by itself for about 5 minutes.
echo Please don't touch the remote until this window says Done.
adb.exe -s %IP% shell su 0 sh /data/local/tmp/gpu_ab.sh > tv_gpu_ab.txt 2>&1
echo Done. Results in C:\platform-tools\tv_gpu_ab.txt
pause
