// The holotable's hologram map (holo, Oct 12, 2026; round 2 look): one round mesh that is the region's relief disc
// and, with `morph` at 1, the whole planet as a globe. Each vertex knows both places: VERTEX.xz is its spot on the
// flat disc (radius disc_radius), UV2 is its spot on the planet (x = longitude 0..1 from -180, y = 0 at the north
// pole to 1 at the south pole), so the morph curls the disc up into a ball, centre first, rim last.
// Disc: heights from height_tex (0..1 across the region's range h_min .. h_min + h_span metres) raised by `relief`
// (disc metres for the whole range), height bands from low teal to high white, contour lines every 20 m (thicker
// every 100 m), the region's water (water_tex: R = water, G = soft, the flow lines follow it) in a brighter blue with
// slow flow lines, an edge rim. Globe: the planet picture, a lat/lon grid, a bright limb. Both: see-through teal,
// fine scanlines, a slight flicker; readable by day and by night.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_always, shadows_disabled, blend_mix;

global uniform float night_amount;

uniform sampler2D height_tex : filter_linear, repeat_disable;
uniform sampler2D map_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D water_tex : filter_linear, repeat_disable;
uniform sampler2D planet_tex : source_color, filter_linear_mipmap, repeat_enable;
// 1 when water_tex holds the region's water meshes; 0: find the water in the painted picture's blue
uniform float has_water = 0.0;

uniform float disc_radius = 1.3;
// map uv at the disc centre, and map uv per disc metre (zoom shrinks it)
uniform vec2 focus_uv = vec2(0.5);
uniform float uv_per_m = 0.3846;
// disc metres from the lowest to the highest ground (the vertical scale is applied here)
uniform float relief = 0.36;
uniform float h_min = 0.0;
uniform float h_span = 100.0;
uniform float contour_m = 20.0;
uniform float contour_major_m = 100.0;
uniform float morph : hint_range(0.0, 1.0) = 0.0;
uniform float globe_radius = 1.2;
// globe centre above the disc plane
uniform float globe_lift = 1.25;
// turns the planet under the grid (radians)
uniform float globe_spin = 0.0;
uniform float height_res = 320.0;

uniform vec4 low_colour : source_color = vec4(0.02, 0.27, 0.34, 1.0);
uniform vec4 mid_colour : source_color = vec4(0.1, 0.68, 0.7, 1.0);
uniform vec4 high_colour : source_color = vec4(0.93, 1.0, 1.0, 1.0);
uniform vec4 holo_colour : source_color = vec4(0.25, 0.94, 0.85, 1.0);
uniform vec4 deep_colour : source_color = vec4(0.01, 0.07, 0.1, 1.0);
uniform vec4 water_colour : source_color = vec4(0.12, 0.38, 1.0, 1.0);
uniform vec4 rim_colour : source_color = vec4(0.6, 1.0, 0.98, 1.0);
uniform float brightness = 1.2;
// see-through: the centre's alpha, rising toward the rim
uniform float alpha_centre = 0.55;
uniform float alpha_edge = 0.78;
uniform float flicker = 0.05;
uniform float scan_per_m = 46.0;
uniform float fade = 1.0;

varying vec2 v_map_uv;
varying float v_h;
varying float v_rho;
varying float v_k;
varying vec2 v_planet_uv;
varying vec3 v_world;
varying float v_slope;

vec3 sphere_point(vec2 puv) {
	float th = puv.x * TAU + globe_spin;
	float ph = puv.y * PI;
	return vec3(sin(ph) * cos(th), cos(ph), -sin(ph) * sin(th));
}

