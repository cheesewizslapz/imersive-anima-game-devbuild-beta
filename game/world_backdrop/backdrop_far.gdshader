// Anima world backdrop: the far land and water around a walkable region (Claude, Oct 11, 2026).
//
// One cheap material for the whole horizon ring (land and water in one mesh, one draw call):
//   - flat vertex colours, lit in 2 toon bands by the scene's sun (fed by world_backdrop.gd), no textures
//   - no shadows cast or received, no ink outline pass; instead a light ink rim where far ridges turn away
//     (silhouettes), stronger on convex crests (UV2.x from the generator)
//   - water (UV2.y = 1): flat toon colour, sky colour at grazing angles, a hard sun glint by day
//   - UV.x = rim (0..1 toward the outer edge), UV.y = metres outside the region's terrain square
//   - distance haze toward the alien sky's own horizon colours (day and night from the night_amount global);
//     the outer rim (UV.x) melts fully into the sky. Godot's depth fog still applies on top (so the seam
//     matches the region's own fogged ground); the haze is pre-compensated for it.
//   - fits inside any camera's far plane: anything beyond 86 % of the far distance is squeezed toward the far
//     plane in the vertex shader (same spot on screen, only its depth changes), so the horizon never vanishes.
// Cost: a few dozen ALU per vertex and per pixel, no texture reads, unshaded (no per-light work).
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;

global uniform float night_amount;
global uniform float anima_time;

group_uniforms light;   // world_backdrop.gd copies these from the scene's sun and Environment every frame
uniform vec3 sun_direction = vec3(0.35, 0.8, 0.45);       // world space, pointing TO the sun
uniform vec3 sun_color : source_color = vec3(1.0, 0.96, 0.9);
uniform float sun_energy = 1.25;
uniform vec3 ambient_color : source_color = vec3(0.62, 0.68, 0.86);
uniform float ambient_energy = 0.4;

group_uniforms toon;    // match the region's ground material (terrain3d_toon) so the seam lights the same
uniform float toon_band_offset : hint_range(-0.5, 0.5) = -0.08;
uniform float toon_band_edge : hint_range(0.001, 0.2) = 0.03;
uniform float toon_shadow_floor : hint_range(0.0, 1.0) = 0.55;
uniform vec3 toon_shadow_tint : source_color = vec3(0.66, 0.70, 0.95);
uniform float far_light_flatten : hint_range(0.0, 1.0) = 0.35;   // far away the light bands soften toward flat

group_uniforms ink;
uniform vec3 ink_color : source_color = vec3(0.16, 0.12, 0.30);
uniform float ink_strength : hint_range(0.0, 1.0) = 0.55;
uniform float rim_width : hint_range(0.01, 0.5) = 0.16;           // how far from the silhouette the rim reaches
uniform float rim_min_slope : hint_range(0.0, 1.0) = 0.10;        // flat ground never gets a rim

group_uniforms water;
uniform float water_reflect : hint_range(0.0, 1.0) = 0.55;
uniform float water_glint : hint_range(0.0, 4.0) = 1.6;
uniform vec3 water_shade : source_color = vec3(0.80, 0.86, 1.0);  // water's own light (it barely shades)

group_uniforms haze;
uniform float haze_start = 1500.0;        // metres from the camera before the extra haze begins
uniform float haze_length = 11000.0;      // e-folding distance of the haze at the region's ground level
uniform float haze_max : hint_range(0.0, 1.0) = 0.97;
uniform float haze_base_y = 0.0;          // world y of the region's typical ground (the haze is thickest there)
uniform float haze_height = 1500.0;       // the haze thins out by e every this many metres above haze_base_y,
                                          // so mountain tops and high cameras see further
uniform float rim_power : hint_range(0.5, 4.0) = 2.0;             // >1 keeps the far ring clearer until near the edge

