@echo off
echo ======================================== > BUILD_LOG.txt
echo 🚀 ExpiryGuard - Ultimate Fix & Run >> BUILD_LOG.txt
echo ======================================== >> BUILD_LOG.txt
echo. >> BUILD_LOG.txt

echo Step 1: Killing stuck background processes... >> BUILD_LOG.txt
taskkill /F /IM dart.exe /T 2>> BUILD_LOG.txt
taskkill /F /IM java.exe /T 2>> BUILD_LOG.txt
taskkill /F /IM adb.exe /T 2>> BUILD_LOG.txt
echo Done killing. >> BUILD_LOG.txt

echo. >> BUILD_LOG.txt
echo Step 2: Wiping the stuck build folder... >> BUILD_LOG.txt
if exist build (
    echo Deleting build folder... >> BUILD_LOG.txt
    rd /s /q build 2>> BUILD_LOG.txt
)
echo Done wiping. >> BUILD_LOG.txt

echo. >> BUILD_LOG.txt
echo Step 3: Refreshing project... >> BUILD_LOG.txt
echo Running flutter clean... >> BUILD_LOG.txt
call C:\FlutterSDK\flutter\bin\flutter.bat clean 2>> BUILD_LOG.txt
echo Running flutter pub get... >> BUILD_LOG.txt
call C:\FlutterSDK\flutter\bin\flutter.bat pub get 2>> BUILD_LOG.txt

echo. >> BUILD_LOG.txt
echo Step 4: Launching the app... >> BUILD_LOG.txt
echo Running flutter run... >> BUILD_LOG.txt
call C:\FlutterSDK\flutter\bin\flutter.bat run >> BUILD_LOG.txt 2>&1

echo. >> BUILD_LOG.txt
echo SCRIPT FINISHED >> BUILD_LOG.txt
echo ======================================== >> BUILD_LOG.txt
pause
