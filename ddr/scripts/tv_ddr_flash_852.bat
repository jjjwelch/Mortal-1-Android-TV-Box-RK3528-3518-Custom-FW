@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
echo Writing the 852 MHz DDR setup to the box (first startup copy only)...
adb.exe -s %IP% push custom_fw\ddr\idblock_lp3_852MHz.img /data/local/tmp/idblock.img
adb.exe -s %IP% push custom_fw\ddr\ddr_flash.sh /data/local/tmp/ddr_flash.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/ddr_flash.sh /data/local/tmp/idblock.img ef5015ac62fad012a76996dfd4e43150f5ff6bc2441bceab635ead181683a9bd > tv_ddr_flash.txt 2>&1
type tv_ddr_flash.txt
echo.
echo If it says OK above, restart the box, then run tv_ddr_test_start.bat
pause
