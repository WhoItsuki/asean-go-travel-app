@echo off
setlocal EnableDelayedExpansion
title ASEAN Go Travel - start everything

rem ===== Settings =====
set "LARAVEL_DIR=D:\asean-go-travel-app\asean-go-travel-backend\laravel"
set "FLUTTER_DIR=D:\asean-go-travel-app\asean-go-travel-mobile"
set "API_URL=http://127.0.0.1:8000/api/v1"
rem Set to 0 if you do not want MySQL Workbench to open
set "OPEN_WORKBENCH=1"

rem ===== 1. MySQL server =====
echo [1/4] Checking MySQL server...
call :port_open 3306
if not errorlevel 1 (
  echo       MySQL is already running.
) else (
  set "MYSQL_SVC="
  for /f "tokens=2" %%s in ('sc query state^= all ^| findstr /I /C:"SERVICE_NAME: MySQL"') do (
    if not defined MYSQL_SVC set "MYSQL_SVC=%%s"
  )
  if not defined MYSQL_SVC (
    echo       Could not find a MySQL Windows service.
    echo       Start MySQL yourself, then run this file again.
    pause
    exit /b 1
  )
  echo       Starting service !MYSQL_SVC! - click YES on the Windows prompt...
  powershell -NoProfile -Command "Start-Process sc.exe -ArgumentList 'start','!MYSQL_SVC!' -Verb RunAs -WindowStyle Hidden"
  call :wait_port 3306 30
  if errorlevel 1 (
    echo       MySQL did not start. Open services.msc and check !MYSQL_SVC!.
    pause
    exit /b 1
  )
  echo       MySQL is running.
)

rem ===== 2. MySQL Workbench (optional) =====
echo [2/4] Checking MySQL Workbench...
if "%OPEN_WORKBENCH%"=="1" (
  tasklist /FI "IMAGENAME eq MySQLWorkbench.exe" | find /I "MySQLWorkbench.exe" >nul
  if not errorlevel 1 (
    echo       Workbench is already open.
  ) else (
    set "WB="
    for /d %%d in ("C:\Program Files\MySQL\MySQL Workbench*") do (
      if exist "%%d\MySQLWorkbench.exe" set "WB=%%d\MySQLWorkbench.exe"
    )
    if defined WB (
      echo       Opening Workbench...
      start "" "!WB!"
    ) else (
      echo       Workbench not found - skipping. The app does not need it.
    )
  )
) else (
  echo       Skipped.
)

rem ===== 3. Laravel =====
echo [3/4] Checking Laravel on port 8000...
call :port_open 8000
if not errorlevel 1 (
  echo       Laravel is already running.
) else (
  echo       Starting Laravel...
  start "Laravel API - keep open" /D "%LARAVEL_DIR%" cmd /k "php artisan config:clear && php artisan serve --host=0.0.0.0 --port=8000"
  call :wait_port 8000 20
  if errorlevel 1 (
    echo       Laravel did not start. Check the Laravel window for errors.
    pause
    exit /b 1
  )
  echo       Laravel is running.
)

rem ===== 4. Flutter =====
echo [4/4] Checking Flutter on port 5173...
call :port_open 5173
if not errorlevel 1 (
  echo       Flutter is already running. Opening it in the browser...
  start "" "http://localhost:5173"
) else (
  echo       Starting Flutter in Chrome - first build can take a minute...
  start "Flutter app - keep open" /D "%FLUTTER_DIR%" cmd /k "flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=%API_URL%"
)

echo.
echo All done. Keep the Laravel and Flutter windows open while you use the app.
timeout /t 5 >nul
exit /b 0

rem ===== Helpers =====
:port_open
netstat -ano | findstr LISTENING | findstr /C:":%~1 " >nul
exit /b %errorlevel%

:wait_port
set /a _n=0
:wait_loop
call :port_open %~1
if not errorlevel 1 exit /b 0
set /a _n+=1
if !_n! geq %~2 exit /b 1
timeout /t 1 /nobreak >nul
goto wait_loop
