# Terrain geometry and historical viewer corrections

October 16, 2026. Whole autonomy rebuild: **not ready**. A geometric line is not a sighting, recognition, attention or knowledge.

`terrain_sight.py` checks a ray against the generated land's surface, including represented ice height. The surface is bilinear between cell centres. Each interval is checked at its quadratic maximum; checking only regularly spaced samples could miss an intervening peak. Outside the represented mesh is unknown, not clear sight or a physical wall.

Eye height and curvature treatment must be explicit. A supplied positive radius enables a parabolic curvature approximation; `None` explicitly selects a planar diagnostic. There is no universal viewing-distance cutoff, assigned eye height or automatic identification range. This is a declared geometric model, not evidence for a complete visual system. Vegetation, built objects, water optics, illumination, refraction, field of view, acuity, recognition and cognitive attention remain missing.

The physical-session adapter uses the represented body's location. Merely asking about geometry does not write an observation, refresh a person's map, grant an object's identity or call their controller. Subsequent movement uses the actual partial position as the ray origin, not the centre of the current resource cell.

The terrain stage passed 59 focused checks. Its full suite passed **273 tests, 1 skipped, 2 existing warnings in 202.43 seconds**. Results, source snapshot and geometry examples are under `../out/autonomy-audit-2026-10-16/terrain-sight/`. The stage's post-suite changes were limited to viewer labels/status and the viewer-builder CLI; these were checked separately. Later source changes have their own stage records.

## Prevent historical playback from claiming current autonomy

The root `anima_living_world.html` is a saved older game-map recording. Its header and description now identify it as historical and remove the claim that everything was decided independently. The embedded recording's SHA-256 is unchanged; the original complete HTML is backed up. Existing older `out/` viewers and the remote Claude artifact were not edited.

`build_viewer.py` now builds from an explicit recording/output path using this checkout's exporter, including when invoked from a different directory. It no longer depends on a Claude cloud path. Current viewer status is derived from the supported recorded mode: nature-only, legacy-diagnostic, or unverified historical material. An arbitrary status string cannot bless the recording as an autonomous rebuild.

Recorded manual checks cover the header structure, unchanged embedded data, command-line path and status derivation. No browser visual inspection is claimed. Display labels prevent misleading interpretation; they do not fix the old simulation's decision rules.
