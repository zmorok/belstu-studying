@echo off
cd /d "%~dp0"

start "NTP-Server" cmd /k ".\NTP.exe"
start "NTP-Client" cmd /k ".\NTP_Client.exe"