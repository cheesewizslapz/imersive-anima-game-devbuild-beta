// Anima world noise (Claude, Oct 11, 2026): small, texture-free noise helpers shared by the sky, water,
// terrain and grass shaders. No uniforms in here, so any shader type (sky or spatial) can include it.
// "Value noise" = random numbers on a grid, smoothly blended in between: cheap and good for painted patches.

// Hashes: turn a coordinate into a repeatable random number 0..1 (no sin(), so it stays stable on all GPUs).
float aw_hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float aw_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float aw_hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 aw_hash31(float p) {
	vec3 p3 = fract(vec3(p) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xxy + p3.yzz) * p3.zyx);
}

vec3 aw_hash33(vec3 p3) {
	p3 = fract(p3 * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yxz + 33.33);
	return fract((p3.xxy + p3.yxx) * p3.zyx);
}

// 1D value noise, 0..1.
float aw_vnoise1(float x) {
	float i = floor(x);
	float f = fract(x);
	float u = f * f * (3.0 - 2.0 * f);
	return mix(aw_hash11(i), aw_hash11(i + 1.0), u);
}

// 2D value noise, 0..1.
float aw_vnoise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = aw_hash12(i);
	float b = aw_hash12(i + vec2(1.0, 0.0));
	float c = aw_hash12(i + vec2(0.0, 1.0));
	float d = aw_hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// 3D value noise, 0..1 (for round worlds, where a flat 2D map would pinch at the poles).
float aw_vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = aw_hash13(i);
	float n100 = aw_hash13(i + vec3(1.0, 0.0, 0.0));
	float n010 = aw_hash13(i + vec3(0.0, 1.0, 0.0));
	float n110 = aw_hash13(i + vec3(1.0, 1.0, 0.0));
	float n001 = aw_hash13(i + vec3(0.0, 0.0, 1.0));
	float n101 = aw_hash13(i + vec3(1.0, 0.0, 1.0));
	float n011 = aw_hash13(i + vec3(0.0, 1.0, 1.0));
	float n111 = aw_hash13(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
			mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y), u.z);
}

// Two octaves (a big shape plus a smaller wobble), 0..1. Enough for painted blotches.
float aw_fbm2(vec2 p) {
	return aw_vnoise2(p) * 0.67 + aw_vnoise2(p * 2.13 + vec2(17.1, 3.7)) * 0.33;
}

float aw_fbm3(vec3 p) {
	return aw_vnoise3(p) * 0.67 + aw_vnoise3(p * 2.13 + vec3(17.1, 3.7, 9.2)) * 0.33;
}

// A crisp step with a one-pixel soft edge (anti-aliased). `fw` is fwidth(x) from the fragment stage.
float aw_aastep(float edge, float x, float fw) {
	float w = max(fw, 0.00001);
	return clamp((x - edge) / w + 0.5, 0.0, 1.0);
}

// The painted ground tone used by the terrain AND the grass, so blades match the patch they grow on.
// Returns 0 (dark patch), 1 (base) or 2 (light patch); blended over one pixel when fw > 0.
float aw_ground_tone_noise(vec2 xz, float patch_scale) {
	return aw_fbm2(xz * patch_scale + vec2(41.0, 7.0));
}
