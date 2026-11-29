@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% push custom_fw\ddr\memtester /data/local/tmp/memtester
adb.exe -s %IP% push custom_fw\ddr\ddr_test.sh /data/local/tmp/ddr_test.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/ddr_test.sh start > tv_ddr_test_start.txt 2>&1
type tv_ddr_test_start.txt
pause
