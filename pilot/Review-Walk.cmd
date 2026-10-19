@echo off
setlocal
set "APPDATA=C:\LocalStudio\GameEngine\anima-visual-pilot\userdata"
set "GODOT=%USERPROFILE%\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%GODOT%" exit /b 1
"%GODOT%" --path "C:\LocalStudio\GameEngine\anima-visual-pilot" --resolution 1600x900 -- --walk-review
exit /b %errorlevel%
