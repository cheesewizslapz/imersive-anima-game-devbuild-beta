"""Give a mannequin candidate GLB the same Godot import settings (BoneMap to SkeletonProfileHumanoid, clip loop
handling) as the approved mannequin_grey.glb. Copies the [params] section; Godot regenerates uid and dest files.
Run: python -I source/make_candidate_import.py <candidate.glb filename in assets/characters/mannequin/>
"""
import os
import sys

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "characters", "mannequin")
name = sys.argv[1]
# range-of-motion test files keep the plain import (no bone renaming) so capture_rom.gd finds bones by their Blender
# names; game bodies get the BoneMap import of mannequin_grey.glb.
template = "rom/rom_nohelper.glb.import" if name.startswith("rom/") else "mannequin_grey.glb.import"
src = open(os.path.join(HERE, template), encoding="utf-8").read()
params = src[src.index("[params]"):]
out = ('[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\n\n[deps]\n\n'
       f'source_file="res://assets/characters/mannequin/{name}"\n\n' + params)
open(os.path.join(HERE, name + ".import"), "w", encoding="utf-8", newline="\n").write(out)
print("IMPORT SETTINGS WRITTEN", name + ".import")
