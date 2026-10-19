@echo off
rem Skills audit runner (skills audit helper, Oct 13, 2026): runs one headless test with its own throw-away user folder
rem so Tyler's real settings and saves are never touched. usage: audit_run.bat <godot.exe> <test file name>
set APPDATA=C:\LocalStudio\GameEngine\_checkpoints_v41\skills_audit\userdata
set LOCALAPPDATA=C:\LocalStudio\GameEngine\_checkpoints_v41\skills_audit\userdata
"%~1" --headless --fixed-fps 60 --path "C:\LocalStudio\GameEngine\immersive-anima-v4.3" --script res://tests/%~2 > "C:\LocalStudio\GameEngine\_checkpoints_v41\skills_audit\out_%~2.txt" 2>&1
echo done > "C:\LocalStudio\GameEngine\_checkpoints_v41\skills_audit\done_%~2.txt"
