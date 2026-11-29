@echo off
cd /d "%~dp0"
echo Installing NVIDIA GPU libraries (about 1 GB)...
".venv\Scripts\python.exe" -m pip install nvidia-cublas-cu12 "nvidia-cudnn-cu12>=9,<10"
echo Done. Run 3_run.bat - it should say "Speech: GPU".
pause
