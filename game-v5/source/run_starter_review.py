import os
from pathlib import Path
import subprocess,os,json
ROOT=Path(__file__).resolve().parents[1]
GODOT=Path(str(Path(os.environ['LOCALAPPDATA']) / 'Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe'))
env=os.environ.copy();env['APPDATA']=str(ROOT/'userdata')
jobs=[('starter-import-local',['--headless','--editor','--import']),('starter-resource-check',['--headless','--script','res://scripts/starter_resources.gd','--check-only']),('starter-pilot-check',['--headless','--script','res://scripts/pilot.gd','--check-only']),('starter-capture',['--resolution','1600x900','--','--capture-resources'])]
for name,args in jobs:
    with (ROOT/'evidence'/f'{name}.log').open('w') as out,(ROOT/'evidence'/f'{name}-errors.log').open('w') as err:
        r=subprocess.run([str(GODOT),'--path',str(ROOT),*args],env=env,stdout=out,stderr=err,creationflags=subprocess.CREATE_NO_WINDOW,timeout=100)
    print(name,r.returncode,flush=True)
    errors=(ROOT/'evidence'/f'{name}-errors.log').read_text()
    if r.returncode or 'ERROR' in errors or 'Error' in errors:
        print(errors[:5000],flush=True);raise SystemExit(1)
