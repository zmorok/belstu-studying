@echo off
cd /d "%~dp0"

start "UDP_SERVER_CPP" cmd /k ".\ServerU.exe"

timeout /t 2 /nobreak > nul

start "CLIENT NODEJS" cmd /k "node .\13-10.js"