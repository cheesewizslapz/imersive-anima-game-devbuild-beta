"""Single headless test runner for Immersive Anima v5 (ported from v4.3 on 2026-10-28, rebuild step: new master).

Every agent and every check runs Godot through this file, never directly:
- one Godot at a time: a lock file (tests/.suite.lock) is taken for the whole run; stale locks (dead PID or older
  than LOCK_STALE_S) are broken, otherwise the run waits up to --wait seconds;
- player data is never touched: APPDATA, LOCALAPPDATA and XDG_DATA_HOME point at a fresh folder per job
  (Godot on Windows keeps user:// under APPDATA, which run_all.sh's XDG trick does not change);
- a job passes only when its pass regex appears AND no 'SCRIPT ERROR' / 'Parse Error' line appears AND it did not
  time out; on timeout the whole process tree is killed (taskkill /T /F);
- results: tests/results/<run_id>/summary.json, summary.txt and one log per job.

Usage (from anywhere):  python -I tests/run_suite.py [--tier smoke|core|all] [--job NAME ...] [--list] [--no-import]
Exit 0 = every selected job passed.
"""
import argparse, json, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SUITE = ROOT / 'tests' / 'suite.json'
LOCK = ROOT / 'tests' / '.suite.lock'
LOCK_STALE_S = 3 * 3600
BAD = re.compile(r'SCRIPT ERROR|Parse Error|Failed to load script|Compile Error')
## Known third-party errors (build-1-40 B0, Oct 20, 2026). Each entry is one exact error line plus the exact 'at:' line
## that follows it. A match is recorded in the job result (known_errors) and the summary, not counted as a failure.
## Only these exact pairs: any other error, or the same message from another place, still fails the job.
## - Terrain3D's editor plugin (addons/terrain_3d, third-party, not ours to edit) assigns a Nil setting to an int in
##   its tool-settings slider during '--headless --import'; the import itself completes.
KNOWN_ERRORS = []   # (exact error line, exact following 'at:' line, label); none known in v5 yet


def split_errors(lines):
    """Returns (bad, known): the error lines that fail a job, and the known third-party ones (their labels)."""
    bad, known = [], []
    for i, l in enumerate(lines):
        if not BAD.search(l):
            continue
        nxt = lines[i + 1].strip() if i + 1 < len(lines) else ''
        hit = next((k for k in KNOWN_ERRORS if l.strip() == k[0] and nxt == k[1]), None)
        if hit:
            known.append(hit[2])
        else:
            bad.append(l)
    return bad, known


def godot_exe():
    env = os.environ.get('GODOT_CONSOLE')
    if env and Path(env).exists():
        return env
    base = Path(os.environ.get('LOCALAPPDATA', '')) / 'Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe'
    exe = base / 'Godot_v4.7.2-stable_win64_console.exe'
    if exe.exists():
        return str(exe)
    sys.exit('run_suite: Godot console exe not found; set GODOT_CONSOLE')


def pid_alive(pid):
    try:
        out = subprocess.run(['tasklist', '/FI', f'PID eq {pid}', '/NH'], capture_output=True, text=True).stdout
        return str(pid) in out
    except Exception:
        return True


def other_godot_on_project():
    # Godot runs that did not come through this runner (the editor, run_all.sh, a launcher) also block us.
    try:
        out = subprocess.run(['powershell', '-NoProfile', '-Command',
                              "Get-CimInstance Win32_Process -Filter \"Name like 'Godot%'\" | ForEach-Object { $_.CommandLine }"],
                             capture_output=True, text=True, timeout=30).stdout
    except Exception:
        return False
    key = str(ROOT).lower().replace('/', '\\')
    return any(key in l.lower().replace('/', '\\') for l in out.splitlines())


