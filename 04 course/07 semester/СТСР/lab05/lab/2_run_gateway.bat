@echo off
setlocal
chcp 65001 >nul
set "MODE=%~1"
if defined MODE goto validate

echo 1 – Round Robin
echo 2 – Sticky Sessions
echo 3 – Собственный 50/30/20
choice /c 123 /n /m "Номер: "
set "SELECTION=%ERRORLEVEL%"

if "%SELECTION%"=="1" set "MODE=roundrobin"
if "%SELECTION%"=="2" set "MODE=sticky"
if "%SELECTION%"=="3" set "MODE=weighted"
if not defined MODE exit /b 1

:validate
if /i "%MODE%"=="roundrobin" goto launch
if /i "%MODE%"=="sticky" goto launch
if /i "%MODE%"=="weighted" goto launch
echo Неизвестный режим: %MODE%
pause
exit /b 1

:launch
echo Режим: %MODE%
cd /d "%~dp0ApiGateway"
dotnet build --nologo
if errorlevel 1 (
    pause
    exit /b 1
)
start "API Gateway [%MODE%]" cmd /k dotnet run --no-build --no-launch-profile -- --mode "%MODE%"
