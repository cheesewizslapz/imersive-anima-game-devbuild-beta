@echo off
setlocal
rem Headless asset import for v5 (rebuilds the .godot cache).
set "APPDATA=%~dp0userdata"
set "GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" exit /b 1
if not exist "%APPDATA%" mkdir "%APPDATA%"
"%GODOT%" --headless --editor --path "%~dp0." --import
exit /b %errorlevel%
