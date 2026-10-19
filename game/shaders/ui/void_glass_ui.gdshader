// Void glass for the HUD, round 2 "a piece of the void came with me" (world-build, Oct 14, 2026).
// The 2D cousin of shaders/materials/void_glass.gdshader, built from what The Glass Below is made of:
//   1. ONE void that follows you: the galaxy is looked up from the screen position plus the camera's turn
//      (`view`, fed by HudService), so every panel is a window onto the same sky and it slides when you look around;
//      near stars slide more than far ones (parallax), the way the dungeon's walls do.
//   2. the dungeon's lattice deep in the glass: faint dark blocks, thin conduit lines and small teal crystal nodes.
//   3. the pull comes with you: `pull` (0..1, from HudService: a hit spikes it, low health holds it) swirls the void
//      toward the screen centre and lifts the nebula; `crack` (0..1, below about a third of health) draws thin cracks.
//   4. light runs along the edges: rims drift violet <-> teal and a soft shine travels along them (capped, never white).
// What it touches: only what a panel's frame draws (dark pixels = glass, bright pixels = rims). Text, icons and bars
// are separate items. Cost: one pass per panel, one shared material.
shader_type canvas_item;

uniform vec2 view = vec2(0.0);                                   // camera turn (yaw, pitch) in turns; HudService
uniform float pull : hint_range(0.0, 1.0) = 0.0;                 // HudService
uniform float spin = 0.0;                                         // swirl angle, added up by HudService
uniform float crack : hint_range(0.0, 1.0) = 0.0;                // HudService

group_uniforms galaxy;
uniform vec3 nebula_a : source_color = vec3(0.16, 0.08, 0.42);   // void glass indigo
uniform vec3 nebula_b : source_color = vec3(0.05, 0.30, 0.55);   // void glass deep teal
uniform float nebula_amount : hint_range(0.0, 2.0) = 0.7;
uniform vec3 star_tint : source_color = vec3(0.75, 0.85, 1.0);
uniform float star_amount : hint_range(0.0, 3.0) = 1.3;
uniform float star_density : hint_range(0.0, 1.0) = 0.6;
uniform float parallax : hint_range(0.0, 3.0) = 1.0;            // how far the void slides when you turn (0 = fixed)

group_uniforms lattice;
uniform float lattice_amount : hint_range(0.0, 1.0) = 0.55;
uniform vec3 line_color : source_color = vec3(0.35, 0.45, 0.7);  // the dungeon's conduit lines
uniform vec3 node_color : source_color = vec3(0.45, 0.95, 1.0);  // the dungeon's crystal nodes
uniform float lattice_cell = 0.085;                              // one lattice step, in screen heights

group_uniforms edges;
uniform vec3 edge_a : source_color = vec3(0.42, 0.32, 0.85);     // violet
uniform vec3 edge_b : source_color = vec3(0.25, 0.72, 0.85);     // teal
uniform float edge_mix : hint_range(0.0, 1.0) = 0.65;
uniform float shine : hint_range(0.0, 1.0) = 0.45;               // the light that runs along the rims
uniform float drift_speed : hint_range(0.0, 1.0) = 0.05;
uniform float glass_luma : hint_range(0.0, 0.5) = 0.12;          // below this a pixel counts as glass

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + 11.7; a *= 0.5; } return v; }
float stars(vec2 p, float dens) {
	vec2 g = floor(p); vec2 f = fract(p);
	float h = hash(g);
	if (h > dens * 0.35) return 0.0;
	vec2 c = vec2(hash(g + 3.1), hash(g + 7.7)) * 0.7 + 0.15;
	float d = length(f - c);
	float tw = 0.6 + 0.4 * sin(TIME * (1.0 + h * 3.0) + h * 40.0);
	return smoothstep(0.11, 0.0, d) * tw * (0.5 + h * 1.6);
}
vec2 rot(vec2 p, float a) { float c = cos(a); float s = sin(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }
// distance to the nearest edge of a jittered cell grid (cracks)
float crack_lines(vec2 p) {
	vec2 g = floor(p); vec2 f = fract(p);
	float d1 = 8.0; float d2 = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 o = vec2(float(x), float(y));
		vec2 r = o + vec2(hash(g + o), hash(g + o + 5.3)) - f;
		float d = dot(r, r);
		if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
	}
	return sqrt(d2) - sqrt(d1);
}

