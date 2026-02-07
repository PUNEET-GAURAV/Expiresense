@echo off
echo ========================================
echo Flutter Android SDK Setup Script
echo ========================================
echo.

echo Step 1: Setting Android SDK environment variables...
setx ANDROID_HOME "%LOCALAPPDATA%\Android\Sdk"
setx PATH "%PATH%;%LOCALAPPDATA%\Android\Sdk\platform-tools;%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin"

echo.
echo Step 2: Waiting for environment to update...
timeout /t 3 /nobreak >nul

echo.
echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo IMPORTANT: Close this window and open a NEW Command Prompt
echo Then run these commands:
echo.
echo   1. flutter doctor --android-licenses
echo   2. cd C:\expscanner
echo   3. flutter pub get
echo.
pause
