"""Run a generator in a private background Blender and fail unless its own DONE marker printed and
no Python traceback appeared (Blender can exit 0 after an error; LESSONS.md).
Usage: python -I run_blender.py <generator.py> <DONE_MARKER> [args passed after --]
"""
import subprocess, sys, os, time
BLENDER = r"C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"
gen, marker, rest = sys.argv[1], sys.argv[2], sys.argv[3:]
t0 = time.time()
p = subprocess.run([BLENDER, "-b", "--factory-startup", "--python", gen, "--"] + rest,
                   capture_output=True, text=True, encoding="utf-8", errors="replace")
out = p.stdout + "\n" + p.stderr
log = os.path.join(os.path.dirname(os.path.abspath(gen)), "..", "_logs")
os.makedirs(log, exist_ok=True)
open(os.path.join(log, os.path.basename(gen) + ".log"), "w", encoding="utf-8").write(out)
bad = [l for l in out.splitlines() if "Traceback" in l or l.startswith("Error") or "Error:" in l and "Python" in l]
for l in out.splitlines():
    if l.startswith(("ITEM", "WARN", "NOTE")) or marker in l:
        print(l)
ok = (marker in out) and not bad and p.returncode == 0
if bad:
    print("\n".join(out.splitlines()[-40:]))
print(f"RUN {'OK' if ok else 'FAIL'} rc={p.returncode} marker={'yes' if marker in out else 'no'} errors={len(bad)} {time.time()-t0:.0f}s")
sys.exit(0 if ok else 1)
