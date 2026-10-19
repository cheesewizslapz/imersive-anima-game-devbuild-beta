@echo off
set "APPDATA=C:\LocalStudio\GameEngine\anima-visual-pilot\userdata"
set "GODOT=%USERPROFILE%\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot was not found at its recorded installation path. See README.md.
  pause
  exit /b 1
)
start "" "%GODOT%" --path "C:\LocalStudio\GameEngine\anima-visual-pilot"
