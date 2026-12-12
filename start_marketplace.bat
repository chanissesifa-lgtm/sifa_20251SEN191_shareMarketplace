@echo off
cd /d "%~dp0"
set ORACLE_USER=SIFA_ADMIN
set ORACLE_PASSWORD=sifa
set ORACLE_DSN=localhost:1521/GRP_20251SEN191_SIFA_MKT_DB
set ADMIN_PASSCODE=SifaAdmin2026!

start "Flask Share Marketplace" cmd /k "python innovation\app.py"
timeout /t 2 /nobreak >nul
ngrok http 5000