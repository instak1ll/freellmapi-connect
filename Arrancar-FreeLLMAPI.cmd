@echo off
rem FreeLLMAPI Connect - instalador y conector universal (es / ru / en)
chcp 65001 >nul
setlocal
title FreeLLMAPI Connect

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0FreeLLMAPI-Connect.ps1"
if errorlevel 1 (
  echo.
  echo [ERROR] Revisa el mensaje de arriba.
  pause
)
endlocal