@echo off
cd /d "%~dp0"
chcp 65001 >nul
echo ================================
echo Deploy Spring Boot + Vue to Server
echo ================================
echo Server: 8.136.18.239
echo.

:: Settings
set SERVER_IP=8.136.18.239
set SERVER_USER=root
set SERVER_PASS=Zt1234567
set REMOTE_SPRINGBOOT=/root/springboot-app
set REMOTE_VUE=/root/vue-app/dist

:: Check if plink exists
where plink >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] plink not found. Please install PuTTY first.
    echo Download: https://the.earth.li/~sgtatham/putty/latest/w64/plink.exe
    echo Add plink.exe to your system PATH and try again.
    pause
    exit /b 1
)

:: Step 1: Upload Spring Boot JAR
echo [Step 1] Uploading Spring Boot JAR
echo --------------------------------
set SPRINGBOOT_JAR="%CD%\..\springboot-app\target\demo-0.0.1-SNAPSHOT.jar"
if exist "%SPRINGBOOT_JAR%" (
    plink -pw %SERVER_PASS% %SERVER_USER%@%SERVER_IP% "mkdir -p %REMOTE_SPRINGBOOT%"
    pscp -pw %SERVER_PASS% "%SPRINGBOOT_JAR%" %SERVER_USER%@%SERVER_IP%:%REMOTE_SPRINGBOOT%\
    if %errorlevel% neq 0 (
        echo [ERROR] JAR upload failed
        pause
        exit /b 1
    )
    echo [OK] JAR uploaded successfully
) else (
    echo [ERROR] springboot-app\target\demo-0.0.1-SNAPSHOT.jar not found
    echo Please run springboot-app\package.bat first
    pause
    exit /b 1
)

:: Step 2: Upload server-deploy.sh
echo.
echo [Step 2] Uploading server-deploy.sh
echo --------------------------------
set SPRINGBOOT_SCRIPT="%CD%\..\springboot-app\server-deploy.sh"
if exist "%SPRINGBOOT_SCRIPT%" (
    pscp -pw %SERVER_PASS% "%SPRINGBOOT_SCRIPT%" %SERVER_USER%@%SERVER_IP%:%REMOTE_SPRINGBOOT%\
    if %errorlevel% neq 0 (
        echo [ERROR] deploy script upload failed
        pause
        exit /b 1
    )
    echo [OK] deploy script uploaded successfully
) else (
    echo [WARN] springboot-app\server-deploy.sh not found, skipping
)

:: Step 3: Upload Vue static files
echo.
echo [Step 3] Uploading Vue static files
echo --------------------------------
set VUE_DIST="%CD%\dist"
if exist "%VUE_DIST%" (
    plink -pw %SERVER_PASS% %SERVER_USER%@%SERVER_IP% "mkdir -p %REMOTE_VUE%"
    for /r "%VUE_DIST%" %%f in (*) do (
        pscp -pw %SERVER_PASS% "%%f" %SERVER_USER%@%SERVER_IP%:%REMOTE_VUE%\
    )
    echo [OK] Static files uploaded successfully
) else (
    echo [ERROR] dist not found
    echo Please run build.bat first
    pause
    exit /b 1
)

:: Step 4: Restart Spring Boot
echo.
echo [Step 4] Restarting Spring Boot
echo --------------------------------
plink -pw %SERVER_PASS% %SERVER_USER%@%SERVER_IP% "chmod +x %REMOTE_SPRINGBOOT%/server-deploy.sh && bash %REMOTE_SPRINGBOOT%/server-deploy.sh"

echo.
echo ================================
echo Deployment completed!
echo ================================
echo.
echo Access: http://%SERVER_IP%
echo Logs:   ssh %SERVER_USER%@%SERVER_IP%
echo             tail -f %REMOTE_SPRINGBOOT%/app.log
echo.
pause
