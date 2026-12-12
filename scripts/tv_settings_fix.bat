@echo off
rem Brings Settings back: switches off the launcher's Settings entry (IR remote) until it's fixed.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
adb.exe connect %IP%
adb.exe -s %IP% shell "su 0 pm disable dev.mortal1.launcher/.SettingsPartner"
adb.exe -s %IP% shell "su 0 am force-stop com.android.tv.settings"
adb.exe -s %IP% shell "logcat -d -b crash" > tv_settings_crash.txt 2>&1
echo Settings should open again now.
pause
