@echo off
cd /d "%~dp0"
echo Updating packages...
".venv\Scripts\python.exe" -m pip install -q -r requirements.txt
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\claude-dictate.bat" 2>nul
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Startup')+'\Shift Dictate.lnk'); $s.TargetPath='%~dp0.venv\Scripts\pythonw.exe'; $s.Arguments='\"%~dp0dictate.py\"'; $s.WorkingDirectory='%~dp0'; $s.Save()"
echo Starting Shift Dictate...
start "" ".venv\Scripts\pythonw.exe" "%~dp0dictate.py"
echo.
echo Done. Shift Dictate now starts automatically when you log in.
echo Look for the orange mic icon near the clock (click the ^ arrow if hidden).
timeout /t 6
