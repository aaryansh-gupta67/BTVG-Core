@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0bc.ps1" %*
exit /b %ERRORLEVEL%
