@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set SHA=4eb8dd7101896ba595a14b6fc02ce3bace7d63d55adf785a18b0fc6ca2c84fa3
adb.exe connect %IP%
echo Copying patched boot image to the box (64 MB)...
adb.exe -s %IP% push custom_fw\boot_memfix.img /data/local/tmp/boot_new.img
adb.exe -s %IP% push custom_fw\flash_boot.sh /data/local/tmp/flash_boot.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/flash_boot.sh %SHA% > tv_flash_boot.txt 2>&1
type tv_flash_boot.txt
echo.
echo If it says OK above, reboot the box, then run tv_memcheck.bat
pause
