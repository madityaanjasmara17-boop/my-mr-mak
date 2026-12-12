@echo off
title AdFree Browser
cd /d "%~dp0"
if not exist node_modules (
  echo Memasang dependensi pertama kali...
  call npm install || (echo Gagal npm install & pause & exit /b 1)
)
start "" "%~dp0node_modules\electron\dist\electron.exe" "%~dp0."
