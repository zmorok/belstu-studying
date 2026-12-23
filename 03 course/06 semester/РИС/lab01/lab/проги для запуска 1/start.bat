@echo off
cd /d "%~dp0"

start "ServerU" cmd /k ".\ServerU.exe"
start "ClientU 1" cmd /k ".\ClientU.exe"
start "ClientU 2" cmd /k ".\ClientU.exe"