void fragment() {
	vec4 base = COLOR;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 sp = SCREEN_UV; sp.x *= aspect;                // screen position, 1 = one screen height
	vec2 centre = vec2(0.5 * aspect, 0.5);
	float t = TIME * drift_speed;
	vec2 look = vec2(view.x * 2.0, -view.y * 1.4) * parallax;  // turning the camera slides the void
	// the pull: everything swirls toward the screen centre, more near the middle
	vec2 rel = sp - centre;
	float sw = pull * spin * (0.6 + 0.8 / (1.0 + 3.0 * dot(rel, rel)));
	vec2 spp = centre + rot(rel, sw) * (1.0 - pull * 0.12);
	float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	if (luma < glass_luma) {
		// far: the nebula (moves least)
		vec2 q = spp * 2.2 + look * 0.35 + vec2(t * 0.6, -t * 0.25);
		float n = fbm(q + fbm(q * 0.7 + t));
		vec3 neb = mix(nebula_a, nebula_b, smoothstep(0.35, 0.75, fbm(q * 0.6 - t * 0.4)));
		neb *= (0.25 + smoothstep(0.3, 0.8, n)) * nebula_amount * (1.0 + pull * 0.3);
		neb += mix(nebula_b, nebula_a, 0.5) * smoothstep(0.45, 0.9, fbm(spp * 0.9 + look * 0.2 - vec2(t * 0.2, t * 0.1))) * nebula_amount * 0.45;
		// stars: two layers, the nearer one slides more
		float s = stars(spp * 90.0 + look * 0.6 * 90.0 + vec2(t * 4.0, 0.0), star_density)
			+ stars(spp * 150.0 + look * 1.1 * 150.0 + vec2(t * 7.0, t), star_density) * 0.7;
		vec3 add = neb + star_tint * s * star_amount;
		// the lattice, nearest of all (slides most): dark blocks, conduit lines, crystal nodes
		vec2 lp = (spp + look * 1.6) / lattice_cell;
		vec2 cell = floor(lp); vec2 lf = fract(lp);
		float edge = min(min(lf.x, 1.0 - lf.x), min(lf.y, 1.0 - lf.y));
		float on = step(0.62, hash(cell * 0.37 + 1.7));             // only some cells carry a line, like the walls
		float line = (1.0 - smoothstep(0.0, 0.035, edge)) * on;
		float block = step(0.8, hash(floor(lp / 3.0) + 9.1));        // a few solid dark blocks (3 steps wide)
		float node = (1.0 - smoothstep(0.0, 0.07, length(lf - round(lf)))) * step(0.86, hash(cell + 4.4));
		float pulse = 0.7 + 0.3 * sin(TIME * 1.5 + hash(cell) * 30.0);
		add = add * (1.0 - block * 0.55 * lattice_amount) + line_color * line * 0.35 * lattice_amount + node_color * node * pulse * 0.9 * lattice_amount;
		// cracks when hurt
		if (crack > 0.0) {
			float cl = crack_lines(sp * 7.0 + 3.3);
			float c = (1.0 - smoothstep(0.0, 0.025, cl)) * step(1.0 - crack * 0.85, hash(floor(sp * 7.0 + 3.3)));
			add += mix(edge_b, vec3(0.85, 0.9, 1.0), 0.4) * c * crack * 0.7;
		}
		COLOR = vec4(base.rgb + add * (1.0 - luma / glass_luma), base.a);
	} else {
		float m = 0.5 + 0.5 * sin((sp.x * 1.6 + sp.y * 0.9) * 3.14159 + TIME * drift_speed * 6.0);
		vec3 drift = mix(edge_a, edge_b, m) * (0.6 + luma);
		// a soft shine travelling along every rim (one band crossing the screen every ~12 s), capped
		float band = fract((sp.x * 0.55 + sp.y * 0.3) - TIME * 0.08);
		float sh = smoothstep(0.0, 0.04, band) * (1.0 - smoothstep(0.04, 0.12, band));
		drift += mix(edge_b, vec3(0.8, 0.9, 1.0), 0.35) * sh * shine * (1.0 + pull);
		COLOR = vec4(min(mix(base.rgb, drift, edge_mix), vec3(0.92)), base.a);
	}
}
