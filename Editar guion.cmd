@echo off
cd /d "%~dp0"
where py >nul 2>nul
if errorlevel 1 (
    python herramientas\editor\servidor.py
) else (
    py -3 herramientas\editor\servidor.py
)
if errorlevel 1 pause
