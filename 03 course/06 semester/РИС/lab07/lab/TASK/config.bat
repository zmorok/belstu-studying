@echo off
start "Server 1" ServerU.exe 192.168.56.2
start "Server 2" ServerU.exe 192.168.56.3
start "Server 3" ServerU.exe 192.168.56.4

start "Agent" ServerU_Agent.exe 192.168.56.1

echo Cluster and Agent started.
pause