@echo off
echo ========================================
echo Git Installation Helper
echo ========================================
echo.

REM Check if Git is already installed
git --version >nul 2>&1
if %errorlevel% equ 0 (
    echo Git is already installed!
    git --version
    echo.
    echo You can now run: upload_to_github.bat
    pause
    exit /b 0
)

echo Git is not installed. Opening download page...
echo.
echo Please follow these steps:
echo.
echo 1. Download Git from the page that will open
echo 2. Run the downloaded installer
echo 3. Use default settings (just click Next)
echo 4. After installation, restart this terminal
echo 5. Run upload_to_github.bat
echo.
echo Opening browser in 3 seconds...
timeout /t 3 >nul

REM Open Git download page
start https://git-scm.com/download/win

echo.
echo ========================================
echo Download page opened in your browser
echo ========================================
echo.
echo After installing Git:
echo 1. Close this window
echo 2. Open a NEW PowerShell/Command Prompt
echo 3. Navigate to: E:\openride\chalo_chaly
echo 4. Run: upload_to_github.bat
echo.
pause
