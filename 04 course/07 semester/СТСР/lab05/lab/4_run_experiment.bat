@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_experiment.ps1"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
