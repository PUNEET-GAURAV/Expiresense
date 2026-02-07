@echo off
echo Finalizing Java Setup...

:: Create target directory
if not exist "C:\AndroidJava" mkdir "C:\AndroidJava"

:: Copy JBR contents
xcopy /E /I /H /Y "C:\Program Files\Android\Android Studio\jbr" "C:\AndroidJava"

:: Verify copy
if exist "C:\AndroidJava\bin\java.exe" (
    echo Java successfully copied to C:\AndroidJava
    setx JAVA_HOME "C:\AndroidJava"
) else (
    echo Error: Failed to copy Java correctly.
    exit /b 1
)

:: Configure Flutter
set FLUTTER_BIN=C:\FlutterSDK\flutter\bin\flutter.bat
call %FLUTTER_BIN% config --jdk-dir "C:\AndroidJava"

echo Setup Successful.
pause
