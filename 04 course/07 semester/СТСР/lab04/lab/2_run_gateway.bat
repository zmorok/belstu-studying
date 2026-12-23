@echo off
cd /d "%~dp0ApiGateway"
start "API Gateway" cmd /k dotnet run --no-launch-profile
