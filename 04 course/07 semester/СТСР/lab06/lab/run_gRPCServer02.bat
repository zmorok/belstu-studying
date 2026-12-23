@echo off
cd /d "%~dp0grpc_node\gRPCServer02"

start "gRPCServer02 (Node)" cmd /k node server.js