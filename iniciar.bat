@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0preparar.ps1"
if errorlevel 1 goto error
flutter run
if errorlevel 1 goto error
exit /b 0
:error
echo.
echo No se pudo iniciar. Verifica que Flutter y un dispositivo Android esten disponibles.
pause
exit /b 1
