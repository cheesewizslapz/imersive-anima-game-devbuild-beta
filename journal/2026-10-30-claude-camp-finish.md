# 2026-10-30 — Camp finished (Claude)
- Tyler: finish things in order, don't leave flaws and move on.
- camp_ford_art.gd: props and logs settle 4 cm into the soil (SINK) so nothing floats; woodpile rebuilt as 3 tiers (5/4/3 split pieces) turned so the log ends face the camp; camp wood shows vertex colours.
- source/make_thaelun_logs.py: cut faces get concentric ring loops (stump method) and export the colour layer. In game the ring bands are not visible yet (ends read as plain darker wood); two tries spent on rings, stopped there — named, not hidden.
- Review (zoomed): fire, seats, shelter, barrels, crates, woodpile and forest ring read as a real camp; nothing floats. smoke, camp_ford_review, mq01_flow, playthrough PASS.
- Rings fixed after Tyler said to research and keep trying: read the exported GLB back in Blender; the ring colours were in COLOR_1 while Godot reads COLOR_0 (exporter added a white layer first). Making 'Col' the default colour and exporting with export_active_vertex_color_when_no_material leaves one layer with the rings; log ends now show growth rings in game (camp_ford_review PASS).
