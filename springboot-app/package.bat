@echo off
chcp 65001 >nul
echo ================================
echo Starting Spring Boot Package
echo ================================
call mvn clean package -DskipTests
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
echo Executable JAR path:
echo target\demo-0.0.1-SNAPSHOT.jar
echo.
pause
