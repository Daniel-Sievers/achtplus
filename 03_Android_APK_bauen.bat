@echo off
cd /d "%~dp0"
call flutter build apk --release
if errorlevel 1 (
  echo APK-Build fehlgeschlagen.
) else (
  echo APK: build\app\outputs\flutter-apk\app-release.apk
)
pause
