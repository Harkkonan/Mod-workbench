@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Dashboard\Start-DashboardMobileLAN.ps1"
endlocal
