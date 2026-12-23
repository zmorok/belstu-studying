@echo off
cd /d "%~dp0"

start "SERVER NODEJS" cmd /k "node .\13-01.js"

timeout /t 2 /nobreak > nul

start "TCP_CLIENT_CPP" cmd /k ".\ClientT.exe"