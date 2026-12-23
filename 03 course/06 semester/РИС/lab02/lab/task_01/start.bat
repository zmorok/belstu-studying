@echo off
cd /d "%~dp0"

start "Coordinator" cmd /k ".\coordinator.exe"

timeout /t 2 /nobreak > nul

start "Client A" cmd /k ".\client.exe A"
start "Client B" cmd /k ".\client.exe B"