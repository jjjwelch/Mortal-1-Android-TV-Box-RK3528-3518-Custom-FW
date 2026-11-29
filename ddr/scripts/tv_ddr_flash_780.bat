@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
echo Writing the 780 MHz DDR setup to the box (first startup copy only)...
adb.exe -s %IP% push custom_fw\ddr\idblock_lp3_780MHz.img /data/local/tmp/idblock.img
adb.exe -s %IP% push custom_fw\ddr\ddr_flash.sh /data/local/tmp/ddr_flash.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/ddr_flash.sh /data/local/tmp/idblock.img fb86da10d8fbee8729fe774b14d35f0cebd7625039364ff75bc1900cbaaa8d21 > tv_ddr_flash.txt 2>&1
type tv_ddr_flash.txt
echo.
echo If it says OK above, restart the box, then run tv_ddr_test_start.bat
pause
