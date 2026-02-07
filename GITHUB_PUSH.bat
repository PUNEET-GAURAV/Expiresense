@echo off
set GIT_PATH=C:\FlutterSDK\flutter\bin\mingit\cmd\git.exe
set REPO_URL=https://github.com/alexaman000r/Expiresense.git

echo ========================================
echo   EXPIRESENSE GITHUB PUSH TOOL
echo ========================================
cd /d C:\expscanner

echo [1/4] Checking Git...
if not exist "%GIT_PATH%" (
    echo Error: Git not found at %GIT_PATH%
    pause
    exit
)

echo [2/4] Setting up Repository...
"%GIT_PATH%" init
"%GIT_PATH%" remote remove origin >nul 2>&1
"%GIT_PATH%" remote add origin %REPO_URL%

echo [3/4] Preparing Code...
"%GIT_PATH%" add .
"%GIT_PATH%" config user.email "expiresense-user@example.com"
"%GIT_PATH%" config user.name "Expiresense User"
"%GIT_PATH%" commit -m "Complete Expiresense update with Ranchi NGOs and AI Scanners"

echo [4/4] PUSHING TO GITHUB...
echo IMPORTANT: A window will pop up. 
echo Select 'Sign in with your browser' when asked.
echo.
"%GIT_PATH%" push -u origin master --force

if %ERRORLEVEL% equ 0 (
    echo.
    echo SUCCESS! Your code is now on GitHub.
) else (
    echo.
    echo FAILED. If you saw a 403 error, make sure the repo exists on GitHub.
)
pause
