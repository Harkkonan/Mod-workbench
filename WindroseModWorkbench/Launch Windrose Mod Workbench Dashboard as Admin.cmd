@echo off
setlocal

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

title Windrose Mod Workbench Dashboard Admin
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Dashboard\Start-DashboardForeground.ps1" -Port 8789
exit /b %errorlevel%
