@echo off
cd /d "%~dp0"
chcp 65001 >nul
echo ================================
echo Starting Vue Package
echo ================================
call npm install
if %errorlevel% neq 0 (
    echo.
    echo Failed to install dependencies
    pause
    exit /b 1
)
call npm run build
if %errorlevel% neq 0 (
    echo.
    echo Package failed, please check the error messages above
    pause
    exit /b 1
)
echo.
echo ================================
echo Package completed successfully!
echo ================================
echo.
echo Static files path:
echo dist\
echo.
pause
