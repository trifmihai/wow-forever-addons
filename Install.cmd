@echo off
title Install WoW Forever add-ons
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\installer.ps1" -Action Install %*
echo.
pause
