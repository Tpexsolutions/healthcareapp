@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo ===========================================
echo Tpex Healthcare - Play Store Release Build
echo ===========================================
echo.

:: Check if key.properties exists
if not exist "android\key.properties" (
    echo [WARNING] key.properties not found!
    echo.
    echo You need to create a keystore and key.properties file first.
    echo.
    echo Would you like me to:
    echo   1. Generate a new keystore
    echo   2. Exit and let you configure manually
    echo.
    set /p choice="Enter 1 or 2: "
    
    if "!choice!"=="1" (
        call :generate_keystore
    ) else (
        echo.
        echo Please create the keystore manually and run this script again.
        echo See RELEASE_INSTRUCTIONS.md for details.
        pause
        exit /b 1
    )
)

echo.
echo [1/4] Cleaning previous builds...
call flutter clean
if errorlevel 1 (
    echo [ERROR] Flutter clean failed!
    pause
    exit /b 1
)

echo.
echo [2/4] Getting dependencies...
call flutter pub get
if errorlevel 1 (
    echo [ERROR] Failed to get dependencies!
    pause
    exit /b 1
)

echo.
echo [3/4] Building App Bundle for Play Store...
call flutter build appbundle --release
if errorlevel 1 (
    echo [ERROR] Build failed! Check the error messages above.
    pause
    exit /b 1
)

echo.
echo [4/4] Build completed successfully!
echo.
echo ===========================================
echo Output: build\app\outputs\bundle\release\app-release.aab
echo ===========================================
echo.
echo Next steps:
echo   1. Log in to Google Play Console: https://play.google.com/console
echo   2. Create a new app or select existing app
echo   3. Go to 'Production' track and create a new release
echo   4. Upload the AAB file from the path above
echo   5. Fill in release notes and submit for review
echo.
pause
exit /b 0

:generate_keystore
echo.
echo === Generating Keystore ===
echo.
echo This will create an upload keystore for Play Store signing.
echo.

set /p storePassword="Enter keystore password (min 6 chars): "
set /p keyPassword="Enter key password (min 6 chars): "
set /p keyAlias="Enter key alias (default: upload): "
if "!keyAlias!"=="" set keyAlias=upload

set keystorePath=%USERPROFILE%\upload-keystore.jks

echo.
echo Generating keystore at %keystorePath%...
echo.

keytool -genkey -v -keystore "%keystorePath%" -alias !keyAlias! -keyalg RSA -keysize 2048 -validity 10000 -storepass !storePassword! -keypass !keyPassword! -dname "CN=Tpex Healthcare, OU=Development, O=Tpex, L=City, ST=State, C=IN"

if errorlevel 1 (
    echo [ERROR] Failed to generate keystore!
    echo Make sure you have keytool installed (comes with Java/JDK).
    pause
    exit /b 1
)

echo.
echo Keystore generated successfully!
echo.

:: Create key.properties file
echo Creating key.properties file...
(
echo storePassword=!storePassword!
echo keyPassword=!keyPassword!
echo keyAlias=!keyAlias!
echo storeFile=C:/Users/%USERNAME%/upload-keystore.jks
) > android\key.properties

echo.
echo [SUCCESS] key.properties created!
echo.
echo IMPORTANT BACKUP INSTRUCTIONS:
echo ===========================================
echo 1. BACKUP your keystore file: %keystorePath%
echo 2. BACKUP your key.properties file: android\key.properties
echo 3. NEVER commit these files to version control!
echo 4. Store backups in a secure location
echo ===========================================
echo.
echo Press any key to continue with the build...
pause >nul
goto :eof
