@echo off
cd /d "%~dp0"

start "Coordinator" cmd /k ".\coordinator.exe"

timeout /t 2 /nobreak > nul

start "DFS Writer A" cmd /k ".\dfs_writer.exe A"
start "DFS Writer B" cmd /k ".\dfs_writer.exe B"


timeout /t 22 /nobreak > nul

start "DFS Reader" cmd /k ".\dfs_reader.exe"