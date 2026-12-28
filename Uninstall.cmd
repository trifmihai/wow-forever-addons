@echo off
title Uninstall WoW Forever add-ons
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\installer.ps1" -Action Uninstall %*
echo.
pause
