// Anima world toon light (Claude, Oct 11, 2026): flat light bands for the ground, water and grass.
// Same idea as look/anima_toon/toon_light.gdshaderinc (half-lambert split into bands, cool tinted shadow),
// copied here so the world shaders do not depend on it, and WITHOUT fwidth(): fwidth is unreliable inside
// light(), so the band edge width is a fixed amount of light instead of a pixel count.

uniform int toon_bands : hint_range(2, 6) = 2;                          // 2 = classic lit / shadow split
uniform float toon_band_offset : hint_range(-0.5, 0.5) = 0.0;           // moves where the shadow edge falls
uniform float toon_band_edge : hint_range(0.001, 0.2) = 0.02;           // edge width (share of the light range)
uniform float toon_shadow_floor : hint_range(0.0, 1.0) = 0.5;           // how dark the shadow band is
uniform vec3 toon_shadow_tint : source_color = vec3(0.66, 0.70, 0.95);  // shadow colour (cool, anime-style)

// Banded 0..1 light level. Cast shadows darken before banding, so they become clean bands too.
float aw_toon_level(vec3 normal, vec3 light_dir, float attenuation) {
	float ndl = dot(normal, light_dir) * 0.5 + 0.5;
	float lit = clamp(ndl * attenuation + toon_band_offset, 0.0, 1.0);
	float bands = float(toon_bands);
	float b = min(lit * bands, bands - 0.0001);
	float i = floor(b);
	float w = clamp(toon_band_edge * bands, 0.0005, 0.9);
	return clamp((i + smoothstep(1.0 - w, 1.0, fract(b))) / (bands - 1.0), 0.0, 1.0);
}

// is_directional: pass LIGHT_IS_DIRECTIONAL. The sun keeps the full shadow floor (its shadow side is the sky's
// fill). A lamp's floor fades with its attenuation, so its pool of light fades to nothing at the edge of its
// range. (Without this a lamp lit everything in the screen tiles it touched, which showed as blocky
// stair-stepped patches on the ground at night: Claude, Oct 11 fix, same as the toon kit's.)
vec3 aw_toon_diffuse(vec3 normal, vec3 light_dir, float attenuation, vec3 light_color, bool is_directional) {
	float level = aw_toon_level(normal, light_dir, attenuation);
	float floor_amount = toon_shadow_floor;
	if (!is_directional) {
		float w = max(toon_band_edge, 0.0001);
		float facing = smoothstep(-w, w, dot(normal, light_dir));
		floor_amount *= clamp(attenuation, 0.0, 1.0) * facing;
		level *= step(0.0001, attenuation);
	}
	vec3 shade = mix(toon_shadow_tint * floor_amount, vec3(1.0), level);
	return shade * light_color / PI;
}
