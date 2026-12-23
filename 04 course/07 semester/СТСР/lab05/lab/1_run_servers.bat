@echo off
cd /d "%~dp0TDWA05-01"

start "Server X" cmd /k dotnet run --no-build --no-launch-profile -- --Nick X --Port 5101 --Delay 1000
start "Server Y" cmd /k dotnet run --no-build --no-launch-profile -- --Nick Y --Port 5102 --Delay 2000
start "Server Z" cmd /k dotnet run --no-build --no-launch-profile -- --Nick Z --Port 5103 --Delay 3000