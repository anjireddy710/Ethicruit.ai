@echo off
rem Start Ethicruit on this computer: double-click this file, or run start.bat
rem Press Ctrl+C or close the window to stop.
rem Use another port with: set PORT=8502, then run start.bat
setlocal
cd /d "%~dp0"

if not defined PORT set "PORT=8501"
set "URL=http://localhost:%PORT%"
set "VENV_PY=.venv\Scripts\python.exe"

curl.exe -fs "http://127.0.0.1:%PORT%/_stcore/health" >nul 2>&1
if not errorlevel 1 goto already_running

rem Install dependencies on the first run, or when requirements.txt changes.
if exist "%VENV_PY%" goto have_venv

set "PY=py -3"
%PY% -c "import sys; sys.exit(sys.version_info < (3, 10))" >nul 2>&1
if not errorlevel 1 goto have_python
set "PY=python"
%PY% -c "import sys; sys.exit(sys.version_info < (3, 10))" >nul 2>&1
if not errorlevel 1 goto have_python
echo Python 3.10 or newer is needed. Install it from https://www.python.org/downloads/
echo and tick "Add python.exe to PATH" in the installer, then run this file again.
goto failed

:have_python
echo First run: creating the virtual environment...
%PY% -m venv .venv
if errorlevel 1 goto failed

:have_venv
fc /b requirements.txt .venv\installed.txt >nul 2>&1
if not errorlevel 1 goto installed
echo Installing dependencies. This can take a few minutes...
"%VENV_PY%" -m pip install -q -r requirements.txt
if errorlevel 1 goto failed
copy /y requirements.txt .venv\installed.txt >nul

:installed
if exist ".streamlit\secrets.toml" goto start_app
if defined ALLOWED_EMAILS goto start_app
echo Note: nobody can sign in yet. Create .streamlit\secrets.toml containing this line:
echo   ALLOWED_EMAILS = "you@company.com"

:start_app
echo Starting Ethicruit at %URL% - press Ctrl+C to stop
"%VENV_PY%" -m streamlit run recruitbot.py --server.address 127.0.0.1 --server.port %PORT% --server.headless false --server.showEmailPrompt false --browser.serverAddress localhost
if errorlevel 1 goto failed
exit /b 0

:already_running
echo Already running at %URL%
start "" "%URL%"
exit /b 0

:failed
echo.
echo Ethicruit stopped or could not start. Any error is shown above.
pause
exit /b 1
