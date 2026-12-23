@echo off
cd /d "%~dp0grpc_asp\gRPCClient01"

start "gRPCClient01 (ASP)" cmd /k dotnet run --no-build --launch-profile http