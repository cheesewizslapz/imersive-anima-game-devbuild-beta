// The void swirl (world-build, Oct 14, 2026): Echo grabs the screen. A full-screen 2D shader that reads what is drawn
// under it (the loading screen, then the new world) and pulls it into a vortex around `centre`:
//   ratio 1 = the screen as it is, 0 = folded into the core. Swirl in = ratio 1 -> 0, reveal = ratio 0 -> 1.
// Built from research/2026-10-14-void-swirl-loading-screen.md: polar twist (more near the centre), a lensing pull
// toward the core, a colour split at the rim, a black core with a capped indigo/teal ring (one pulse, never white),
// and `motion` 0..1: at 0 nothing turns or zooms (reduce motion), the screen only darkens into the void and back.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float ratio : hint_range(0.0, 1.0) = 1.0;
uniform vec2 centre = vec2(0.5, 0.5);                 // screen UV of the core (Echo)
uniform float twist : hint_range(0.0, 30.0) = 9.0;    // turns of twist near the core when fully folded (radians x)
uniform float lens : hint_range(0.0, 1.0) = 0.35;     // how hard the core bends the picture toward it
uniform float horizon : hint_range(0.0, 0.5) = 0.06;  // the black core's radius (screen heights) when folded
uniform vec3 ring_a : source_color = vec3(0.16, 0.08, 0.42);
uniform vec3 ring_b : source_color = vec3(0.25, 0.72, 0.85);
uniform float ring : hint_range(0.0, 2.0) = 0.9;      // ring glow (capped below white)
uniform float split : hint_range(0.0, 0.02) = 0.006;  // colour split at the rim
uniform float motion : hint_range(0.0, 1.0) = 1.0;    // 0 = reduce motion
uniform float spin = 0.0;                              // extra turn, added up by the script
uniform vec3 void_col : source_color = vec3(0.02, 0.015, 0.05);

vec2 swirl_uv(vec2 uv, float aspect, float k) {
	vec2 d = uv - centre;
	d.x *= aspect;
	float r = length(d);
	float fold = 1.0 - ratio;                          // 0 open .. 1 folded
	// lensing: the picture is pulled in toward the core
	float pull = lens * fold * motion / (r * r * 6.0 + 0.08);
	float rr = r * (1.0 + pull);
	// fold everything toward the core: sample from further out as it folds (the screen shrinks into the centre)
	rr = rr / max(1.0 - fold * motion * 0.92, 0.04);
	// twist: much more near the core (clamped so the centre never blows up)
	float ang = atan(d.y, d.x) + (twist + spin) * fold * motion / (1.0 + r * 9.0) * k;   // all twist fades out as it opens
	vec2 o = vec2(cos(ang), sin(ang)) * rr;
	o.x /= aspect;
	return centre + o;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 uv = SCREEN_UV;
	float fold = 1.0 - ratio;
	// three samples for the colour split at the rim (more as it folds)
	float sp = split * fold * motion;
	vec2 uvr = swirl_uv(uv, aspect, 1.0 + sp * 40.0);
	vec2 uvg = swirl_uv(uv, aspect, 1.0);
	vec2 uvb = swirl_uv(uv, aspect, 1.0 - sp * 40.0);
	vec3 c = vec3(texture(screen_tex, uvr).r, texture(screen_tex, uvg).g, texture(screen_tex, uvb).b);
	// outside the screen (folded in from beyond the edge) is the void
	vec2 e = step(vec2(0.0), uvg) * step(uvg, vec2(1.0));
	c = mix(void_col, c, e.x * e.y);
	// darken toward the void as it folds (this is all that happens with motion 0)
	c = mix(c, void_col, smoothstep(0.35, 1.0, fold));
	// the core and its ring
	vec2 d = uv - centre; d.x *= aspect; float r = length(d);
	float hr = horizon * smoothstep(0.2, 1.0, fold) * motion + 0.0001;
	float ringv = exp(-pow((r - hr * 1.35) / (hr * 0.6 + 0.004), 2.0)) * fold * motion;
	vec3 rc = mix(ring_a, ring_b, 0.5 + 0.5 * sin(atan(d.y, d.x) * 3.0 + spin * 2.0));
	c = mix(c, void_col, 1.0 - smoothstep(hr * 0.85, hr, r));
	c += rc * ringv * ring;
	COLOR = vec4(min(c, vec3(0.92)), 1.0);
}
