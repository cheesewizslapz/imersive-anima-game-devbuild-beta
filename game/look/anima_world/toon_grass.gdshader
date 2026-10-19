// Anima toon grass (Claude, Oct 11, 2026): anime grass blades drawn thousands at a time with a MultiMesh.
// Flat colours: each blade is 2 tones (root and tip) with a crisp step between. Blades sway in the shared
// wind, a rolling gust wave travels across the field (its tips catch the light), and they bend away from
// the player. Lit like the ground (normals face up) in flat toon bands.
// Can copy the terrain's painted patches (match_ground) so each clump's root matches the ground it grows on.
// Needs shader globals anima_time, wind_strength, wind_dir, player_pos (falls back to TIME in the editor).
// Meshes: grass_blade_mesh.gd (UV.y = 0 at the root, 1 at the tip). Scatter: grass_field.gd.
//
// Cost: vertex work per blade, almost nothing per pixel. Blades shrink away between fade_start and
// fade_end (camera distance), so far grass costs nothing and never flickers; set a visibility range too.
shader_type spatial;
render_mode cull_disabled;

#include "anima_world_noise.gdshaderinc"
#include "anima_world_light.gdshaderinc"

global uniform float anima_time;
global uniform float wind_strength;
global uniform vec2 wind_dir;
global uniform vec3 player_pos;

group_uniforms colour;
uniform vec3 root_color : source_color = vec3(0.25, 0.57, 0.25);
uniform vec3 tip_color : source_color = vec3(0.62, 0.88, 0.33);
uniform float tip_start : hint_range(0.0, 1.0) = 0.55;        // where the blade turns to the tip colour
uniform float colour_jitter : hint_range(0.0, 0.3) = 0.06;     // small per-clump colour change
uniform vec3 gust_color : source_color = vec3(0.84, 0.98, 0.56); // tips catch the light as a gust rolls over
uniform float gust_highlight : hint_range(0.0, 1.0) = 0.7;
uniform float normal_up_blend : hint_range(0.0, 1.0) = 1.0;    // 1 = lit exactly like flat ground

group_uniforms match_ground;   // copy these from the terrain material (grass_field.gd can do it for you)
uniform bool match_ground = true;
uniform vec3 ground_color : source_color = vec3(0.38, 0.72, 0.27);
uniform vec3 ground_dark_color : source_color = vec3(0.25, 0.57, 0.25);
uniform vec3 ground_light_color : source_color = vec3(0.57, 0.82, 0.31);
uniform float patch_scale = 0.06;
uniform float patch_dark : hint_range(0.0, 1.0) = 0.40;
uniform float patch_light : hint_range(0.0, 1.0) = 0.62;
uniform float tip_lift : hint_range(0.5, 2.0) = 1.3;            // tip = ground tone x this, tinted toward tip_color
uniform float tip_tint : hint_range(0.0, 1.0) = 0.35;
uniform float moss_a_amount : hint_range(0.0, 1.0) = 0.0;       // blades hide on the terrain's moss blotches
uniform float moss_b_amount : hint_range(0.0, 1.0) = 0.0;
uniform float moss_scale = 0.11;

group_uniforms motion;
uniform float sway_amount = 0.16;            // metres at the tip in full wind
uniform float sway_speed = 1.7;
uniform float gust_amount = 0.35;            // extra bend when a gust passes
uniform float gust_scale = 0.05;             // 1/metres: spacing of the rolling gust waves
uniform float gust_speed = 2.2;
uniform float push_radius = 1.1;             // metres around the player
uniform float push_amount = 0.6;

group_uniforms distance;
uniform float fade_start = 35.0;             // metres from the camera
uniform float fade_end = 55.0;               // blades have shrunk to nothing by here
group_uniforms;

varying float v_h;
varying vec3 v_root_col;
varying vec3 v_tip_col;
varying float v_gust;

void vertex() {
	float h = clamp(UV.y, 0.0, 1.0);
	v_h = h;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float fade = 1.0 - smoothstep(fade_start, fade_end, length(origin - CAMERA_POSITION_WORLD));

	// Clump colours (flat per clump).
	vec3 rc = root_color;
	vec3 tc = tip_color;
	if (match_ground) {
		float n = aw_ground_tone_noise(origin.xz, patch_scale);
		vec3 g = mix(ground_dark_color, ground_color, step(patch_dark, n));
		g = mix(g, ground_light_color, step(patch_light, n));
		rc = g;
		tc = mix(g * tip_lift, tip_color, tip_tint);
		float ma = step(mix(0.80, 0.42, moss_a_amount), aw_fbm2(origin.xz * moss_scale + vec2(7.0, 3.0))) * step(0.001, moss_a_amount);
		float mb = step(mix(0.82, 0.45, moss_b_amount), aw_fbm2(origin.xz * moss_scale * 1.3 + vec2(91.0, 17.0))) * step(0.001, moss_b_amount);
		fade *= 1.0 - max(ma, mb);
	}
	float rnd = aw_hash12(origin.xz * 7.31);
	float j = (rnd - 0.5) * 2.0 * colour_jitter;
	v_root_col = rc * (1.0 + j);
	v_tip_col = tc * (1.0 + j);

	VERTEX *= fade;   // shrink toward the root (far away, or hidden on moss)

	// Wind: a steady sway plus gust waves that roll across the field.
	float t = anima_time > 0.0 ? anima_time : TIME;
	vec2 wd = normalize(wind_dir + vec2(0.0001));
	float gust = smoothstep(0.25, 1.0, sin(dot(origin.xz, wd) * gust_scale * TAU - t * gust_speed));
	v_gust = gust;
	float sway = sin(t * sway_speed + rnd * TAU + dot(origin.xz, vec2(0.31, 0.17))) * 0.65
			+ sin(t * sway_speed * 2.3 + rnd * 4.0) * 0.35;
	float bend = wind_strength * (sway * sway_amount + gust * gust_amount + 0.12);
	float hh = h * h;
	vec3 off = vec3(wd.x, 0.0, wd.y) * bend * hh;

	// Bend away from the player.
	vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 away = wpos - player_pos;
	away.y = 0.0;
	float d = length(away);
	float k = (1.0 - smoothstep(0.0, push_radius, d)) * push_amount * hh;
	if (d > 0.001) {
		off += away / d * k;
	}
	off.y -= length(off.xz) * 0.45 * h;   // a bent blade gets shorter, not longer
	VERTEX += inverse(mat3(MODEL_MATRIX)) * (off * fade);
}

void fragment() {
	float fw = fwidth(v_h);
	vec3 c = mix(v_root_col, v_tip_col, aw_aastep(tip_start, v_h, fw));
	c = mix(c, gust_color, aw_aastep(0.8, v_h, fw) * step(0.55, v_gust) * gust_highlight);
	ALBEDO = c;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = normalize(mix(n, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, normal_up_blend));
}

void light() {
	DIFFUSE_LIGHT += aw_toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
