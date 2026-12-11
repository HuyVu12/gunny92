@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Process flashplayer, websockify, Road.Service, Fighting.Service, Center.Service, iisexpress -ErrorAction SilentlyContinue | Stop-Process -Force; docker stop g92-sql | Out-Null; Write-Host Stopped."
