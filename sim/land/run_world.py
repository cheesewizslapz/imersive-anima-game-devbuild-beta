"""Generate a full world and render it. Usage: python3 -m land.run_world SEED [OUTDIR]"""
import json, sys, time
from land.config import WorldSpec
from land.world import build_world
from land.render import render_map, render_layers

seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
out = sys.argv[2] if len(sys.argv) > 2 else "out"
w = build_world(WorldSpec(seed=seed))
s = time.perf_counter()
render_map(w, f"{out}/world_{seed}.png", 2048, "light")
print(f"render {time.perf_counter()-s:.1f}s")
summ = w.summary()
summ["setting_keys"] = sorted(k for k in w.terrain.setting if not hasattr(w.terrain.setting[k], "shape"))
print(json.dumps(summ, indent=1, default=str))
