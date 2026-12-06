@echo off
title ASEAN Go Travel launcher
netstat -ano | findstr LISTENING | findstr /C:":8000 " >nul
if errorlevel 1 (
  echo Starting Laravel on port 8000...
  start "Laravel API - keep open" /D "D:\asean-go-travel-app\asean-go-travel-backend\laravel" cmd /k "php artisan config:clear && php artisan serve --host=0.0.0.0 --port=8000"
  timeout /t 4 >nul
) else (
  echo Laravel is already running on port 8000.
)
echo Starting the Flutter app in Chrome on port 5173...
start "Flutter app - keep open" /D "D:\asean-go-travel-app\asean-go-travel-mobile" cmd /k "flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1"
exit
