"""Render canonical authored catalogs; never replay legacy generators or game tests."""
from pathlib import Path
import subprocess,sys
root=Path(__file__).resolve().parent
steps=['build_skill_book.py','publish_consolidated.py']
if (root/'data/terrain_fit.json').exists():steps+=['review_terrain_fit.py','publish_terrain_fit.py']
steps+=['build_visual_world_atlas.py','review_consolidated_design.py','validate_design.py']
for name in steps:
    print('Rendering/checking '+name,flush=True)
    subprocess.run([sys.executable,'-X','utf8',str(root/name)],cwd=root,check=True)
