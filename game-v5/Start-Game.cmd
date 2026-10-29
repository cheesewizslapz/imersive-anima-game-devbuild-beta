@echo off
rem Starts Immersive Anima v5 (the rebuild master). Saves stay in this folder's userdata, never the player's.
set "APPDATA=%~dp0userdata"
set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot was not found at its recorded installation path. See README.md.
  pause
  exit /b 1
)
if not exist "%APPDATA%" mkdir "%APPDATA%"
start "" "%GODOT%" --path "%~dp0."
