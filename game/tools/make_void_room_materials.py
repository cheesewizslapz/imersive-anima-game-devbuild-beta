#!/usr/bin/env python3
"""Writes the void room's glass materials (materials/void_room_*.tres) from the three void glass colourways
(voidroom, Oct 12, 2026). Run: python3 tools/make_void_room_materials.py  (from the project folder).
Differences from the test materials: a dark painted sky in the reflection (the room has no sky), no ink outline in
Next Pass (a big wall needs no outline and it would double the draw calls), and pattern_scale tuned per surface (round 1) / one room material (round 2)."""
INDIGO = {"node_color": "Color(1, 0.62, 0.25, 1)", "core_line_color": "Color(0.55, 0.42, 0.32, 1)"}
VIOLET = {"nebula_a": "Color(0.22, 0.04, 0.42, 1)", "nebula_b": "Color(0.36, 0.06, 0.32, 1)", "star_tint": "Color(1, 0.78, 1, 1)",
          "rim_color": "Color(0.78, 0.42, 1, 1)", "node_color": "Color(0.9, 0.42, 1, 1)", "core_line_color": "Color(0.5, 0.3, 0.72, 1)"}
TEAL = {"nebula_a": "Color(0.02, 0.12, 0.32, 1)", "nebula_b": "Color(0.03, 0.44, 0.5, 1)", "star_tint": "Color(0.7, 1, 1, 1)",
        "rim_color": "Color(0.35, 0.9, 1, 1)", "node_color": "Color(0.3, 1, 0.78, 1)", "core_line_color": "Color(0.25, 0.55, 0.6, 1)"}
ROOM_SKY = {"sky_top": "Color(0.02, 0.025, 0.07, 1)", "sky_horizon": "Color(0.09, 0.12, 0.28, 1)", "sky_ground": "Color(0.008, 0.008, 0.016, 1)",
            "reflection": "0.45", "rim_glow": "0.45"}
# name: (palette, pattern_scale, extra)
SET = {
    # round 2: ONE material for every hall surface (walls, floor ring, ceiling, boss step): room space (space_mode 1), one palette,
    # one pattern_scale and one lattice strength, so the space reads as one piece. The lattice (core) is faint: it is there so its
    # lines can be seen running across the corners, not to cover the sky.
    "room":    (INDIGO, 2.4, {"space_mode": "1", "room_parallax": "0.08", "galaxy_amount": "1.3", "detail_far": "80.0", "core_amount": "0.09",
                              "core_fill": "0.14", "star_amount": "1.9", "room_vortex": "Vector3(17, 3, 0)", "room_eye_cap": "0.6", "rim_glow": "0.12",
                              "floor_lattice": "0.35", "floor_radius": "12.0"}),
    # the accents keep object space: slim pillars in their own colours, and the doors
    "indigo":  (INDIGO, 1.0, {"core_fill": "0.14", "eye_soft": "1.0"}),
    "violet":  (VIOLET, 1.0, {"core_fill": "0.14", "eye_soft": "1.0"}),
    "teal":    (TEAL,   1.0, {"core_fill": "0.14", "eye_soft": "1.0"}),
}
for name, (pal, scale, extra) in SET.items():
    p = {"toon_spec_amount": "1.4", "toon_spec_size": "0.06", "toon_rim_amount": "0.2"}
    p.update(ROOM_SKY); p.update(pal); p["pattern_scale"] = str(scale)
    p.update(extra)
    out = ['[gd_resource type="ShaderMaterial" load_steps=2 format=3]', '',
           '[ext_resource type="Shader" path="res://shaders/materials/void_glass.gdshader" id="1_void"]', '', '[resource]',
           'resource_name = "%s"' % ("void_room" if name == "room" else "void_room_" + name), 'shader = ExtResource("1_void")']
    out += ["shader_parameter/%s = %s" % (k, v) for k, v in p.items()]
    open("materials/%s.tres" % ("void_room" if name == "room" else "void_room_" + name), "w").write("\n".join(out) + "\n")
print("wrote", len(SET), "materials")
