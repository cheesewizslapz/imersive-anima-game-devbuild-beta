"""Safe edits to tests/suite.json from parallel tasks (build-1-40). Uses its own short lock.
Add/replace a job:  python -I tests/suite_edit.py add NAME PREFIX res://tests/x.gd [--tier smoke|core] [--timeout 600] [--flags "--debug --fixed-fps 60"] [--pass "REGEX"]
Set a status:        python -I tests/suite_edit.py status NAME active|retired_with_garage|needs_rewrite
"""
import json, os, sys, time, argparse
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
SUITE = ROOT / 'tests' / 'suite.json'
LOCK = ROOT / 'tests' / '.suite_edit.lock'

def lock():
    for _ in range(600):
        try:
            os.close(os.open(str(LOCK), os.O_CREAT | os.O_EXCL)); return
        except FileExistsError:
            if time.time() - LOCK.stat().st_mtime > 60: LOCK.unlink(missing_ok=True)
            time.sleep(0.2)
    sys.exit('suite_edit: lock busy')

ap = argparse.ArgumentParser(); sub = ap.add_subparsers(dest='cmd', required=True)
a = sub.add_parser('add'); a.add_argument('name'); a.add_argument('prefix'); a.add_argument('script')
a.add_argument('--tier', default='core'); a.add_argument('--timeout', type=int, default=600)
a.add_argument('--flags', default='--debug --fixed-fps 60'); a.add_argument('--pass', dest='pat', default=None)
s = sub.add_parser('status'); s.add_argument('name'); s.add_argument('value')
x = ap.parse_args()
lock()
try:
    doc = json.loads(SUITE.read_text(encoding='utf-8'))
    jobs = doc['jobs']
    if x.cmd == 'add':
        job = {'name': x.name, 'prefix': x.prefix, 'pass': x.pat or (x.prefix + ' RESULT PASS'),
               'args': ['--headless'] + x.flags.split() + ['--script', x.script], 'tier': x.tier, 'timeout': x.timeout, 'status': 'active'}
        jobs[:] = [j for j in jobs if j['name'] != x.name] + [job]
    else:
        hit = [j for j in jobs if j['name'] == x.name]
        if not hit: sys.exit(f'suite_edit: no job {x.name}')
        hit[0]['status'] = x.value
    tmp = SUITE.with_suffix('.json.tmp'); tmp.write_text(json.dumps(doc, indent=1), encoding='utf-8'); os.replace(tmp, SUITE)
    print('suite_edit ok:', x.cmd, x.name)
finally:
    LOCK.unlink(missing_ok=True)
