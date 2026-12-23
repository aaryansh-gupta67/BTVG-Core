@echo off
setlocal
if /I "%~1"=="rq" if /I "%~2"=="install-tools" (
    start "BTVG:Core PowerShell Installer" powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0bc.ps1" %*
    exit /b 0
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0bc.ps1" %*
exit /b %ERRORLEVEL%
