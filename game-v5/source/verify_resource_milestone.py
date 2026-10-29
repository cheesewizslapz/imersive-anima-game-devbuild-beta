import os
from pathlib import Path
import subprocess,os
ROOT=Path(__file__).resolve().parents[1]
GODOT=Path(str(Path(os.environ['LOCALAPPDATA']) / 'Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe'))
env=os.environ.copy();env['APPDATA']=str(ROOT/'userdata')
jobs=[('starter-tests',['--headless','--script','res://scripts/verify_starter_resources.gd']),('gathering-input',['--resolution','1600x900','--script','res://scripts/review_gathering_input.gd']),('resource-circuit',['--headless','--fixed-fps','60','--','--verify-circuit']),('rendered-walk',['--resolution','1600x900','--','--walk-review']),('capture',['--resolution','1600x900','--','--capture','--audio-proof']),('night',['--resolution','1600x900','--','--capture-night'])]
for name,args in jobs:
    with (ROOT/'evidence'/f'{name}.log').open('w') as out,(ROOT/'evidence'/f'{name}-errors.log').open('w') as err:
        r=subprocess.run([str(GODOT),'--path',str(ROOT),*args],env=env,stdout=out,stderr=err,creationflags=subprocess.CREATE_NO_WINDOW,timeout=120)
    print(name,r.returncode,flush=True)
    errors=(ROOT/'evidence'/f'{name}-errors.log').read_text()
    if r.returncode or 'ERROR' in errors or 'Error' in errors:
        print(errors[:5000],flush=True);raise SystemExit(1)
