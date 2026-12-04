@echo off
setlocal
cd /d "%~dp0"
title WYX HUB - Discord Presence
where py >nul 2>&1
if not errorlevel 1 (set "PY=py -3") else (set "PY=python")
%PY% --version >nul 2>&1
if errorlevel 1 (
 echo Python 3 nao encontrado. Instale em https://www.python.org/downloads/ e tente novamente.
 pause
 exit /b 1
)
if not exist ".venv\Scripts\python.exe" (
 %PY% -m venv .venv
 if errorlevel 1 goto fail
)
".venv\Scripts\python.exe" -c "import pypresence" >nul 2>&1
if errorlevel 1 (
 ".venv\Scripts\python.exe" -m pip install -r discord\requirements.txt
 if errorlevel 1 goto fail
)
".venv\Scripts\python.exe" discord\presence.py
if errorlevel 1 goto fail
exit /b 0
:fail
echo Nao foi possivel iniciar. Confira a mensagem acima e o Discord desktop.
pause
exit /b 1
