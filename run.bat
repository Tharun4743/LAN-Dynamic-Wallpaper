@echo off
setlocal
cd /d "%~dp0"

where powershell.exe >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Windows PowerShell is required to run LAN Dynamic Wallpaper.
    pause
    exit /b 1
)

if not exist "%~dp02-Host-Wallpaper-Start.bat" (
    echo [ERROR] Launcher 2-Host-Wallpaper-Start.bat not found in "%~dp0".
    pause
    exit /b 1
)

call "%~dp02-Host-Wallpaper-Start.bat"
exit /b %errorlevel%