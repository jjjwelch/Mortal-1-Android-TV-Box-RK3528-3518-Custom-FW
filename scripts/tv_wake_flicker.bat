@echo off
rem Finds out why the picture flickers after sleep: three sleep/wake cycles, about 30 seconds each.
rem Changes nothing permanently; the sleep service is paused during each cycle and restarted after it.
cd /d C:\platform-tools
set IP=192.168.0.62:2025
set OUT=tv_wake_flicker.txt
adb.exe connect %IP%
adb.exe -s %IP% push wake_flicker.sh /data/local/tmp/wake_flicker.sh
if errorlevel 1 goto :fail
> %OUT% echo wake flicker test
echo.
echo Put the TV on the launcher's home screen, then watch the TV.
echo In each test the picture goes off for 12 seconds and comes back. Count the flickers.
for %%T in (1 2 3) do call :one %%T
echo.
echo Done - saved %OUT%
pause
exit /b 0
:one
echo.
echo TEST %1 of 3
pause
adb.exe -s %IP% shell "su 0 sh /data/local/tmp/wake_flicker.sh %1" >> %OUT% 2>&1
set N=
set /p N=How many times did the picture flicker or cut out after it came back? 
>> %OUT% echo ANSWER test %1: %N%
exit /b 0
:fail
echo Could not reach the box.
pause
exit /b 1
