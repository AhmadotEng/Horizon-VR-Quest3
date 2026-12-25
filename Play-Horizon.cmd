@echo off
setlocal

set "WORKSPACE_ROOT=%~dp0"
set "CLIENT=%WORKSPACE_ROOT%horizon-vr\horizon-client.exe"
set "OPENXR_DLL=%WORKSPACE_ROOT%horizon-vr\openxr_loader.dll"
set "RESOURCES=%WORKSPACE_ROOT%horizon\.local\horizon-client\26.3"
set "GAME_DIR=%WORKSPACE_ROOT%game"
set "HOME_DIR=%WORKSPACE_ROOT%home"
set "VDXR_JSON=C:\Program Files\Virtual Desktop Streamer\OpenXR\virtualdesktop-openxr.json"

if not exist "%GAME_DIR%" mkdir "%GAME_DIR%" 2>nul
if not exist "%HOME_DIR%" mkdir "%HOME_DIR%" 2>nul

if not exist "%CLIENT%" (
    echo Horizon VR client was not found:
    echo %CLIENT%
    echo.
    pause
    exit /b 1
)

if not exist "%OPENXR_DLL%" (
    echo OpenXR loader DLL was not found beside Horizon VR client:
    echo %OPENXR_DLL%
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

if not exist "%VDXR_JSON%" (
    echo Virtual Desktop OpenXR runtime manifest was not found:
    echo %VDXR_JSON%
    echo Make sure Virtual Desktop Streamer is installed and VDXR is enabled.
    echo.
    pause
    exit /b 1
)

rem Force Virtual Desktop OpenXR directly (never falls back to SteamVR)
if not defined XR_RUNTIME_JSON set "XR_RUNTIME_JSON=%VDXR_JSON%"
if not defined HORIZON_VR set "HORIZON_VR=1"

start "" /D "%GAME_DIR%" "%CLIENT%" --resources "%RESOURCES%" --game-dir "%GAME_DIR%" --home "%HOME_DIR%" --name AhmadID %*
exit /b 0
