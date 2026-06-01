@echo off
echo ========================================
echo Chalo Chaly - GitHub Upload Script
echo ========================================
echo.

REM Add Git to PATH for this session
set "PATH=%PATH%;C:\Program Files\Git\cmd"

REM Check if Git is now accessible
"C:\Program Files\Git\cmd\git.exe" --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Git not found at default location!
    echo Please restart your terminal and try again.
    pause
    exit /b 1
)

echo Git found! Version:
"C:\Program Files\Git\cmd\git.exe" --version
echo.

REM Navigate to project directory
cd /d "E:\openride\chalo_chaly"

REM Configure Git (first time setup)
echo Configuring Git...
"C:\Program Files\Git\cmd\git.exe" config --global user.name "Chalo Chaly Developer"
"C:\Program Files\Git\cmd\git.exe" config --global user.email "developer@chalochaly.com"
echo.

REM Initialize repository if not already initialized
if not exist .git (
    echo Initializing Git repository...
    "C:\Program Files\Git\cmd\git.exe" init
    echo.
)

REM Add remote if not already added
"C:\Program Files\Git\cmd\git.exe" remote get-url origin >nul 2>&1
if %errorlevel% neq 0 (
    echo Adding remote repository...
    "C:\Program Files\Git\cmd\git.exe" remote add origin https://github.com/historyvoice1/chalo_chaly.git
    echo.
) else (
    echo Remote already configured.
    echo.
)

REM Add all files
echo Adding files to Git...
"C:\Program Files\Git\cmd\git.exe" add .
echo.

REM Commit
echo Committing changes...
"C:\Program Files\Git\cmd\git.exe" commit -m "Initial commit: Chalo Chaly ride-sharing app - Complete Flutter project with all 8 phases integrated"
echo.

REM Set main branch
echo Setting main branch...
"C:\Program Files\Git\cmd\git.exe" branch -M main
echo.

REM Push to GitHub
echo ========================================
echo Ready to push to GitHub!
echo ========================================
echo.
echo You will be asked for your GitHub credentials:
echo.
echo Username: historyvoice1
echo Password: [Your Personal Access Token]
echo.
echo IMPORTANT: Use your Personal Access Token, NOT your GitHub password!
echo.
echo If you don't have a token yet:
echo 1. Go to: https://github.com/settings/tokens
echo 2. Click "Generate new token (classic)"
echo 3. Name it: "Chalo Chaly Upload"
echo 4. Select: repo (full control)
echo 5. Generate and COPY the token
echo.
echo Press any key when ready to push...
pause >nul

echo.
echo Pushing to GitHub...
echo.
"C:\Program Files\Git\cmd\git.exe" push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo ✅ SUCCESS! Project uploaded to GitHub
    echo ========================================
    echo.
    echo 🎉 Your project is now live at:
    echo https://github.com/historyvoice1/chalo_chaly
    echo.
    echo What's uploaded:
    echo - Complete Flutter source code
    echo - All 8 phases integrated
    echo - Professional documentation
    echo - Android/iOS configurations
    echo - Database schema and migrations
    echo.
    echo Next steps:
    echo 1. Visit your repository
    echo 2. Add a description and topics
    echo 3. Share with your team!
    echo.
) else (
    echo.
    echo ========================================
    echo ❌ Upload failed
    echo ========================================
    echo.
    echo Common issues and solutions:
    echo.
    echo 1. Wrong credentials:
    echo    - Use your Personal Access Token, not password
    echo    - Create token at: https://github.com/settings/tokens
    echo.
    echo 2. Repository already has content:
    echo    - Run: git pull origin main --allow-unrelated-histories
    echo    - Then: git push -u origin main
    echo.
    echo 3. Network issues:
    echo    - Check your internet connection
    echo    - Try again in a few moments
    echo.
    echo For detailed help, see: GITHUB_UPLOAD_GUIDE.md
    echo.
)

pause
