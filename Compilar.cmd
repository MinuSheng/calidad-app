@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Compilar.ps1" %*
if errorlevel 1 echo No se genero una nueva copia verificada.
pause