group_uniforms godot_fog;   // the Environment's depth fog (copied by world_backdrop.gd), used to pre-compensate
uniform bool fog_on = true;
uniform int fog_mode = 1;                 // 0 exponential, 1 depth
uniform vec3 fog_color : source_color = vec3(0.70, 0.87, 1.0);
uniform float fog_density = 0.5;
uniform float fog_begin = 90.0;
uniform float fog_end = 650.0;
uniform float fog_curve = 1.6;

group_uniforms sky;         // the alien sky's gradient (copied from alien_sky.gdshader's material when found)
uniform vec3 day_zenith : source_color = vec3(0.07, 0.38, 0.86);
uniform vec3 day_mid : source_color = vec3(0.16, 0.60, 0.98);
uniform vec3 day_horizon : source_color = vec3(0.72, 0.91, 1.0);
uniform vec3 day_below : source_color = vec3(0.70, 0.87, 1.0);
uniform vec3 night_zenith : source_color = vec3(0.03, 0.03, 0.13);
uniform vec3 night_mid : source_color = vec3(0.08, 0.07, 0.27);
uniform vec3 night_horizon : source_color = vec3(0.27, 0.17, 0.46);
uniform vec3 night_below : source_color = vec3(0.13, 0.11, 0.28);
uniform float horizon_reach = 0.26;
uniform float zenith_curve = 1.1;
group_uniforms;

varying vec3 v_world;
varying vec3 v_wnormal;
varying vec4 v_attr;   // rim, seam, crest, water

vec3 sky_gradient(float h, vec3 zen, vec3 mid, vec3 hor, vec3 below) {
	if (h < 0.0) {
		return mix(hor, below, smoothstep(0.0, 0.1, -h));
	}
	float a = smoothstep(0.0, horizon_reach, h);
	float b = pow(smoothstep(horizon_reach * 0.4, 1.0, h), zenith_curve);
	return mix(mix(hor, mid, a), zen, b);
}

vec3 sky_colour(vec3 dir) {
	float n = clamp(night_amount, 0.0, 1.0);
	return mix(sky_gradient(dir.y, day_zenith, day_mid, day_horizon, day_below),
			sky_gradient(dir.y, night_zenith, night_mid, night_horizon, night_below), n);
}

float godot_fog_amount(float d) {
	if (!fog_on) {
		return 0.0;
	}
	if (fog_mode == 0) {
		return 1.0 - exp(-d * fog_density);
	}
	return fog_density * pow(smoothstep(fog_begin, fog_end, d), fog_curve);
}

// Optical depth of the haze along a straight ray of length d from height y0 to height y1 (exponential air).
float haze_tau(float d, float y0, float y1) {
	float h0 = max((y0 - haze_base_y) / haze_height, -2.0);
	float h1 = max((y1 - haze_base_y) / haze_height, -2.0);
	float dh = h1 - h0;
	float f = abs(dh) < 0.001 ? exp(-h0) : (exp(-h0) - exp(-h1)) / dh;
	return max(d - haze_start, 0.0) / haze_length * f;
}

float toon_level(float ndl) {
	float lit = clamp(ndl * 0.5 + 0.5 + toon_band_offset, 0.0, 1.0);
	float b = min(lit * 2.0, 1.9999);
	float i = floor(b);
	float w = clamp(toon_band_edge * 2.0, 0.0005, 0.9);
	return clamp(i + smoothstep(1.0 - w, 1.0, fract(b)), 0.0, 1.0);
}

