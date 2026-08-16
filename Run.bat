@echo off
title Big Ballers - Safe Patcher (Stays Open)
setlocal enabledelayedexpansion

echo ================================================
echo  Big Ballers - Safe Patcher (Stays Open)
echo ================================================
echo.
echo Press any key to begin (the window will stay open)...
pause >nul

cd /d "%~dp0"
echo [*] Working directory: %cd%

:: 1. Check files
if not exist original.apk (
    echo [!] ERROR: original.apk not found!
    echo     Please place original.apk in this folder.
    echo Press any key to close this window.
    pause >nul
    exit
) else echo [+] original.apk found.

if not exist _latest_menu.js (
    echo [!] ERROR: _latest_menu.js not found!
    echo     Please place _latest_menu.js in this folder.
    echo Press any key to close this window.
    pause >nul
    exit
) else echo [+] _latest_menu.js found.

:: 2. Config
if not exist gadget_config.json (
    echo [*] Creating gadget_config.json...
    (
    echo {
    echo   "interaction": {
    echo     "type": "listen",
    echo     "address": "0.0.0.0",
    echo     "port": 27042
    echo   },
    echo   "reconnect_interval": 1,
    echo   "auto_allow": true
    echo }
    ) > gadget_config.json
    echo [+] Created gadget_config.json
) else echo [+] gadget_config.json exists.

:: 3. Python
echo [*] Checking Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo [!] Python not found! Please install from python.org.
    echo Press any key to close this window.
    pause >nul
    exit
) else echo [+] Python found.

:: 4. Objection
echo [*] Checking Objection...
python -m objection --version >nul 2>&1
if errorlevel 1 (
    echo [*] Installing Objection...
    pip install objection
    if errorlevel 1 (
        echo [!] Failed to install Objection!
        echo Press any key to close this window.
        pause >nul
        exit
    )
) else echo [+] Objection found.

:: 5. Java (Critical!)
echo [*] Checking Java...
java -version >nul 2>&1
if errorlevel 1 (
    echo [!] Java is NOT installed! Patching WILL FAIL!
    echo     Please download and install Java JDK (8 or 11).
    echo Press any key to close this window.
    pause >nul
    exit
) else echo [+] Java found.

:: 6. Patching
echo.
echo [*] Attempting to patch...
python -m objection patchapk --source original.apk --gadget-version 17.12.0 --gadget-config gadget_config.json --script-source _latest_menu.js

if errorlevel 1 (
    echo.
    echo [*] Fallback patch attempt (without --gadget-version)...
    python -m objection patchapk --source original.apk --gadget-config gadget_config.json --script-source _latest_menu.js
    if errorlevel 1 (
        echo [!] PATCHING FAILED! This is usually a Java or APK issue.
        echo     Check that original.apk is a valid Android APK and Java is installed.
        echo Press any key to close this window.
        pause >nul
        exit
    )
)

:: 7. Find patched APK
set "PATCHED="
for %%f in (*patched*.apk) do set "PATCHED=%%f"
if not defined PATCHED (
    echo [!] Patched APK not found in this folder!
    echo     The patching process may have failed or the output filename changed.
    echo Press any key to close this window.
    pause >nul
    exit
)
echo [+] Patched APK created: %PATCHED%

:: 8. ADB
echo.
echo ================================================
echo  ADB INSTALL
echo ================================================
set /p adb_connect="Connect to 170.20.2.117 via ADB TCP/IP? (y/n): "
if /i "%adb_connect%"=="y" (
    echo [*] Connecting...
    adb connect 170.20.2.117:5555
    echo.
)

echo [*] Uninstalling old game...
adb uninstall com.dogelabs.bigballersbasketball

echo [*] Installing %PATCHED%...
adb install %PATCHED%
if errorlevel 1 (
    echo [!] ADB installation failed! Check phone connection.
    echo Press any key to close this window.
    pause >nul
    exit
)

echo.
echo ================================================
echo  SUCCESS! Mod installed.
echo ================================================
echo.
echo Press any key to close this window.
pause
