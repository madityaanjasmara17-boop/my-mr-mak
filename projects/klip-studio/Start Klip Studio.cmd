@echo off
title Klip Studio
cd /d "%~dp0"
if not exist node_modules (
  echo Memasang dependensi pertama kali...
  call npm install || (echo Gagal npm install & pause & exit /b 1)
)
rem Server sudah jalan? langsung buka browser saja.
powershell -NoProfile -Command "try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 1 http://127.0.0.1:5177/api/config) | Out-Null; exit 0 } catch { exit 1 }"
if %errorlevel%==0 (
  start "" http://127.0.0.1:5177
  exit /b 0
)
start "" cmd /c "timeout /t 2 >nul & start http://127.0.0.1:5177"
echo Klip Studio berjalan di http://127.0.0.1:5177  (tutup jendela ini untuk mematikan)
node server\index.mjs
