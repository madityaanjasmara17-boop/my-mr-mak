@echo off
title Nusa Food - Web Launcher
cd /d "%~dp0"

echo =======================================================
echo          NUSA FOOD - KULINER NUSANTARA WEB
echo =======================================================
echo.

:: Periksa apakah build web sudah tersedia
if not exist "app\build\web\index.html" (
    echo [INFO] Build web belum ditemukan. Membangun aplikasi web dengan Flutter...
    echo Harap tunggu sebentar...
    cd app
    call flutter build web --release
    cd ..
    echo.
)

echo [INFO] Menjalankan server web Nusa Food...
echo [INFO] Browser akan otomatis terbuka ke: http://localhost:8085/
echo.
echo Biarkan jendela ini tetap terbuka saat menggunakan aplikasi.
echo Tekan Ctrl+C atau tutup jendela ini untuk menghentikan server.
echo =======================================================
echo.

node serve.mjs
if %ERRORLEVEL% neq 0 (
    echo.
    echo [PERINGATAN] Gagal menjalankan node serve.mjs.
    echo Mencoba membuka index.html langsung di browser...
    start "" "app\build\web\index.html"
)
pause
