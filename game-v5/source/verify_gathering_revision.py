import os
from pathlib import Path
import subprocess,os
r=Path(__file__).resolve().parents[1]  # this pilot folder (checkpoint 28: was a fixed path, which tested the master from any copy)
e=os.environ.copy();e['APPDATA']=str(r/'userdata')
g=str(Path(os.environ['LOCALAPPDATA']) / 'Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe')
for name,script,headless in [('starter-tests','verify_starter_resources.gd',True),('starter-fit','inspect_starter_fit.gd',True),('gathering-input','review_gathering_input.gd',False),('gathering-motion','review_gathering_motion.gd',False)]:
 args=['--headless'] if headless else ['--resolution','1600x900']
 with (r/'evidence'/f'{name}.log').open('w') as o,(r/'evidence'/f'{name}-errors.log').open('w') as err:
  p=subprocess.run([g,'--path',str(r),*args,'--script','res://scripts/'+script],env=e,stdout=o,stderr=err,creationflags=subprocess.CREATE_NO_WINDOW,timeout=120)
 errors=(r/'evidence'/f'{name}-errors.log').read_text(encoding='utf-8');print(name,p.returncode,errors[:2500],flush=True)
 if p.returncode or 'ERROR' in errors:raise SystemExit(1)
