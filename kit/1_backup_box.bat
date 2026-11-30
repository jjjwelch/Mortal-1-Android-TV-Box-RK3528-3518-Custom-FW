@echo off
rem Step 1 of the Mortal-1 kit: back up YOUR box's original software over the network.
rem Needs: adb.exe (Android platform-tools) in this folder or on PATH, and on the box:
rem   Settings > System > Developer options > Network debugging = ON
setlocal
cd /d "%~dp0"
set ADB=adb
if exist "%~dp0adb.exe" set ADB="%~dp0adb.exe"
set /p IP=Type the box's IP and port shown under Network debugging (example 192.168.0.59:2025): 
%ADB% connect %IP%
%ADB% -s %IP% shell "su 0 id" | findstr /c:"uid=0" >nul || (echo ERROR: no root access on the box - is this the original Mortal T1 software? & pause & exit /b 1)
if not exist stock_backup mkdir stock_backup
echo Backing up... super is about 2.4 GB and takes 10-20 minutes over Wi-Fi. Don't unplug anything.
%ADB% -s %IP% shell "ls -l /dev/block/by-name/; cat /proc/partitions" > stock_backup\partition_layout.txt
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/mmcblk0 bs=512 count=34 2>/dev/null" > stock_backup\gpt_primary.img
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/mmcblk0 bs=512 count=16384 2>/dev/null" > stock_backup\first_8MB_loader.img
echo device sha256: > stock_backup\sha256_device.txt
echo   security...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/security bs=4194304 2>/dev/null" > stock_backup\security.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/security" >> stock_backup\sha256_device.txt
echo   uboot...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/uboot bs=4194304 2>/dev/null" > stock_backup\uboot.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/uboot" >> stock_backup\sha256_device.txt
echo   trust...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/trust bs=4194304 2>/dev/null" > stock_backup\trust.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/trust" >> stock_backup\sha256_device.txt
echo   misc...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/misc bs=4194304 2>/dev/null" > stock_backup\misc.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/misc" >> stock_backup\sha256_device.txt
echo   dtbo...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/dtbo bs=4194304 2>/dev/null" > stock_backup\dtbo.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/dtbo" >> stock_backup\sha256_device.txt
echo   vbmeta...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/vbmeta bs=4194304 2>/dev/null" > stock_backup\vbmeta.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/vbmeta" >> stock_backup\sha256_device.txt
echo   boot...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/boot bs=4194304 2>/dev/null" > stock_backup\boot.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/boot" >> stock_backup\sha256_device.txt
echo   recovery...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/recovery bs=4194304 2>/dev/null" > stock_backup\recovery.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/recovery" >> stock_backup\sha256_device.txt
echo   backup...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/backup bs=4194304 2>/dev/null" > stock_backup\backup.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/backup" >> stock_backup\sha256_device.txt
echo   metadata...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/metadata bs=4194304 2>/dev/null" > stock_backup\metadata.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/metadata" >> stock_backup\sha256_device.txt
echo   baseparameter...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/baseparameter bs=4194304 2>/dev/null" > stock_backup\baseparameter.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/baseparameter" >> stock_backup\sha256_device.txt
echo   super...
%ADB% -s %IP% exec-out "su 0 dd if=/dev/block/by-name/super bs=4194304 2>/dev/null" > stock_backup\super.img
%ADB% -s %IP% shell "su 0 sha256sum /dev/block/by-name/super" >> stock_backup\sha256_device.txt
echo.
echo Backup saved in the stock_backup folder. KEEP IT SAFE and PRIVATE:
echo it contains your box's own keys (security.img) and the original malware.
echo Next: run 2_build_firmware.bat
pause
