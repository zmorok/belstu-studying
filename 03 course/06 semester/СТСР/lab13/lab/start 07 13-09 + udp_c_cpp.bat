@echo off
cd /d "%~dp0"

start "SERVER NODEJS" cmd /k "node .\13-09.js"

timeout /t 2 /nobreak > nul

start "UDP_CLIENT_CPP" cmd /k ".\ClientU.exe"