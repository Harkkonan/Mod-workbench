@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Dashboard\Start-WindroseModWorkbenchDashboard.ps1"
endlocal
