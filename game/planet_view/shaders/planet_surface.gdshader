// Anima planet surface (Claude, Oct 11, 2026): the painted alien-Earth map on a sphere, lit by its own sun in
// flat toon bands (day, a dusk band, night), with optional cel relief from the normal map and a cool rim tint.
// Unshaded on purpose: the planet is lit by `sun_direction` (set by globe.gd), not by the room it is shown in.
// UVs come from the surface direction (equirectangular: u = (lon + 180) / 360, v = (90 - lat) / 180, lon 0 faces
// the globe's +Z, east is +X), so any sphere mesh works and there is no seam at the date line.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_opaque, cull_back;

uniform sampler2D colour_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_relief = true;
uniform float relief_strength : hint_range(0.0, 3.0) = 1.0;
uniform vec3 sun_direction = vec3(0.55, 0.35, 0.75);      // world space, toward the sun
uniform float day_edge : hint_range(-0.5, 0.5) = 0.0;     // where the terminator falls
uniform float dusk_width : hint_range(0.0, 0.6) = 0.22;   // width of the darker dusk band
uniform float band_softness : hint_range(0.001, 0.1) = 0.012;
uniform vec3 dusk_tint : source_color = vec3(0.86, 0.70, 0.86);
uniform vec3 night_tint : source_color = vec3(0.16, 0.16, 0.36);
uniform float brightness : hint_range(0.2, 2.0) = 1.0;
uniform vec3 rim_color : source_color = vec3(0.55, 0.85, 1.0);
uniform float rim_amount : hint_range(0.0, 2.0) = 0.45;
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;

varying vec3 v_dir;

void vertex() {
	v_dir = normalize(VERTEX);
}

vec2 dir_to_uv(vec3 d) {
	float lon = atan(d.x, d.z);
	float lat = asin(clamp(d.y, -1.0, 1.0));
	return vec2(lon / TAU + 0.5, 0.5 - lat / PI);
}

void fragment() {
	vec3 d = normalize(v_dir);
	vec2 uv = dir_to_uv(d);
	// seam-free derivatives: take them from a copy of u whose seam is on the other side of the globe
	vec2 uv2 = vec2(fract(uv.x + 0.5), uv.y);
	vec2 dx1 = dFdx(uv), dy1 = dFdy(uv), dx2 = dFdx(uv2), dy2 = dFdy(uv2);
	vec2 ddx = abs(dx1.x) <= abs(dx2.x) ? dx1 : dx2;
	vec2 ddy = abs(dy1.x) <= abs(dy2.x) ? dy1 : dy2;
	vec3 col = textureGrad(colour_map, uv, ddx, ddy).rgb;

	// surface normal (object space): the sphere direction, bent by the relief normal map (R east, G north)
	vec3 n = d;
	if (use_relief) {
		vec3 nm = textureGrad(normal_map, uv, ddx, ddy).rgb * 2.0 - 1.0;
		float lon = atan(d.x, d.z);
		vec3 east = vec3(cos(lon), 0.0, -sin(lon));
		vec3 north = normalize(cross(d, east));
		n = normalize(east * nm.x * relief_strength + north * nm.y * relief_strength + d * max(nm.z, 0.2));
	}
	vec3 nw = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
	vec3 dw = normalize((MODEL_MATRIX * vec4(d, 0.0)).xyz);
	vec3 sun = normalize(sun_direction);
	// the day/night split follows the smooth sphere; the dusk band follows the relief (cel-shaded mountains)
	float ndl_s = dot(dw, sun);
	float ndl_r = dot(nw, sun);
	float day = smoothstep(day_edge - band_softness, day_edge + band_softness, ndl_s);
	float lit = smoothstep(day_edge + dusk_width - band_softness, day_edge + dusk_width + band_softness,
			mix(ndl_s, ndl_r, 0.85));
	vec3 c_day = col * mix(dusk_tint, vec3(1.0), lit);
	vec3 c_night = col * night_tint;
	vec3 c = mix(c_night, c_day, day) * brightness;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	c += rim_color * fres * rim_amount * (0.3 + 0.7 * smoothstep(-0.2, 0.3, ndl_s));
	ALBEDO = c;
}
