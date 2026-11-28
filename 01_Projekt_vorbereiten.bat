@echo off
cd /d "%~dp0"
where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter nicht gefunden. Bitte zuerst das Flutter SDK installieren und PATH setzen.
  pause
  exit /b 1
)
call flutter doctor -v
if not exist android\app\build.gradle.kts if not exist android\app\build.gradle (
  call flutter create --platforms=android,windows --project-name achtplus --org de.achtplus --no-pub .
  if errorlevel 1 goto fail
)
if not exist windows\CMakeLists.txt (
  call flutter create --platforms=windows --project-name achtplus --org de.achtplus --no-pub .
  if errorlevel 1 goto fail
)
call flutter pub get
if errorlevel 1 goto fail
call dart format lib test
if errorlevel 1 goto fail
call flutter analyze --no-fatal-infos
if errorlevel 1 goto fail
call flutter test
if errorlevel 1 goto fail
echo Projekt vorbereitet und Tests erfolgreich.
pause
exit /b 0
:fail
echo Fehler aufgetreten. Ausgabe zur Fehlersuche aufbewahren.
pause
exit /b 1
