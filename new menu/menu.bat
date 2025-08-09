@echo off
:: Check for admin rights
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
    echo Requesting administrative privileges...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb runAs"
    exit /b
)

:: Run CopyAndNotify.ps1 silently in background
start "" powershell -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0CopyAndNotify.ps1"

:: Set console properties for better appearance
title Menu Interface
color 0F
mode con: cols=80 lines=25

:: (rest of your batch script below, like screenshot script creation, menu, etc.)
...
