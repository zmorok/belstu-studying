@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" python -m venv .venv
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 exit /b 1
".venv\Scripts\python.exe" -u -X utf8 test_lab07.py %*
set "LAB_EXIT=%ERRORLEVEL%"
pause
exit /b %LAB_EXIT%
