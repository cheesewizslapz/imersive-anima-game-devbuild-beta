"""Compare a saved sculpt with its source by vertex index; read only."""
import bpy
import os

source = bpy.data.objects["SK_Varesh_Sculpt"]
candidate_path = os.path.join(os.environ["TEMP"], "varesh-guided-sculpt-01", "guided_sculpt_01.blend")
with bpy.data.libraries.load(candidate_path) as (files, chosen):
    chosen.objects = ["SK_Varesh_Sculpt"]
candidate = chosen.objects[0]
if len(source.data.vertices) != len(candidate.data.vertices):
    raise RuntimeError("Different topology: index comparison invalid")
moved = []
for old, new in zip(source.data.vertices, candidate.data.vertices):
    distance = (old.co - new.co).length
    if distance > 0.0001:
        moved.append((distance, old.co.copy(), new.co.copy()))
print("MOVED_VERTICES", len(moved), flush=True)
for distance, old, new in sorted(moved, key=lambda item: item[0], reverse=True)[:3]:
    print("MAX", round(distance, 6), tuple(round(n, 4) for n in old), tuple(round(n, 4) for n in new), flush=True)
print("DONE", flush=True)
