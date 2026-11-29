@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set SHA=364e0e08e95e144077fc69aec5f3df609cbb913198920ba279a8e6a31bda7cb0
adb.exe connect %IP%
echo Copying patched boot image to the box (64 MB)...
adb.exe -s %IP% push custom_fw\boot_memfix_v2.img /data/local/tmp/boot_new.img
adb.exe -s %IP% push custom_fw\flash_boot.sh /data/local/tmp/flash_boot.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/flash_boot.sh %SHA% > tv_flash_boot.txt 2>&1
type tv_flash_boot.txt
echo.
echo If it says OK above, reboot the box, then run tv_memcheck.bat
pause
