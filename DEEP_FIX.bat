@echo off
:: Force the script to run from the directory where it is located
cd /d "%~dp0"

echo ========================================
echo 🚀 ExpiryGuard - Power Path Fixer
echo ========================================
echo.

echo Verification: Checking if we are in the right folder...
if not exist pubspec.yaml (
    echo ❌ ERROR: Could not find pubspec.yaml!
    echo Current folder is: %CD%
    echo Please make sure this file is exactly inside C:\expscanner
    pause
    exit
)
echo ✅ Folder verified.

echo.
echo Step 1: Force killing all background processes...
taskkill /F /IM dart.exe /T 2>nul
taskkill /F /IM java.exe /T 2>nul
taskkill /F /IM adb.exe /T 2>nul
echo Done.

echo.
echo Step 2: Wiping build and cache (Path Fix)...
if exist build rd /s /q build
if exist .dart_tool rd /s /q .dart_tool
if exist .flutter-plugins del /f /q .flutter-plugins
if exist .flutter-plugins-dependencies del /f /q .flutter-plugins-dependencies

echo Cleaning Android hidden folders...
cd android
if exist .gradle rd /s /q .gradle
if exist build rd /s /q build
if exist app\build rd /s /q app\build
cd ..

echo.
echo Step 3: Refreshing Project...
call C:\FlutterSDK\flutter\bin\flutter.bat clean
call C:\FlutterSDK\flutter\bin\flutter.bat pub get

echo.
echo Step 4: Installing on phone...
call C:\FlutterSDK\flutter\bin\flutter.bat run

echo.
echo SCRIPT COMPLETE!
pause
