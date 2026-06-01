@echo off
echo ========================================
echo Chalo Chaly - GitHub Upload Script
echo ========================================
echo.

REM Check if Git is installed
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Git is not installed!
    echo.
    echo Please install Git from: https://git-scm.com/download/win
    echo After installation, restart this script.
    pause
    exit /b 1
)

echo Git is installed. Proceeding...
echo.

REM Initialize repository if not already initialized
if not exist .git (
    echo Initializing Git repository...
    git init
    echo.
)

REM Add remote if not already added
git remote get-url origin >nul 2>&1
if %errorlevel% neq 0 (
    echo Adding remote repository...
    git remote add origin https://github.com/historyvoice1/chalo_chaly.git
    echo.
)

REM Add all files
echo Adding files to Git...
git add .
echo.

REM Commit
echo Committing changes...
set /p commit_message="Enter commit message (or press Enter for default): "
if "%commit_message%"=="" (
    set commit_message=Initial commit: Chalo Chaly ride-sharing app
)
git commit -m "%commit_message%"
echo.

REM Set main branch
echo Setting main branch...
git branch -M main
echo.

REM Push to GitHub
echo Pushing to GitHub...
echo.
echo You will be asked for your GitHub credentials:
echo Username: your GitHub username
echo Password: your Personal Access Token (NOT your password)
echo.
echo If you don't have a token, create one at:
echo https://github.com/settings/tokens
echo.
pause

git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo SUCCESS! Project uploaded to GitHub
    echo ========================================
    echo.
    echo View your repository at:
    echo https://github.com/historyvoice1/chalo_chaly
    echo.
) else (
    echo.
    echo ========================================
    echo ERROR: Upload failed
    echo ========================================
    echo.
    echo Common issues:
    echo 1. Wrong credentials - Use Personal Access Token
    echo 2. Repository already has content - Try: git pull origin main --allow-unrelated-histories
    echo 3. Network issues - Check your internet connection
    echo.
    echo For help, see: GITHUB_UPLOAD_GUIDE.md
    echo.
)

pause
