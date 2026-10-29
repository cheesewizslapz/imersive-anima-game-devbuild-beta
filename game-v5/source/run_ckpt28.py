"""Checkpoint 28 runner: one Godot job with stdout/stderr logs, a required completion marker and a
stderr scan (Godot exits 0 after GDScript parse errors). Root is this pilot folder, not a fixed path.
Usage: python -I source/run_ckpt28.py <log-name> <marker> [--rendered] -- <godot args...>"""
from pathlib import Path
import subprocess,os,sys,shutil
ROOT=Path(__file__).resolve().parents[1]
GODOT=os.environ.get('GODOT_CONSOLE') or str(Path(os.environ['LOCALAPPDATA'])/'Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe')
argv=sys.argv[1:];split=argv.index('--')
name,marker=argv[0],argv[1];opts=argv[2:split];gargs=argv[split+1:]
env=os.environ.copy();env['APPDATA']=str(ROOT/'userdata')
pre=['--resolution','1600x900'] if '--rendered' in opts else ['--headless']
out=ROOT/'evidence'/f'{name}.log';err=ROOT/'evidence'/f'{name}-errors.log'
with out.open('w') as o,err.open('w') as e:
    p=subprocess.run([GODOT,'--path',str(ROOT),*pre,*gargs],env=env,stdout=o,stderr=e,creationflags=subprocess.CREATE_NO_WINDOW,timeout=int(os.environ.get('CKPT28_TIMEOUT','600')))
errors=err.read_text(encoding='utf-8',errors='replace');log=out.read_text(encoding='utf-8',errors='replace')
bad=[l for l in errors.splitlines() if 'ERROR' in l or 'Parse Error' in l or 'SCRIPT ERROR' in l]
ok=p.returncode==0 and not bad and marker in log
for l in log.splitlines():
    if marker.split('_')[0] in l or 'BODY' in l or 'APPROACH' in l or 'GATHERING' in l:print(l[:600])
print(name,'exit',p.returncode,'marker',marker in log,'stderr_errors',len(bad));print(errors[:3000])
print('RUN_OK' if ok else 'RUN_FAILED')
sys.exit(0 if ok else 1)
