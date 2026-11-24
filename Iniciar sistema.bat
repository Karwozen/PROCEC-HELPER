@echo off
title Central de Ajuda - servidor local
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\sistema-local.ps1" -Acao Iniciar %*
if errorlevel 1 pause
