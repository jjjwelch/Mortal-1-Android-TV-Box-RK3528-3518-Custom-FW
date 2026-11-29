@echo off
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set SHA=fa15e4c769324a095017e26bda544b79a1131b84f8be25d83a20a10a99b846bc
adb.exe connect %IP%
echo Copying patched boot image to the box (64 MB)...
adb.exe -s %IP% push custom_fw\boot_memfix_v3.img /data/local/tmp/boot_new.img
adb.exe -s %IP% push custom_fw\flash_boot.sh /data/local/tmp/flash_boot.sh
adb.exe -s %IP% shell su 0 sh /data/local/tmp/flash_boot.sh %SHA% > tv_flash_boot.txt 2>&1
type tv_flash_boot.txt
echo.
echo If it says OK above, reboot the box, then run tv_memcheck.bat
pause
