@echo off
setlocal
cd /d "%~dp0.." || exit /b 1
title Bike Rental - HistGradientBoosting - 8002
if not exist "website\.venv\Scripts\python.exe" (
    echo Chua co moi truong Python cua website.
    echo Hay chay scripts\CAI_DAT.cmd truoc khi mo website.
    pause
    exit /b 1
)
"website\.venv\Scripts\python.exe" -B "website\open_website.py"
if errorlevel 1 (
    echo.
    echo Khong mo duoc website. Xem thong bao phia tren.
    pause
)
