@echo off
rem Opens the game in the real Adobe Flash Player (more compatible than the browser). Usage: play-flash.cmd [account]
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0play-flash.ps1" -User %1
