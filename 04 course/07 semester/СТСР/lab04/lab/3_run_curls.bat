@echo off
set "INTERVAL_MS=1000"
set "URL=http://localhost:5000/api"

:loop
for %%M in (GET POST PUT DELETE) do (
    echo.
    echo %%M %URL%
    curl.exe -sS --max-time 5 -X %%M "%URL%"
    echo.
    powershell.exe -NoProfile -Command "Start-Sleep -Milliseconds %INTERVAL_MS%"
)
goto loop
