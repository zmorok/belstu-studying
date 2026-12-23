@echo off
cd /d "%~dp0"

start "TCP_SERVER_CPP" cmd /k ".\ServerT.exe"

timeout /t 2 /nobreak > nul

start "CLIENT NODEJS1" cmd /k "node .\13-02.js"

timeout /t 1 /nobreak > nul

start "CLIENT NODEJS2" cmd /k "node .\13-02.js"