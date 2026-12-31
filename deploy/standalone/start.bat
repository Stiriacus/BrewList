@echo off
rem BrewList starten (Windows). Einstellungen stehen optional in ".env", Vorlage: env.example.
setlocal
cd /d "%~dp0"
if exist .env for /f "usebackq eol=# tokens=1,* delims==" %%A in (".env") do set "%%A=%%~B"
if not defined BREWLIST_PORT set "BREWLIST_PORT=8080"
set "DIRS=--dir=.\pb_data --migrationsDir=.\pb_migrations --hooksDir=.\pb_hooks --hooksWatch=false"
if defined PB_ADMIN_EMAIL if defined PB_ADMIN_PASSWORD pocketbase.exe superuser upsert "%PB_ADMIN_EMAIL%" "%PB_ADMIN_PASSWORD%" %DIRS% >nul
echo BrewList: http://localhost:%BREWLIST_PORT%
pocketbase.exe serve --http=0.0.0.0:%BREWLIST_PORT% --publicDir=.\pb_public %DIRS%
pause
