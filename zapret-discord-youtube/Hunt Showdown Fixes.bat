@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

:: Проверка прав администратора
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Запрос прав администратора...
    powershell -Command "Start-Process -Verb RunAs -FilePath '%~f0'"
    exit /b
)

:: Переход в папку скрипта
cd /d "%~dp0"

:: Запуск PowerShell-сценария с обходом политик выполнения
powershell -ExecutionPolicy Bypass -File "fixing_hunt.ps1"
pause