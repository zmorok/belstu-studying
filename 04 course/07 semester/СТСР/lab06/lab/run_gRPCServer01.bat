@echo off
cd /d "%~dp0grpc_asp\gRPCServer01"

start "gRPCServer01 (ASP)" cmd /k dotnet run --no-build --launch-profile http