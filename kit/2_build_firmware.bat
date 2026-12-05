@echo off
rem Step 2 of the Mortal-1 kit: build the custom firmware from YOUR backup. Needs Python 3.
setlocal
cd /d "%~dp0"
set PY=
where py >nul 2>nul && set PY=py -3
if not defined PY where python >nul 2>nul && set PY=python
if not defined PY (
  echo Python 3 is not installed. Get it from python.org ^(tick "Add python.exe to PATH"^), then run this again.
  pause & exit /b 1
)
%PY% build_firmware.py stock_backup MortalT1_CustomFW_v1.14
pause
