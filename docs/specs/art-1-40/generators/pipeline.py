"""One command per batch: generate in background Blender, post-process icons, build a review sheet.
python -I pipeline.py <family> [id,id,...]   family: materials | tools | buildings | npcs
"""
import subprocess, sys, os, glob
G = os.path.dirname(os.path.abspath(__file__))
SRCROOT = os.path.normpath(os.path.join(G, ".."))
ART = r"C:\LocalStudio\GameEngine\immersive-anima-v4.3\assets\art"
SCRATCH = os.environ.get("ART_REVIEW_DIR", os.path.join(SRCROOT, "_review"))  # review sheets; set ART_REVIEW_DIR to redirect
fam = sys.argv[1]; ids = sys.argv[2] if len(sys.argv) > 2 else ""
gens = {"materials": ("gen_materials.py", "GEN_MATERIALS_DONE", "materials_1-40.blend"),
        "tools": ("gen_tools.py", "GEN_TOOLS_DONE", "tools_1-40.blend"),
        "buildings": ("gen_buildings.py", "GEN_BUILDINGS_DONE", "buildings_1-40.blend"),
        "npcs": ("gen_npcs.py", "GEN_NPCS_DONE", "npcs_1-40.blend"),
        "env": ("gen_env.py", "GEN_ENV_DONE", "env_woodland.blend"),
        "reskin": ("gen_reskin.py", "GEN_RESKIN_DONE", "env_reskin_woodland.blend")}
gen, marker, blend = gens[fam]
raw = os.path.join(SRCROOT, "_icon_raw", fam)
# clear only this batch's raw renders so the post step does not redo old ones
os.makedirs(raw, exist_ok=True); os.makedirs(SCRATCH, exist_ok=True)
for f in glob.glob(os.path.join(raw, "*.png")):
    os.remove(f)
r = subprocess.run([sys.executable, "-I", os.path.join(G, "run_blender.py"), os.path.join(G, gen), marker, ART,
                    os.path.join(SRCROOT, blend), ids, raw])
if r.returncode:
    sys.exit(1)
ICONDIR = os.path.join(ART, "icons") if fam in ("materials", "tools") else os.path.join(SRCROOT, "_previews", fam)
subprocess.run([sys.executable, "-I", os.path.join(G, "icon_post.py"), raw, ICONDIR], check=True)
done = sorted(glob.glob(os.path.join(raw, "*.png")))
icons = [os.path.join(ICONDIR, "T_ICON_" + os.path.basename(f)) for f in done]
for i in range(0, len(icons), 24):
    subprocess.run([sys.executable, "-I", os.path.join(G, "sheet.py"), os.path.join(SCRATCH, f"sheet_{fam}_{i // 24:02d}.png"), "6", "200"] + icons[i:i + 24], check=True)
print("PIPELINE_DONE", fam, len(icons))
