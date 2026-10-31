"""Background-only review of a saved mesh; never writes a blend or edits geometry.

Run with Blender --background --factory-startup --disable-autoexec --python-exit-code 1
--python review_saved_mesh.py -- --source INPUT.blend --object NAME --output NEW_DIR.
Views are axis labels, not anatomical labels. Unsaved desktop edits are not visible.
"""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import bpy
from mathutils import Vector


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def main():
    started = time.perf_counter()
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--object", required=True)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--center", nargs=3, type=float)
    parser.add_argument("--ortho-scale", type=float)
    args = parser.parse_args(sys.argv[sys.argv.index("--") + 1:])
    if not bpy.app.background:
        raise RuntimeError("Only run in a separate background Blender process")
    source = args.source.resolve(strict=True)
    output = args.output.resolve()
    if source.suffix.lower() != ".blend" or output.exists():
        raise ValueError("Require a blend source and a new output directory")
    before = digest(source)
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
    original = bpy.data.objects.get(args.object)
    if original is None or original.type != "MESH":
        raise ValueError("Named mesh not found")
    if original.mode == "EDIT":
        original.update_from_editmode()
    evaluated = original.evaluated_get(bpy.context.evaluated_depsgraph_get())
    # Review only a detached evaluated copy, independent of hidden collections/local view.
    mesh = bpy.data.meshes.new_from_object(evaluated)
    scene = bpy.data.scenes.new("OFFSCREEN_REVIEW_ONLY")
    obj = bpy.data.objects.new("REVIEW_MESH", mesh)
    obj.matrix_world = original.matrix_world.copy()
    scene.collection.objects.link(obj)
    corners = [obj.matrix_world @ Vector(corner) for corner in evaluated.bound_box]
    center = sum(corners, Vector()) / 8
    if args.center is not None:
        center = Vector(args.center)
    radius = max((point - center).length for point in corners)
    if radius <= 0 or not mesh.vertices:
        raise ValueError("Empty or degenerate mesh bounds")
    if args.ortho_scale is not None and args.ortho_scale <= 0:
        raise ValueError("Scale must be positive")
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.resolution_x = scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "SINGLE"
    scene.display.shading.single_color = (0.62, 0.62, 0.62)
    scene.display.shading.show_cavity = True
    scene.display.shading.background_type = "WORLD"
    scene.world = bpy.data.worlds.new("REVIEW_WORLD")
    scene.world.color = (0.035, 0.035, 0.035)
    cam_data = bpy.data.cameras.new("REVIEW_CAMERA")
    camera = bpy.data.objects.new("REVIEW_CAMERA", cam_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    cam_data.type = "ORTHO"
    cam_data.clip_start, cam_data.clip_end = radius * 0.01, radius * 20
    output.mkdir(parents=True, exist_ok=False)
    views = []
    for name, direction in [("along_minus_y", (0, -1, 0)),
                            ("along_minus_x", (-1, 0, 0)),
                            ("along_plus_z", (0, 0, 1)),
                            ("oblique", (-1.4, 1.7, 1.0)),
                            ("along_plus_y", (0, 1, 0)),
                            ("along_minus_z", (0, 0, -1))]:
        tick = time.perf_counter()
        camera.location = center + Vector(direction).normalized() * radius * 4
        camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
        rotation = camera.rotation_euler.to_quaternion().inverted()
        projected = [rotation @ (point - center) for point in corners]
        spans = [max(p[i] for p in projected) - min(p[i] for p in projected) for i in (0, 1)]
        cam_data.ortho_scale = args.ortho_scale or max(spans) * 1.25
        scene.render.filepath = str(output / (name + ".png"))
        bpy.ops.render.render(write_still=True, scene=scene.name)
        views.append({"file": name + ".png", "seconds": round(time.perf_counter() - tick, 3),
                      "camera": list(camera.location), "ortho_scale": cam_data.ortho_scale})
    after = digest(source)
    if before != after:
        raise RuntimeError("Source changed during review")
    report = {"source_filename": source.name, "object": args.object,
              "source_sha256_before": before, "source_sha256_after": after,
              "source_unchanged": True, "blender": bpy.app.version_string,
              "vertices": len(mesh.vertices), "faces": len(mesh.polygons),
              "saved_file_only": True, "views": views,
              "elapsed_seconds": round(time.perf_counter() - started, 3)}
    (output / "review.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("DONE OFFSCREEN_REVIEW", json.dumps(report), flush=True)


if __name__ == "__main__":
    main()