void vertex() {
	vec2 l = VERTEX.xz;
	v_rho = length(l) / disc_radius;
	v_map_uv = focus_uv + l * uv_per_m;
	float e = 1.0 / height_res;
	float h = textureLod(height_tex, v_map_uv, 0.0).r;
	float hx = textureLod(height_tex, v_map_uv + vec2(e, 0.0), 0.0).r - textureLod(height_tex, v_map_uv - vec2(e, 0.0), 0.0).r;
	float hz = textureLod(height_tex, v_map_uv + vec2(0.0, e), 0.0).r - textureLod(height_tex, v_map_uv - vec2(0.0, e), 0.0).r;
	float step_m = 2.0 * e / max(uv_per_m, 1e-6);
	vec3 n_disc = normalize(vec3(-hx * relief / step_m, 1.0, -hz * relief / step_m));
	v_slope = 1.0 - n_disc.y;
	v_h = h;
	v_planet_uv = UV2;
	vec3 s = sphere_point(UV2);
	float k = smoothstep(0.0, 1.0, clamp(morph * 1.6 - v_rho * 0.6, 0.0, 1.0));
	v_k = k;
	vec3 disc = vec3(l.x, h * relief * (1.0 - k), l.y);
	vec3 globe = s * globe_radius + vec3(0.0, globe_lift, 0.0);
	VERTEX = mix(disc, globe, k);
	NORMAL = normalize(mix(n_disc, s, k));
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float line(float x, float width) {
	float f = abs(fract(x) - 0.5);
	float w = fwidth(x) * width;
	return 1.0 - smoothstep(0.5 - w, 0.5, f);
}

void fragment() {
	float night = clamp(night_amount, 0.0, 1.0);
	float day = 1.0 - night;
	float flick = 1.0 + flicker * sin(TIME * 37.0) * sin(TIME * 13.3 + 1.7);
	// fine bands rising through the hologram, and finer screen lines
	float scan = 0.9 + 0.1 * sin(v_world.y * scan_per_m * TAU - TIME * 3.0);
	scan *= 0.94 + 0.06 * sin(FRAGCOORD.y * 3.1);
	float fres = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.0);

	// --- disc: the region in relief
	vec2 muv = clamp(v_map_uv, 0.0, 1.0);
	vec3 mc = texture(map_tex, muv).rgb;
	float lum = dot(mc, vec3(0.3, 0.55, 0.15));
	// height bands: low teal .. high white, in soft steps
	float hb = floor(v_h * 7.0 + 0.5) / 7.0;
	float band = mix(v_h, hb, 0.55);
	vec3 disc_c = mix(low_colour.rgb, mid_colour.rgb, smoothstep(0.0, 0.6, band));
	disc_c = mix(disc_c, high_colour.rgb, smoothstep(0.62, 1.0, band));
	disc_c = mix(deep_colour.rgb, disc_c, 0.55 + 0.45 * smoothstep(0.0, 0.25, v_h + 0.08));
	disc_c *= 0.75 + 0.3 * lum;
	// light from the north-west on the slopes, so hills read from any side
	float lit = v_h - texture(height_tex, muv - vec2(1.5 / height_res)).r;
	disc_c *= 1.0 + clamp(lit * 30.0, -0.35, 0.35) + 0.15 * clamp(v_slope * 4.0, 0.0, 1.0);
	// contour lines every contour_m, thicker and brighter every contour_major_m
	float hm = h_min + v_h * h_span;
	float minor = line(hm / contour_m, 1.0) * 0.45;
	float major = line(hm / contour_major_m, 2.2);
	disc_c = mix(disc_c, rim_colour.rgb * 1.25, clamp(minor + major * 0.85, 0.0, 1.0));
	// water: the region's own rivers and lakes (or the picture's blue), brighter blue with slow flow lines
	vec2 wt = texture(water_tex, muv).rg;
	float painted = smoothstep(0.03, 0.12, mc.b - max(mc.r + 0.16, mc.g + 0.02)) * step(0.35, mc.b);
	float water = mix(painted, smoothstep(0.3, 0.7, wt.r), has_water);
	vec2 wd = vec2(texture(water_tex, muv + vec2(0.002, 0.0)).g - texture(water_tex, muv - vec2(0.002, 0.0)).g,
		texture(water_tex, muv + vec2(0.0, 0.002)).g - texture(water_tex, muv - vec2(0.0, 0.002)).g);
	vec2 along = length(wd) > 1e-4 ? normalize(vec2(-wd.y, wd.x)) : vec2(1.0, 0.0);
	along *= sign(along.x + 0.001);
	float stripes = line(wt.g * 7.0, 1.4);
	float dash = smoothstep(0.35, 1.0, sin(dot(v_map_uv * 4096.0, along) * 0.09 - TIME * 1.6));
	float flow = max(stripes * dash * has_water, painted * (1.0 - has_water) * smoothstep(0.6, 1.0, sin((v_map_uv.x + v_map_uv.y) * 900.0 - TIME * 1.6)));
	vec3 water_c = water_colour.rgb * 1.15 + vec3(0.45, 0.75, 1.0) * flow * 0.8;
	disc_c = mix(disc_c, water_c, water * 0.92);
	// the rim: a bright band, and a soft glow just inside it
	float rim = smoothstep(0.93, 0.985, v_rho) * (1.0 - smoothstep(0.995, 1.0, v_rho));
	float halo = smoothstep(0.8, 0.99, v_rho) * 0.25;
	float inside = step(0.0, v_map_uv.x) * step(v_map_uv.x, 1.0) * step(0.0, v_map_uv.y) * step(v_map_uv.y, 1.0);
	disc_c *= 1.0 + halo;
	disc_c = mix(disc_c, rim_colour.rgb * 2.4, rim);
	float disc_a = mix(alpha_centre, alpha_edge, v_rho * v_rho) * (0.3 + 0.7 * inside) + water * 0.12 + major * 0.15;
	disc_a = mix(disc_a, disc_a * 0.9, night);
	disc_a = max(disc_a, rim);

	// --- globe: the planet
	vec2 puv = v_planet_uv;
	vec3 pc = texture(planet_tex, puv).rgb;
	float plum = dot(pc, vec3(0.3, 0.55, 0.15));
	float land = 1.0 - smoothstep(0.08, 0.2, pc.b - max(pc.r, pc.g));
	vec3 globe_c = mix(deep_colour.rgb * 2.5, mix(holo_colour.rgb, pc, 0.35) * (0.6 + plum * 0.8), land);
	float grid = max(line(puv.x * 24.0, 1.0), line(puv.y * 12.0, 1.0)) * 0.35;
	globe_c += holo_colour.rgb * grid;
	globe_c += rim_colour.rgb * fres * 1.4;
	float globe_a = mix(alpha_centre, alpha_edge, 0.5) * (0.6 + 0.4 * land) + fres * 0.35;

	vec3 c = mix(disc_c, globe_c, v_k);
	float a = mix(disc_a, globe_a, v_k);
	// by day a little dimmer (the sunlit world is bright around it), by night glowier
	ALBEDO = c * brightness * scan * flick * mix(0.72, 1.05, night);
	ALPHA = clamp(a * fade * mix(scan, 1.0, 0.6), 0.0, 1.0);
}
