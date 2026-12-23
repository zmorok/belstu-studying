@echo off
cd /d "%~dp0"

start "SERVER 13-03" cmd /k "node .\13-03.js"

timeout /t 2 /nobreak > nul

start "CLIENT A" cmd /k "node .\13-04.js"
start "CLIENT B" cmd /k "node .\13-04.js"