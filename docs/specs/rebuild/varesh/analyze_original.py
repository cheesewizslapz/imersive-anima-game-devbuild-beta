"""Measure the existing licensed source mesh without modifying it."""
import bpy

obj = bpy.data.objects["SK_Varesh_Sculpt"]
points = [v.co for v in obj.data.vertices]
for i in range(0, 13):
    y = 0.25 + 0.025 * i
    band = [p for p in points if abs(p.y - y) < 0.006 and p.z > 0.3]
    if band:
        print("BAND", round(y, 3), "n", len(band), "xmin", round(min(p.x for p in band), 3), "xmax", round(max(p.x for p in band), 3), "zmin", round(min(p.z for p in band), 3), "zmax", round(max(p.z for p in band), 3), flush=True)
print("DONE", flush=True)
