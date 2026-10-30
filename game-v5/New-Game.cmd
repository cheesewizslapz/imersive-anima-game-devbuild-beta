@echo off
rem Starts Immersive Anima v5 from a fresh save. The old saves are MOVED (never deleted) to _old_saves\.
set "STAMP=%DATE:/=-%_%TIME::=-%"
set "STAMP=%STAMP: =0%"
set "STAMP=%STAMP:,=-%"
set "STAMP=%STAMP:.=-%"
if exist "%~dp0userdata" (
  if not exist "%~dp0_old_saves" mkdir "%~dp0_old_saves"
  move "%~dp0userdata" "%~dp0_old_saves\userdata_%STAMP%" >nul
  echo Old saves moved to _old_saves\userdata_%STAMP%
)
call "%~dp0Start-Game.cmd"
