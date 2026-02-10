@echo off
echo ========================================
echo   EXPIRYGUARD - DEVELOPMENT MODE
echo   Hot Reload ENABLED
echo ========================================
echo.

echo Cleaning previous builds...
call flutter clean
echo.

echo Getting dependencies...
call flutter pub get
echo.

echo ========================================
echo   Starting app in DEBUG mode
echo ========================================
echo.
echo Hot Reload Controls:
echo   r = Hot Reload (fast refresh)
echo   R = Hot Restart (full restart)
echo   q = Quit app
echo   h = Help
echo.
echo ========================================

call flutter run

pause
