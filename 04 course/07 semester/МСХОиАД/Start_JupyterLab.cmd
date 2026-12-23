@echo off
setlocal
cd /d "%~dp0"
set "PYTHONDONTWRITEBYTECODE=1"

if not exist "%~dp0.venv\Scripts\python.exe" (
    where python >nul 2>nul
    if errorlevel 1 (
        echo Python was not found in PATH. Install Python 3.10+ and try again.
        pause
        exit /b 1
    )
    echo Creating virtual environment in .venv...
    python -m venv "%~dp0.venv"
    if errorlevel 1 (
        echo Failed to create .venv.
        pause
        exit /b 1
    )
    echo Installing dependencies from requirements.txt...
    "%~dp0.venv\Scripts\python.exe" -m pip install -r "%~dp0requirements.txt"
    if errorlevel 1 (
        echo Failed to install dependencies.
        pause
        exit /b 1
    )
)

"%~dp0.venv\Scripts\python.exe" "%~dp0start_jupyter.py" %*
if errorlevel 1 pause
