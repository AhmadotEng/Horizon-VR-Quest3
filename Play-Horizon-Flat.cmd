@echo off
setlocal

set "WORKSPACE_ROOT=%~dp0"
set "CLIENT=%WORKSPACE_ROOT%horizon\target\fast\horizon-client.exe"
set "RESOURCES=%WORKSPACE_ROOT%horizon\.local\horizon-client\26.3"
set "GAME_DIR=%WORKSPACE_ROOT%game"
set "HOME_DIR=%WORKSPACE_ROOT%home"

if not exist "%GAME_DIR%" mkdir "%GAME_DIR%" 2>nul
if not exist "%HOME_DIR%" mkdir "%HOME_DIR%" 2>nul

if not exist "%CLIENT%" (
    echo Horizon client was not found:
    echo %CLIENT%
    echo.
    pause
    exit /b 1
)

if not exist "%RESOURCES%" (
    echo Prepared Horizon 26.3 resources were not found:
    echo %RESOURCES%
    echo.
    pause
    exit /b 1
)

set "HORIZON_VR="
start "" /D "%GAME_DIR%" "%CLIENT%" --resources "%RESOURCES%" --game-dir "%GAME_DIR%" --home "%HOME_DIR%" --name AhmadID %*
exit /b 0
