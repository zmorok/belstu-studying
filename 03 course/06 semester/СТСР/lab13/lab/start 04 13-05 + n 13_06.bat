@echo off
chcp 65001 > nul
cd /d "%~dp0"

set /p N=Введите количество клиентов: 

if "%N%"=="" (
    echo Ошибка: количество клиентов не введено.
    pause
    exit /b
)

echo %N%| findstr /r "^[1-9][0-9]*$" > nul
if errorlevel 1 (
    echo Ошибка: нужно ввести целое положительное число.
    pause
    exit /b
)

start "SERVER 13-05" cmd /k "node .\13-05.js"

timeout /t 2 /nobreak > nul

for /l %%i in (1,1,%N%) do (
    start "CLIENT %%i" cmd /k "node .\13-06.js"
)

echo Запущено клиентов: %N%
pause