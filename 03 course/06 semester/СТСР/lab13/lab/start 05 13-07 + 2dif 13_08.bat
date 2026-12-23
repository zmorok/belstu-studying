@echo off
chcp 65001 > nul
cd /d "%~dp0"

start "SERVER 13-07" cmd /k "node .\13-07.js"

timeout /t 2 /nobreak > nul

start "CLIENT 40000" cmd /k "node .\13-08.js 40000"
start "CLIENT 50000" cmd /k "node .\13-08.js 50000"