# Making lights and 3D holograms look real (research, 2026-10-12)

For Mother Sentinel's LEDs, eyes, teal band, glass tubes, reactor core and the crown hologram beam. The same two recipes can be reused later for holograms, signs and glowing parts in the game.

## Why the current beam looks fake
- It is a solid, evenly coloured cone, with no fade at its edges or along its length.
- It has a hard outline where it meets the lens.
- Nothing moves inside it, and it doesn't light anything around it.
- Real beams and holograms are mostly empty space with light in it.

## Recipe A — glowing lights (LEDs, eyes, band, tubes)
1. **Hot core.** The centre is close to white and the colour gets more saturated toward the edges. Facing you = white-hot; at grazing angles = full red or teal.
2. **Much brighter than everything else.** Emission strength well above 1 (HDR), with the bloom threshold set above normal lit surfaces, so only real lights bloom. If unwanted things bloom, the lights aren't bright enough compared to the scene (McCurdy).
3. **Desaturate toward white, don't clip.** Use AgX tonemapping. Saturated colours (pure red) have low luminance, so they need more strength to bloom than teal does.
4. **Glow doesn't light anything by itself.** In EEVEE and Godot, an emissive surface only brightens itself. Put a small real light (omni/point) at each strong glow to cast colour onto the nearby metal. In Godot, keep this to roughly 6–8 lights (eyes, core, band, crown, bay tubes).
5. **Housing.** Recess every light behind glass or a bezel with a dark lip. Glow sitting flush on the surface reads like a sticker.
6. **Reflections.** Glossy metal nearby plus screen-space reflections let the glow show up on her shell.
7. **Small life.** Slow, slightly irregular pulses and per-LED offsets. Never fully uniform.

## Recipe B — hologram beam and holo objects
1. **Unshaded, additive or translucent, no depth write, two-sided.**
2. **Edge fade by view angle** (fresnel / reflection vector), so the silhouette is soft, not a hard cone outline.
3. **Length gradient.** Bright at the emitter and fading to nothing at the far end. Fade both ends.
4. **Depth/proximity fade** where it meets the lens or the camera, so there's no hard intersection line.
5. **Moving noise and dust.** A slow panning noise in the opacity, plus a few drifting particle motes.
6. **Scanlines, flicker and glitch** on the projected object: two scrolling bands, flicker clamped so it never goes fully dark, rare small glitches.
7. **Fresnel rim** on the projected object, with a brighter edge colour.
8. **Project something.** The beam should end in content (a slowly turning glyph ring or a small data shape), not empty air.
9. **A real light at the emitter.**

## Where to build it
- Blender's custom shader nodes don't travel through GLB into Godot. GLB only carries basic colour plus emission.
- So the real hologram and hot-LED looks must be **Godot shaders**: one `holo.gdshader` and one `hot_light.gdshader`.
- Blender's job is the bezels, recesses, emission strengths and mesh UVs (the beam needs clean cylinder UVs for the length gradient).
- Blender previews of holograms are throwaway.

## Cost and performance
- Free; no paid assets needed.
- An additive cone and a few particles are cheap.
- Each real light costs some GPU; a handful is fine on Forward+.
- In light mode (gl_compatibility), glow still works and volumetrics drop out.

## Lock-in
None. The shaders are small, our own, and reusable.

## Sources
- Don McCurdy, Emission and bloom — https://www.donmccurdy.com/2024/04/27/emission-and-bloom/
- Godot Shaders, SciFi Hologram (MIT) — https://godotshaders.com/shader/scifi-hologram/
- Katsbits, EEVEE and light-emitting materials — https://www.katsbits.com/codex/?p=8901
- Epic UDK, Volumetric Light Beam tutorial — https://docs.unrealengine.com/udk/Three/VolumetricLightbeamTutorial.html
