@echo off
title Zapper 360 MDM - Auto Install
setlocal
set "URL=https://zapper360.advantaltechnologies.com/apk_download/Zapper360MDM.exe"
set "OUT=%TEMP%\Zapper360MDM-Setup.exe"
set "APP=%ProgramFiles%\Advantal\Zapper360\WinMdmLauncher.exe"

echo ================================================
echo   Zapper 360 MDM - download, install, open
echo ================================================
echo.
echo [1/3] Downloading...
curl.exe -L --fail -# -H "ngrok-skip-browser-warning: 1" -o "%OUT%" "%URL%"
if errorlevel 1 powershell -NoProfile -Command "try { Invoke-WebRequest -Uri '%URL%' -Headers @{ 'ngrok-skip-browser-warning' = '1' } -OutFile '%OUT%' -UseBasicParsing; exit 0 } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
  echo.
  echo Download failed. Check the internet connection / the server, then run this again.
  pause
  exit /b 1
)

echo [2/3] Installing silently ^(click Yes on the Windows admin prompt^)...
taskkill /IM WinMdmLauncher.exe /F >nul 2>&1
powershell -NoProfile -Command "try { $p = Start-Process '%OUT%' -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { exit 1 }"
if errorlevel 1 (
  echo.
  echo Install did not finish ^(admin prompt declined or setup failed^). Run this again.
  pause
  exit /b 1
)
del "%OUT%" >nul 2>&1

echo [3/3] Opening Zapper 360...
rem explorer.exe starts it as the normal signed-in user, never elevated
if exist "%APP%" explorer.exe "%APP%"
exit /b 0
