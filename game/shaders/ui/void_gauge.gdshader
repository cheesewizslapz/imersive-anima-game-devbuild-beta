// The void gauge (world-build, Oct 14, 2026): the loading screen's progress bar, in the void glass style
// (Tyler: "animate the percent gauge as well in a cool way that fits our style"). Drawn on one ColorRect:
//   - a rounded glass track with a dark rim and a faint lattice of tick marks
//   - the fill: void energy flowing toward the leading edge (indigo -> teal nebula with stars streaming along)
//   - a crystal node riding the leading edge, pulsing, with a soft glow ahead of it
//   - a shine that sweeps along the filled part every couple of seconds
//   - when it reaches 100% the whole fill flares once (one pulse, capped; never white)
shader_type canvas_item;

uniform float value : hint_range(0.0, 1.0) = 0.0;
uniform float size_x = 600.0;          // the rect's size in pixels (set by the script)
uniform float size_y = 26.0;
uniform float flare : hint_range(0.0, 1.0) = 0.0;
uniform vec3 col_a : source_color = vec3(0.30, 0.18, 0.75);
uniform vec3 col_b : source_color = vec3(0.20, 0.72, 0.85);
uniform vec3 node_col : source_color = vec3(0.55, 0.97, 1.0);
uniform vec3 rim_col : source_color = vec3(0.36, 0.29, 0.62);

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.07; a *= 0.5; } return v; }

// signed distance to a rounded box (pixels)
float sd_round(vec2 p, vec2 half_size, float r) { vec2 q = abs(p) - half_size + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }

void fragment() {
	vec2 px = UV * vec2(size_x, size_y);
	vec2 c = vec2(size_x, size_y) * 0.5;
	float r = size_y * 0.5;
	float d = sd_round(px - c, c, r);
	float inside = 1.0 - smoothstep(-1.0, 0.5, d);
	// track: dark glass with a rim and faint ticks
	vec3 col = vec3(0.025, 0.02, 0.055);
	float rim = smoothstep(-2.5, -1.0, d) * inside;
	float ticks = step(0.92, fract(UV.x * 20.0)) * 0.08 * (1.0 - step(value, UV.x));
	col += vec3(0.25, 0.28, 0.5) * ticks;
	// fill
	float fill_end = value * size_x;
	float in_fill = 1.0 - smoothstep(fill_end - 1.5, fill_end + 0.5, px.x);
	float t = TIME;
	vec2 q = vec2(px.x / size_y * 0.9 - t * 1.6, px.y / size_y * 1.4);   // flows toward the leading edge
	float n = fbm(q + vec2(fbm(q * 0.7 + t * 0.4), 0.0));
	vec3 energy = mix(col_a, col_b, smoothstep(0.25, 0.85, n * 0.7 + UV.x * 0.5));
	energy *= 0.55 + 0.6 * n;
	// stars streaming along the fill
	vec2 sg = vec2(px.x * 0.25 - t * 40.0, px.y * 0.6);
	vec2 gi = floor(sg / 6.0); vec2 gf = fract(sg / 6.0);
	float h = hash(gi);
	float star = (h > 0.86) ? smoothstep(0.18, 0.0, length(gf - vec2(0.5))) : 0.0;
	energy += vec3(0.8, 0.9, 1.0) * star * 0.8;
	// a shine sweeping along the filled part
	float sweep = fract(t * 0.45);
	float sh = exp(-pow((px.x / max(fill_end, 1.0) - sweep) * 9.0, 2.0)) * 0.35;
	energy += mix(col_b, vec3(0.9), 0.3) * sh;
	// top highlight (glass)
	energy += vec3(0.6, 0.7, 1.0) * smoothstep(0.45, 0.0, UV.y) * 0.12;
	col = mix(col, energy, in_fill * step(0.001, value));
	// the crystal node riding the leading edge, and its glow ahead
	float pulse = 0.75 + 0.25 * sin(t * 6.0);
	float nd = length((px - vec2(fill_end, c.y)) / vec2(1.0, 1.0));
	float node = smoothstep(r * 0.55, r * 0.15, nd) * step(0.002, value) * step(value, 0.999);
	float glow = exp(-nd / (r * 1.6)) * 0.5 * pulse * step(0.002, value);
	col += node_col * (node * 0.9 + glow * 0.5);
	// the flare at 100%
	col += mix(col_a, col_b, 0.6) * flare * 0.6 * inside;
	// rim drawn last
	col = mix(col, rim_col * (0.9 + 0.3 * sin(t * 1.3 + UV.x * 6.0)), rim * 0.85);
	float a = inside + glow * 0.6 * (1.0 - inside);
	COLOR = vec4(min(col, vec3(0.93)), clamp(a, 0.0, 1.0));
}
