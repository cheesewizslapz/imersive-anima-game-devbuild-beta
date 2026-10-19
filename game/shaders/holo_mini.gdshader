// The tiny place models on the holo map (holo round 3b, Oct 12, 2026): the model's own colours (vertex colour), lit
// from the north-west in the model's own frame (so the light turns with the map) in a few soft bands, with only a
// light hologram touch: a faint scan line moving up the shape and a slight rim glow. The dark outline is the next
// pass (holo_mini_outline.gdshader). By night the base lifts a little so the shapes stay readable.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque, shadows_disabled;

global uniform float night_amount;

uniform vec4 rim_colour : source_color = vec4(0.55, 0.9, 1.0, 1.0);
uniform float height_m = 1.0;
uniform float highlight = 0.0;

varying vec3 v_n;
varying float v_y;

void vertex() {
	v_n = NORMAL;
	v_y = VERTEX.y / max(height_m, 0.001);
}

void fragment() {
	vec3 n = normalize(v_n);
	float lam = clamp(dot(n, normalize(vec3(-0.45, 0.8, -0.4))), 0.0, 1.0);
	// three soft bands (a toon read), never darker than about 70 % of the model's colour
	float band = 0.5 * smoothstep(0.12, 0.3, lam) + 0.5 * smoothstep(0.5, 0.66, lam);
	vec3 lit = COLOR.rgb * (0.72 + 0.5 * band);
	lit = pow(lit, vec3(0.82));   // a little lift: the dark paints (steel, roots) still read against the light disc
	lit += COLOR.rgb * 0.1 * night_amount;
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.4);
	vec3 rim = rim_colour.rgb * fres * (0.22 + 0.1 * night_amount);
	// one faint scan line sweeping up the shape, and very fine rows
	float sweep = fract(TIME * 0.22);
	float line = smoothstep(0.035, 0.0, abs(v_y - (sweep * 1.3 - 0.15)));
	float rows = 0.97 + 0.03 * sin(v_y * 120.0);
	ALBEDO = (lit * rows + rim_colour.rgb * line * 0.16) * (1.0 + 0.35 * highlight) + rim + rim_colour.rgb * 0.12 * highlight;
	// no ALPHA: the model is opaque, so it is drawn before (and in front of) the see-through disc instead of being washed by it
}
