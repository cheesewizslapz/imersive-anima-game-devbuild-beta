#!/bin/bash
# import_characters.sh: the one-step job for plugging in characters, weapons and effects (avatar helper, Oct 11, 2026;
# any number of characters: picker_grid, Oct 11).
# usage: tools/characters/import_characters.sh <godot binary | -> [project folder] [build folder]   (- = copy + records only)
# 1) copies whatever the model helpers have delivered (if the build folder exists):
#      <build>/char_*/out/<id>.glb              -> res://assets/characters/<id>/<id>.glb   (every one found, any number;
#                                                  *_anims.glb clip tests are skipped; ids are lowercase a-z 0-9 _)
#      <build>/char_*/out/<id>.json             -> res://assets/characters/<id>/<id>_model.json
#      <build>/char_*/out/<id>_card.png or <id>.png -> res://assets/characters/cards/<id>_card.png
#      <build>/armoury/out/*.glb                -> res://assets/characters/weapons/
#      <build>/armoury/out/fx/                  -> res://assets/characters/fx/   (copied as is, never edited)
# 2) writes a default record data/characters/<id>.json for any copied id that has none yet (height and card from
#    the json beside the GLB when present, status "test") and lists it in index.json's "assets" group; existing
#    records are never changed. 3) writes the retarget import settings (BoneMap, SkeletonProfileHumanoid),
#    4) imports, 5) saves the animation libraries and prints checks. A record whose model file is missing plays
#    as the tinted stand-in body.
G="${1:-godot}"
P="${2:-$(cd "$(dirname "$0")/../.." && pwd)}"
B="${3:-/tmp/claude-0/-home-claude-anima-hub/34fa1130-0b7f-5ff9-884a-94a70e995f3e/scratchpad/build}"
NEW_IDS=()
if [ -d "$B" ]; then
  for f in "$B"/char_*/out/*.glb; do
    [ -f "$f" ] || continue
    id=$(basename "$f" .glb)
    case "$id" in *_anims) continue ;; esac
    if ! [[ "$id" =~ ^[a-z0-9_]+$ ]]; then echo "skipped $f (ids are lowercase letters, digits and _)"; continue; fi
    out=$(dirname "$f")
    mkdir -p "$P/assets/characters/$id"
    if ! cmp -s "$f" "$P/assets/characters/$id/$id.glb"; then cp "$f" "$P/assets/characters/$id/$id.glb"; echo "copied $id.glb"; fi
    [ -f "$out/$id.json" ] && cp "$out/$id.json" "$P/assets/characters/$id/${id}_model.json"
    for pic in "$out/${id}_card.png" "$out/$id.png"; do
      if [ -f "$pic" ]; then
        mkdir -p "$P/assets/characters/cards"
        cmp -s "$pic" "$P/assets/characters/cards/${id}_card.png" || cp "$pic" "$P/assets/characters/cards/${id}_card.png"
        break
      fi
    done
    NEW_IDS+=("$id")
  done
  if ls "$B"/armoury/out/*.glb >/dev/null 2>&1; then
    mkdir -p "$P/assets/characters/weapons"
    for f in "$B"/armoury/out/*.glb; do
      n=$(basename "$f")
      if ! cmp -s "$f" "$P/assets/characters/weapons/$n"; then cp "$f" "$P/assets/characters/weapons/$n"; echo "copied weapon $n"; fi
    done
  fi
  if ls "$B"/armoury/out/fx/*.tscn >/dev/null 2>&1; then
    mkdir -p "$P/assets/characters/fx"
    cp -r "$B"/armoury/out/fx/. "$P/assets/characters/fx/"
    echo "copied fx: $(ls "$P/assets/characters/fx" | grep -c tscn) scenes"
  fi
fi
if [ ${#NEW_IDS[@]} -gt 0 ]; then
  python3 -I - "$P" "${NEW_IDS[@]}" <<'PY'
import glob, json, os, sys
p, ids = sys.argv[1], sys.argv[2:]
ipath = os.path.join(p, "data/characters/index.json")
idx = json.load(open(ipath)) if os.path.exists(ipath) else {"default": ids[0], "groups": {}}
groups = idx.setdefault("groups", {})
if "characters" in idx:   # the old flat list = playable
    groups.setdefault("playable", idx.pop("characters"))
groups.setdefault("playable", [])
groups.setdefault("assets", [])
listed = set(groups["playable"]) | set(groups["assets"])
wrote = 0
for i in ids:
    rpath = os.path.join(p, "data/characters/%s.json" % i)
    if not os.path.exists(rpath):
        meta = {}
        mp = os.path.join(p, "assets/characters/%s/%s_model.json" % (i, i))
        if os.path.exists(mp):
            try:
                meta = json.load(open(mp))
            except ValueError:
                meta = {}
        try:
            h = float(meta.get("height_m") or 1.8)
        except (TypeError, ValueError):
            h = 1.8
        c = meta.get("card", "")
        card = ""
        if os.path.exists(os.path.join(p, "assets/characters/cards/%s_card.png" % i)):
            card = "res://assets/characters/cards/%s_card.png" % i
        elif isinstance(c, str) and c.startswith("res://"):
            card = c
        elif isinstance(c, int) or (isinstance(c, str) and c.isdigit()):
            hits = sorted(glob.glob(os.path.join(p, "assets/characters/cards/card_%02d_*.png" % int(c))))
            card = "res://" + os.path.relpath(hits[0], p) if hits else ""
        rec = {
            "id": i, "name": i, "title": "", "card": card,
            "source_sheet": str(meta.get("source_sheet", os.path.basename(card) if card else "")),
            "status": "test", "height_m": round(h, 3), "tags": [],
            "model": "res://assets/characters/%s/%s.glb" % (i, i), "scale": 1.0,
            "capsule": {"radius": round(min(max(h * 0.19, 0.2), 2.0), 3), "height": round(h * 0.95, 3)},
            "eye_height": round(h * 0.9, 3), "camera_scale": round(min(max(h / 1.75, 0.6), 5.0), 3),
            "fits_indoors": h < 4.5,
        }
        os.makedirs(os.path.dirname(rpath), exist_ok=True)
        with open(rpath, "w") as fh:
            json.dump(rec, fh, indent=1)
        wrote += 1
        print("wrote record data/characters/%s.json (%.2f m, card %s)" % (i, h, card or "none"))
    if i not in listed:
        groups["assets"].append(i)
        listed.add(i)
        print("listed %s in the assets group" % i)
with open(ipath, "w") as fh:
    json.dump(idx, fh, indent=1)
print("CHARRECORDS %d ids seen, %d new records, %d listed" % (len(ids), wrote, len(listed)))
PY
fi
[ "$G" = "-" ] && exit 0
"$G" --headless --path "$P" --script res://tools/characters/setup_characters.gd -- --prepare 2>&1 | grep -E "CHARSETUP|ERROR|SCRIPT"
"$G" --headless --path "$P" --import 2>&1 | grep -E "ERROR|SCRIPT ERROR" | grep -v "Condition \"!" | head -20
"$G" --headless --path "$P" --script res://tools/characters/setup_characters.gd -- --extract 2>&1 | grep -E "CHARSETUP|ERROR|SCRIPT"
