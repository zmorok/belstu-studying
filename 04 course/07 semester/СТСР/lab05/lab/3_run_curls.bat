@echo off
setlocal
set "URL=http://localhost:5100/lb"
:loop
for %%M in (GET POST PUT DELETE) do (
    echo.
    echo %%M %URL%
    curl.exe -sS --max-time 20 -H "Cookie: GatewayNode=client1" -X %%M "%URL%"
    echo.
    powershell.exe -NoProfile -Command "Start-Sleep -Seconds 1"
)
goto loop
