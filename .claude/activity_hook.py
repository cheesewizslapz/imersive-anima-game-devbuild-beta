# Hook helper: records what Claude is doing so the status line can show
# "working" vs "waiting on you". Usage: python activity_hook.py <event>
import json
import pathlib
import sys
import time

event = sys.argv[1] if len(sys.argv) > 1 else "tool"
try:
    payload = json.load(sys.stdin)
except Exception:
    payload = {}

path = pathlib.Path(__file__).with_name("activity.json")
try:
    state = json.loads(path.read_text(encoding="utf-8"))
except Exception:
    state = {}

now = time.time()
if event == "notify":
    kind = payload.get("notification_type") or payload.get("message", "")
    state["needs_you"] = "permission" in kind or "idle" in kind or "waiting" in kind
    state["needs_you_at"] = now
elif event == "stop":
    state["main_stopped_at"] = now
else:  # prompt / tool: Claude is busy, so nothing is waiting on the user
    state["last_busy"] = now
    state["needs_you"] = False
    if event == "tool":
        state["last_tool"] = payload.get("tool_name", "")

path.write_text(json.dumps(state), encoding="utf-8")