// The camera's far distance, read back from the projection (works for any renderer's depth convention).
float camera_far(mat4 inv_proj) {
	float best = 0.0;
	for (int i = 0; i < 3; i++) {
		vec4 v = inv_proj * vec4(0.0, 0.0, float(i) - 1.0, 1.0);
		if (abs(v.w) > 1e-20) {
			best = max(best, -v.z / v.w);
		}
	}
	return best;
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_attr = vec4(UV.x, UV.y, UV2.x, UV2.y);
	vec3 vp = (VIEW_MATRIX * vec4(v_world, 1.0)).xyz;
	float d = length(vp);
	float far_d = camera_far(INV_PROJECTION_MATRIX);
	float d0 = far_d * 0.86;
	if (far_d > 1.0 && d > d0) {
		// squeeze into the last bit of the depth range: same direction (same pixel), smaller depth
		float room = far_d * 0.995 - d0;
		float dn = d0 + room * (1.0 - exp(-(d - d0) / (far_d * 3.0)));
		vp *= dn / d;
	}
	POSITION = PROJECTION_MATRIX * vec4(vp, 1.0);
}

void fragment() {
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 to_cam = cam - v_world;
	float d = length(to_cam);
	vec3 V = to_cam / max(d, 0.001);
	vec3 L = normalize(sun_direction);
	vec3 albedo = COLOR.rgb;
	vec3 amb = ambient_color * ambient_energy;
	vec3 sun = sun_color * sun_energy;
	float night = clamp(night_amount, 0.0, 1.0);
	vec3 col;
	if (v_attr.w > 0.5) {
		// ---- water
		vec3 n = vec3(0.0, 1.0, 0.0);
		vec3 base = albedo * (sun * water_shade + amb);
		vec3 r = reflect(-V, n);
		float fres = pow(1.0 - clamp(dot(n, V), 0.0, 1.0), 5.0);
		col = mix(base, sky_colour(r), clamp(fres * water_reflect + 0.08, 0.0, 1.0));
		// hard anime sun glint (a stretched path on the water toward the sun)
		float g = dot(r, L);
		float glint = smoothstep(0.9965, 0.9985, g) * (1.0 - night) * step(0.02, L.y);
		col += sun * glint * water_glint;
	} else {
		// ---- land: 2 toon bands, softened with distance
		vec3 n = normalize(v_wnormal);
		float level = toon_level(dot(n, L));
		level = mix(level, 0.5 + 0.5 * level, far_light_flatten * smoothstep(3000.0, 20000.0, d));
		vec3 shade = mix(toon_shadow_tint * toon_shadow_floor, vec3(1.0), level);
		col = albedo * (sun * shade + amb);
		// light ink rim where the ground turns away from the camera (far ridge silhouettes)
		float ndv = dot(n, V);
		float sil = 1.0 - smoothstep(0.0, rim_width, ndv);
		float slope = 1.0 - n.y;
		float where = max(v_attr.z, smoothstep(rim_min_slope, rim_min_slope + 0.2, slope));
		float ink = sil * where * smoothstep(150.0, 1200.0, v_attr.y) * ink_strength;
		col = mix(col, ink_color * (sun * 0.25 + amb + vec3(0.15)), clamp(ink, 0.0, 1.0));
	}
	// ---- haze toward the sky behind this point. It is measured from the region's edge (the extra haze the
	// air adds between the edge and this point), so the seam always matches the region's own ground; Godot's
	// fog comes after, so the target is pre-compensated for it.
	float d_edge = min(max(d - v_attr.y, 0.0), d);
	float y_edge = mix(cam.y, v_world.y, d_edge / max(d, 0.001));      // the ray's height where it crosses the edge
	float tau = max(haze_tau(d, cam.y, v_world.y) - haze_tau(d_edge, cam.y, y_edge), 0.0);
	float a = haze_max * (1.0 - exp(-tau));
	a = mix(a, 1.0 - (1.0 - a) * (1.0 - a), night);     // night air hides far land sooner
	a = mix(a, 1.0, pow(clamp(v_attr.x, 0.0, 1.0), rim_power));
	vec3 target = sky_colour(-V);
	float F = godot_fog_amount(d);
	vec3 target_pre = (target - F * fog_color) / max(1.0 - F, 0.05);
	col = mix(col, max(target_pre, vec3(0.0)), a);
	ALBEDO = col;
}
