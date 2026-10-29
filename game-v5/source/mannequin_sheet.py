"""Contact sheets for the grey mannequin review (run: python -I source/mannequin_sheet.py <mannequin folder>).
Reads <folder>/review/mannequin_report.json and review_poses.json (from review_mannequin.py); writes sheet_*.jpg there."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

D = Path(sys.argv[1]) / "review"
rep = json.loads((D / "mannequin_report.json").read_text())
poses = json.loads((D / "review_poses.json").read_text())
try:
    font = ImageFont.truetype("arial.ttf", 22)
    small = ImageFont.truetype("arial.ttf", 15)
except OSError:
    font = small = ImageFont.load_default()
BG = (14, 15, 17)


def tile(fn, label, w=300, h=350, warn=None):
    im = Image.open(D / fn).convert("RGB").resize((w, h), Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.rectangle((0, h - 26, w, h), fill=(0, 0, 0))
    d.text((7, h - 23), label[:40], fill=(240, 235, 225), font=small)
    if warn:
        d.rectangle((0, 0, w, 24), fill=(150, 70, 20))
        d.text((7, 4), warn[:42], fill=(255, 245, 230), font=small)
    return im


def sheet(tiles, cols, title, sub, out):
    w, h = tiles[0].size
    rows = (len(tiles) + cols - 1) // cols
    S = Image.new("RGB", (cols * w, rows * h + 82), BG)
    d = ImageDraw.Draw(S)
    d.text((10, 8), title, fill=(255, 255, 255), font=font)
    d.multiline_text((10, 36), sub, fill=(190, 185, 175), font=small, spacing=3)
    for i, t in enumerate(tiles):
        S.paste(t, ((i % cols) * w, 82 + (i // cols) * h))
    S.save(D / out, quality=90)


facts = (f"Quaternius Superhero_Male (CC0) | {rep['height_m']} m | about {rep['heads_tall']} heads (from Head-bone weights) | "
         f"{rep['tris']} tris |\n{rep['bones']} bones | max {rep['max_weights_per_vertex']} weights | 86 clips (85 unique) | "
         f"imports and plays in Godot (core tests pass)")
sheet([tile(f, f.replace("rest_", "rest, ").replace(".png", "").replace("threequarter", "3/4"), 380, 440) for f in poses["rest"]],
      3, "Grey mannequin: rest pose (orange post = 1.80 m, ticks = head units)", facts, "sheet_rest.jpg")

WEAK = {("Sword_Heavy_Combo", 65): "known: hip/glute pinch", ("Crouch_Idle", 0): "known: hip/glute bulge",
        ("Roll", 45): "known: hip/glute bulge", ("Farm_Harvest", 50): "known: neck sinks into shoulders",
        ("Fixing_Kneeling", 50): "known: neck sinks into shoulders"}
for view, vname in (("threequarter", "3/4"), ("front", "front")):
    tl = []
    for c in poses["clip"]:
        if c["view"] != view:
            continue
        key = (c["clip"], int(c["file"].split("_")[-2]))
        tl.append(tile(c["file"], c["label"], warn=WEAK.get(key)))
    sheet(tl, 6, f"Bend test 1: real frames from the animation library ({vname})",
          "Orange bars = known weak spots, accepted for now (armour covers them); not fixed.\nThe library chop is unarmed and one-handed: it is NOT the two-handed axe chop.",
          f"sheet_clips_{'34' if view == 'threequarter' else 'front'}.jpg")

tl = [tile(r["file"], f"{r['label']} ({'3/4' if r['view']=='threequarter' else 'front'})") for r in poses["rom"]]
sheet(tl, 5, "Bend test 2: range of motion (posed by geometry, not by eye)",
      "Two-handed grip and wind-up, arms overhead, torso twist 45 deg, head turn 70 deg, wrist twist. Untested in Godot (Blender renders).",
      "sheet_rom.jpg")
tl = [tile(h["file"], f"hand {h['hand']} ({'3/4' if h['view']=='threequarter' else 'front'})") for h in poses["hand"]]
sheet(tl, 6, "Hands close-up: open (rest), fist (Punch_Cross), grip (Sword_Idle)", "Five fingers, three joints each (65-bone rig).",
      "sheet_hands.jpg")
print("sheets written:", sorted(p.name for p in D.glob("sheet_*.jpg")))
