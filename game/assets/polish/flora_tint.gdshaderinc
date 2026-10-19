// Canopy colour variety (hub_polish, Oct 11, 2026). Every tree drawn by a MultiMesh gets its own crown
// colour, picked from a hash of where it stands, so the jungle seen from above is no longer one green.
// No extra draw calls: the same mesh and material, only the leaf colours change per tree.
// Only "leafy" colours change (green clearly above red and blue): bark, glows, mushroom caps stay as they are.
// The palette keeps each part's light/dark (deep and mid canopy keep their relation).

uniform float tint_amount : hint_range(0.0, 1.0) = 1.0;      // 0 = every tree keeps its own green
uniform float tint_seed = 0.0;                                // change to reshuffle which tree gets which colour

// Linear colours at the brightness of the titan tree's mid canopy (luminance ~0.24).
const vec3 FT_EMERALD = vec3(0.020, 0.300, 0.130);
const vec3 FT_TEAL = vec3(0.012, 0.270, 0.235);
const vec3 FT_LIME = vec3(0.200, 0.420, 0.015);     // a little brighter than the rest: lime reads as olive when darkened
const vec3 FT_JADE = vec3(0.004, 0.225, 0.190);
const vec3 FT_MAGENTA = vec3(0.640, 0.060, 0.380);
const vec3 FT_CORAL = vec3(0.820, 0.150, 0.090);
const vec3 FT_VIOLET = vec3(0.330, 0.090, 0.640);
const float FT_REF_LUM = 0.243;

float ft_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// rgb = target colour, a = how much of it (0 = keep the model's own green). From the tree's world position.
vec4 ft_pick(vec3 origin) {
	float h = ft_hash(floor(origin.xz * 4.0) * 0.25 + vec2(tint_seed, tint_seed * 1.7));
	if (h < 0.26) return vec4(0.0);                // 26 % keep their own green
	if (h < 0.45) return vec4(FT_EMERALD, 1.0);    // 19 %
	if (h < 0.63) return vec4(FT_TEAL, 1.0);       // 18 %
	if (h < 0.81) return vec4(FT_LIME, 0.9);       // 18 %
	if (h < 0.91) return vec4(FT_JADE, 1.0);       // 10 %
	if (h < 0.95) return vec4(FT_MAGENTA, 1.0);    //  4 % flowering
	if (h < 0.98) return vec4(FT_CORAL, 1.0);      //  3 % flowering
	return vec4(FT_VIOLET, 1.0);                   //  2 % flowering
}

vec3 ft_apply(vec3 c, vec4 pick) {
	float leafy = smoothstep(0.12, 0.32, (c.g - max(c.r, c.b * 0.9)) / max(c.g, 0.001));
	float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
	vec3 target = pick.rgb * (lum / FT_REF_LUM);
	return mix(c, target, leafy * pick.a * tint_amount);
}
