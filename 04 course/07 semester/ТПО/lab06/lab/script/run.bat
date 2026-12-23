@echo off
chcp 65001 >nul
cd /d "%~dp0"
".venv\Scripts\python.exe" -u -X utf8 -m pytest -v -s tests %*
set "LAB_EXIT=%ERRORLEVEL%"
echo.
echo Код завершения: %LAB_EXIT%
pause
exit /b %LAB_EXIT%