@echo off
setlocal
powershell.exe -NoProfile -STA -File "%~dp0ExamPrintManager_Proto2.ps1"
if errorlevel 1 (
    echo.
    echo The application could not run. Check the message above.
    pause
)