def take_lock(wait_s, owner):
    t0 = time.time()
    while other_godot_on_project():
        if time.time() - t0 > wait_s:
            sys.exit('run_suite: another Godot is using this project; waited too long')
        time.sleep(15)
    while True:
        try:
            fd = os.open(str(LOCK), os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            os.write(fd, json.dumps({'pid': os.getpid(), 'owner': owner, 'since': time.time()}).encode())
            os.close(fd)
            return
        except FileExistsError:
            try:
                info = json.loads(LOCK.read_text())
                stale = (time.time() - info.get('since', 0) > LOCK_STALE_S) or not pid_alive(info.get('pid', -1))
            except Exception:
                stale = time.time() - LOCK.stat().st_mtime > 60
            if stale:
                try: LOCK.unlink()
                except FileNotFoundError: pass
                continue
            if time.time() - t0 > wait_s:
                sys.exit(f'run_suite: lock busy ({LOCK.read_text()[:200]}); waited {wait_s}s')
            time.sleep(5)


def drop_lock():
    try:
        if json.loads(LOCK.read_text()).get('pid') == os.getpid():
            LOCK.unlink()
    except Exception:
        pass


def run_job(exe, job, run_dir):
    user = Path(tempfile.mkdtemp(prefix=f"anima_{job['name']}_"))
    env = os.environ.copy()
    for k in ('APPDATA', 'LOCALAPPDATA', 'XDG_DATA_HOME'):
        env[k] = str(user)
    env['ANIMA_SHARED_USERDATA'] = '1'
    env['ANIMA_TEST_USERDIR'] = str(user)   # lets a test prove its saves landed in the throwaway folder
    tour_dir = ROOT / 'evidence' / 'tour' / run_dir.name
    if job['name'] == 'capture_tour':
        tour_dir.mkdir(parents=True, exist_ok=True)
        env['ANIMA_TOUR_DIR'] = str(tour_dir)
    args = [exe, '--path', str(ROOT)] + job['args']
    # 2026-10-30 (Tyler: test windows "keep popping up on my screen"): windowed capture jobs open far off-screen
    # so they never cover what Tyler is doing. ANIMA_SHOW_WINDOWS=1 shows them again.
    if '--headless' not in job['args'] and os.environ.get('ANIMA_SHOW_WINDOWS') != '1':
        args = [exe, '--path', str(ROOT), '--position', '-6000,-6000'] + job['args']
        env['ANIMA_OFFSCREEN'] = '1'   # tests/opening_test_lib.gd moves the window off every monitor
    log = run_dir / f"{job['name']}.log"
    t0 = time.time(); timed_out = False
    with log.open('w', encoding='utf-8', errors='replace') as fh:
        p = subprocess.Popen(args, stdout=fh, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, env=env,
                             cwd=str(ROOT), creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
        try:
            p.wait(timeout=job.get('timeout', 600))
        except subprocess.TimeoutExpired:
            timed_out = True
            subprocess.run(['taskkill', '/T', '/F', '/PID', str(p.pid)], capture_output=True)
            p.wait()
    text = log.read_text(encoding='utf-8', errors='replace')
    bad, known = split_errors(text.splitlines())
    found = re.search(job['pass'], text) is not None
    if job['name'] == 'capture_tour':
        try:
            import importlib.util
            spec = importlib.util.spec_from_file_location("tour_report", ROOT / "tests" / "tour_report.py")
            module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
            found = module.process(tour_dir, text) and found
        except Exception as e:
            (tour_dir / 'report.txt').write_text('Tour post-processing failed: ' + repr(e), encoding='utf-8')
            print('TOUR post-processing failed:', repr(e), flush=True)
            found = False
    ok = found and not bad and not timed_out
    shutil.rmtree(user, ignore_errors=True)
    lines = [l for l in text.splitlines() if job.get('prefix') and l.startswith(job['prefix'])]
    return {'name': job['name'], 'ok': ok, 'pass_found': found, 'script_errors': len(bad), 'first_errors': bad[:5],
            'known_errors': known,
            'timed_out': timed_out, 'exit': p.returncode, 'seconds': round(time.time() - t0, 1),
            'tail': (lines or text.splitlines())[-6:], 'log': str(log)}


def known_note(r):
    k = r.get('known_errors') or []
    return f"  [known: {'; '.join(sorted(set(k)))} x{len(k)}]" if k else ''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--tier', default='smoke', choices=['smoke', 'core', 'all'])
    ap.add_argument('--job', action='append', default=[])
    ap.add_argument('--list', action='store_true')
    ap.add_argument('--approve', action='store_true', help='approve latest complete tour as golden')
    ap.add_argument('--no-import', action='store_true')
    ap.add_argument('--wait', type=int, default=3600)
    ap.add_argument('--owner', default=os.environ.get('SUITE_OWNER', 'unnamed'))
    a = ap.parse_args()
    if a.approve:
        import importlib.util
        spec = importlib.util.spec_from_file_location("tour_report", ROOT / "tests" / "tour_report.py")
        module = importlib.util.module_from_spec(spec); spec.loader.exec_module(module)
        module.approve()
        return 0
    suite = json.loads(SUITE.read_text(encoding='utf-8'))
    order = {'smoke': 0, 'core': 1, 'all': 2}
    jobs = [j for j in suite['jobs'] if j.get('status', 'active') == 'active']
    if a.job:
        jobs = [j for j in jobs if j['name'] in a.job]
        missing = set(a.job) - {j['name'] for j in jobs}
        if missing: sys.exit(f'run_suite: unknown or inactive job(s): {sorted(missing)}')
    else:
        jobs = [j for j in jobs if order[j.get('tier', 'core')] <= order[a.tier]]
    if a.list:
        for j in suite['jobs']: print(f"{j['name']:28} {j.get('tier','core'):6} {j.get('status','active')}")
        return 0
    exe = godot_exe()
    run_id = time.strftime('%Y%m%d-%H%M%S')
    run_dir = ROOT / 'tests' / 'results' / run_id; run_dir.mkdir(parents=True, exist_ok=True)
    take_lock(a.wait, a.owner)
    try:
        results = []
        if not a.no_import:
            imp = run_job(exe, {'name': '_import', 'args': ['--headless', '--import'], 'pass': r'.', 'timeout': 1800}, run_dir)
            results.append({**imp, 'ok': imp['script_errors'] == 0 and not imp['timed_out']})
            print(('PASS ' if results[-1]['ok'] else 'FAIL ') + f"_import ({imp['seconds']}s)" + ('' if results[-1]['ok'] else f" errors={imp['script_errors']} :: {' | '.join(imp['first_errors'])[:300]}") + known_note(imp), flush=True)
        for j in jobs:
            r = run_job(exe, j, run_dir); results.append(r)
            print(('PASS ' if r['ok'] else 'FAIL ') + f"{r['name']} ({r['seconds']}s)" + ('' if r['ok'] else f" errors={r['script_errors']} timeout={r['timed_out']} :: {' | '.join(r['tail'])[:300]}") + known_note(r), flush=True)
    finally:
        drop_lock()
    passed = sum(1 for r in results if r['ok']); total = len(results)
    known_total = sum(len(r.get('known_errors', [])) for r in results)
    summary = {'run_id': run_id, 'tier': a.tier, 'jobs': a.job, 'passed': passed, 'total': total, 'results': results,
               'known_errors': {r['name']: r['known_errors'] for r in results if r.get('known_errors')}}
    (run_dir / 'summary.json').write_text(json.dumps(summary, indent=1), encoding='utf-8')
    head = f"run {run_id} tier={a.tier} passed {passed}/{total}"
    if known_total:
        head += f" (known third-party errors tolerated: {known_total})"
    txt = [head] + [('PASS ' if r['ok'] else 'FAIL ') + r['name'] + known_note(r) for r in results]
    (run_dir / 'summary.txt').write_text('\n'.join(txt) + '\n', encoding='utf-8')
    print(txt[0]); print('results:', run_dir)
    return 0 if passed == total else 1


if __name__ == '__main__':
    sys.exit(main())
