"""Double-click launcher; keep the planner server available after the chat turn."""
from pathlib import Path
import json, subprocess, sys, time, urllib.request, webbrowser

HERE = Path(__file__).resolve().parent
URL = 'http://127.0.0.1:8765'

def ready():
    try:
        with urllib.request.urlopen(URL + '/api/scene', timeout=1) as response:
            data = json.load(response)
        return len(data.get('islands', [])) == 31 and 'grid' in data
    except Exception:
        return False

if not ready():
    with (HERE / 'server.log').open('ab') as log:
        subprocess.Popen([sys.executable, str(HERE / 'server.py'), '--port', '8765'],
                         cwd=HERE, stdout=log, stderr=log,
                         creationflags=subprocess.CREATE_NO_WINDOW | subprocess.DETACHED_PROCESS)
    for _ in range(40):
        if ready(): break
        time.sleep(0.15)
if ready():
    webbrowser.open(URL)
else:
    import ctypes
    ctypes.windll.user32.MessageBoxW(None, 'The island planner could not start. See server.log in tools/island_planner.', 'Island Atlas', 0)
