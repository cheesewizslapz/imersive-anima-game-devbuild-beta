shader_type canvas_item;
// The planet on the portal's loading card (travel helper, Oct 11, 2026): the painted planet map drawn as a
// sphere in 2D (no 3D scene needed), turned so the destination faces you, lit in two toon bands, with a teal
// rim, an ink edge, a soft halo and a pulsing marker on the destination.
// Same planet convention as planet_view/globe.gd: lat/lon in radians, longitude 0 faces the viewer, east = right.

uniform sampler2D colour_map : source_color, filter_linear_mipmap, repeat_enable;
uniform float centre_lon = 0.0;
uniform float centre_lat = 0.0;
uniform float spin = 0.0;            // extra turn (radians) so the planet drifts slowly
uniform vec3 light_dir = vec3(-0.55, 0.42, 0.72);
uniform vec4 rim_colour : source_color = vec4(0.247, 0.941, 0.847, 1.0);
uniform vec4 night_tint : source_color = vec4(0.36, 0.26, 0.78, 1.0);
uniform vec4 marker_colour : source_color = vec4(0.706, 0.361, 1.0, 1.0);
uniform vec4 ink : source_color = vec4(0.02, 0.03, 0.08, 1.0);
uniform float halo_size = 0.17;

mat3 rot_x(float t) {
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(t), sin(t)), vec3(0.0, -sin(t), cos(t)));
}

mat3 rot_y(float t) {
	return mat3(vec3(cos(t), 0.0, -sin(t)), vec3(0.0, 1.0, 0.0), vec3(sin(t), 0.0, cos(t)));
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * (1.0 + halo_size);
	float r = length(p);
	if (r < 1.0) {
		float z = sqrt(1.0 - r * r);
		vec3 v = vec3(p.x, -p.y, z);
		// view -> planet: undo "turn the destination to the front"
		vec3 w = rot_y(centre_lon + spin) * (rot_x(-centre_lat) * v);
		float lat = asin(clamp(w.y, -1.0, 1.0));
		float lon = atan(w.x, w.z);
		vec2 uv = vec2(lon / TAU + 0.5, 0.5 - lat / PI);
		vec3 col = textureLod(colour_map, uv, 2.0).rgb;
		float ndl = dot(v, normalize(light_dir));
		float lit = smoothstep(-0.04, 0.04, ndl);
		col = mix(col * night_tint.rgb * 0.6, col * 1.05, lit);
		col += rim_colour.rgb * pow(1.0 - z, 3.0) * 0.85;
		// destination marker: a dot and a pulsing ring around it
		vec3 m = vec3(cos(centre_lat) * sin(centre_lon), sin(centre_lat), cos(centre_lat) * cos(centre_lon));
		float ang = acos(clamp(dot(normalize(w), m), -1.0, 1.0));
		float pulse = fract(TIME * 0.8);
		float ring = smoothstep(0.012, 0.0, abs(ang - (0.05 + pulse * 0.12))) * (1.0 - pulse);
		float dot_m = smoothstep(0.03, 0.02, ang);
		col = mix(col, marker_colour.rgb * 1.6, clamp(ring + dot_m, 0.0, 1.0));
		col = mix(col, vec3(1.0), smoothstep(0.012, 0.0, ang) * 0.8);
		col = mix(col, ink.rgb, smoothstep(0.972, 0.992, r));
		COLOR = vec4(col, 1.0);
	} else {
		float halo = exp(-(r - 1.0) * 16.0) * (1.0 - smoothstep(1.0, 1.0 + halo_size, r));
		COLOR = vec4(rim_colour.rgb * 1.2, halo * 0.8);
	}
}
