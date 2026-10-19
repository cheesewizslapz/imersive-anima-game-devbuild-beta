# Claude Code status line: branch, model and current task progress.
# Reads the session JSON on stdin; task progress comes from .claude/task-progress.json
# ({"task": "...", "step": 2, "total": 7, "label": "...", "state": "running|blocked|done"}).
import json
import pathlib
import subprocess
import sys

try:
    data = json.load(sys.stdin)
except Exception:
    data = {}

root = pathlib.Path(data.get("workspace", {}).get("current_dir") or ".")
model = data.get("model", {}).get("display_name", "")

try:
    branch = subprocess.run(
        ["git", "-C", str(root), "branch", "--show-current"],
        capture_output=True, text=True, timeout=2,
    ).stdout.strip() or "detached"
except Exception:
    branch = "?"

import time

now = time.time()
try:
    act = json.loads((root / ".claude" / "activity.json").read_text(encoding="utf-8"))
except Exception:
    act = {}
try:
    p = json.loads((root / ".claude" / "task-progress.json").read_text(encoding="utf-8"))
except Exception:
    p = {}

quiet = now - act.get("last_busy", 0)
if act.get("needs_you"):
    activity = "🙋 WAITING ON YOU"
elif p.get("state") == "blocked":
    activity = "🙋 BLOCKED, needs you"
elif quiet < 45:
    spinner = "◐◓◑◒"[int(now) % 4]
    tool = act.get("last_tool")
    activity = f"🧠 {spinner} working" + (f" ({tool})" if tool else "")
elif p.get("state") == "running":
    activity = f"⏳ background agent running (quiet {int(quiet // 60)}m)"
else:
    activity = "💤 idle, your turn"

parts = [activity, f"🌿 {branch}"]

if p:
    try:
        step, total = int(p.get("step", 0)), max(int(p.get("total", 1)), 1)
        filled = round(10 * step / total)
        icon = {"blocked": "⛔", "done": "✅"}.get(p.get("state"), "📋")
        parts.append(
            f"{icon} {p.get('task', 'task')} {step}/{total} "
            f"{'▓' * filled}{'░' * (10 - filled)} {p.get('label', '')}".rstrip()
        )
    except Exception:
        pass

if model:
    parts.append(f"🤖 {model}")

sys.stdout.reconfigure(encoding="utf-8")
print("  │  ".join(parts))
