@echo off
cd /d "%~dp0TDWA04-01"

start "Server X" cmd /k dotnet run --no-build --no-launch-profile -- --Nick X --Port 5001
start "Server Y" cmd /k dotnet run --no-build --no-launch-profile -- --Nick Y --Port 5002
start "Server Z" cmd /k dotnet run --no-build --no-launch-profile -- --Nick Z --Port 5003
