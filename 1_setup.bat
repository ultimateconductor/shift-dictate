@echo off
cd /d "%~dp0"
echo Setting up Shift Dictate...
where py >nul 2>nul
if %errorlevel%==0 ( py -3.12 -m venv .venv 2>nul )
if not exist ".venv\Scripts\python.exe" ( python -m venv .venv )
if not exist ".venv\Scripts\python.exe" (
  echo.
  echo Python not found. Install Python 3.12 from python.org
  echo and TICK "Add python.exe to PATH" during install. Then run this again.
  pause
  exit /b 1
)
".venv\Scripts\python.exe" -m pip install --upgrade pip
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if not exist api_key.txt echo PASTE-YOUR-ANTHROPIC-API-KEY-HERE> api_key.txt
if not exist words.txt echo Claude> words.txt
echo.
echo Done. Optional: run 2_setup_gpu.bat for faster, more accurate speech on your NVIDIA GPU.
echo Then run 3_run.bat
pause
