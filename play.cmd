@echo off
rem Starts the servers if needed, then opens the game site in the browser.
powershell -NoProfile -ExecutionPolicy Bypass -Command "if (-not (Get-NetTCPConnection -State Listen -LocalPort 9300 -ErrorAction SilentlyContinue)) { & '%~dp0start-g92.ps1' }"
if errorlevel 1 pause & exit /b 1
start "" http://127.0.0.1:8888/
