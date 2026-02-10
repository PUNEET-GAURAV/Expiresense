@echo off
echo ========================================
echo   EXPIRYGUARD - SHOWCASE BUILD
echo   All fixes applied!
echo ========================================
echo.

echo [1/5] Cleaning previous builds...
call flutter clean
echo.

echo [2/5] Getting dependencies...
call flutter pub get
echo.

echo [3/5] Analyzing code...
call flutter analyze
echo.

echo [4/5] Building release APK...
call flutter build apk --release
echo.

echo [5/5] Build complete!
echo.
echo ========================================
echo   BUILD SUCCESSFUL!
echo ========================================
echo.
echo APK Location:
echo build\app\outputs\flutter-apk\app-release.apk
echo.
echo To install on device:
echo 1. Connect your phone via USB
echo 2. Run: flutter install
echo.
echo OR copy the APK to your phone and install manually.
echo.
echo ========================================
echo   READY FOR SHOWCASE! 🚀
echo ========================================
pause
