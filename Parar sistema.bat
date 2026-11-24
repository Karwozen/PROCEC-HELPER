@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sistema-local.ps1" -Acao Parar
if errorlevel 1 pause
