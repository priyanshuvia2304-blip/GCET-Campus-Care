@echo off
title GCET CampusCare Server (Port 8080)
echo Starting GCET CampusCare on http://127.0.0.1:8080 ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1" -Port 8080
pause
