@echo off
rem Reads checksums of the box's system partition so the v1.15 update can be made for it exactly.
rem Changes nothing. Takes about 3 minutes.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push ir_test\superhash.sh /data/local/tmp/superhash.sh
echo Reading the box (about 3 minutes)...
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/superhash.sh" > tv_v115_prep.txt
findstr /c:"end" tv_v115_prep.txt >nul && echo Done - saved tv_v115_prep.txt || echo Something went wrong - see tv_v115_prep.txt
pause
