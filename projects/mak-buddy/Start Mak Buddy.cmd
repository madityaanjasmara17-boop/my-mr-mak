@echo off
rem Starts Mak Buddy without a console window staying open.
cd /d "%~dp0"
if not exist "node_modules\electron\dist\electron.exe" (
  echo Installing Mak Buddy for the first time...
  call npm install
)
start "" "node_modules\electron\dist\electron.exe" .
