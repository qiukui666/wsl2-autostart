@echo off
timeout /t 10 /nobreak >nul
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*" 2>nul
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
