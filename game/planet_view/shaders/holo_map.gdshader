// Anima holographic map table (Claude, Oct 11, 2026): the painted planet map on a flat plane, raised into relief
// by a vertex shader (land stands above a flat sea), with glowing coastlines, a 15-degree grid, a slow scan sweep,
// fine scanlines, a soft edge fade and a little flicker. Unshaded and see-through (the ocean more than the land).
// Mesh: a subdivided PlaneMesh with standard UVs (u east, v south). Uses the anima_time shader global.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_disabled, shadows_disabled;

global uniform float anima_time;

uniform sampler2D colour_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D data_map : filter_linear_mipmap, repeat_enable;      // R relief, G coast glow, B water
uniform float relief_height = 0.05;            // metres of lift for the highest land (R = 255)
uniform float land_lift = 0.004;               // lowest land sits this far above the sea
uniform vec3 holo_tint : source_color = vec3(0.30, 1.0, 0.90);
uniform float colour_mix : hint_range(0.0, 1.0) = 0.72;   // 1 = full painted colours, 0 = pure hologram tint
uniform float land_energy : hint_range(0.0, 3.0) = 1.15;
uniform float land_alpha : hint_range(0.0, 1.0) = 0.92;
uniform vec3 ocean_color : source_color = vec3(0.03, 0.10, 0.22);
uniform float ocean_alpha : hint_range(0.0, 1.0) = 0.55;
uniform vec3 coast_color : source_color = vec3(0.35, 1.0, 0.95);
uniform float coast_energy : hint_range(0.0, 8.0) = 2.6;
uniform vec3 grid_color : source_color = vec3(0.30, 0.90, 1.0);
uniform float grid_energy : hint_range(0.0, 4.0) = 0.7;
uniform float grid_lines_lon = 24.0;           // 15-degree grid
uniform float grid_lines_lat = 12.0;
uniform float scan_speed = 0.12;               // sweeps per second, left to right
uniform float scan_energy : hint_range(0.0, 4.0) = 0.9;
uniform float scanline_density = 220.0;
uniform float scanline_amount : hint_range(0.0, 1.0) = 0.16;
uniform float edge_fade : hint_range(0.0, 0.2) = 0.03;
uniform float flicker_amount : hint_range(0.0, 0.5) = 0.04;

varying float v_relief;

void vertex() {
	vec4 d = textureLod(data_map, UV, 0.0);
	float land = 1.0 - step(0.5, d.b);
	v_relief = d.r;
	VERTEX.y += land * (land_lift + d.r * relief_height);
}

void fragment() {
	vec2 uv = UV;
	vec3 col = texture(colour_map, uv).rgb;
	vec4 d = texture(data_map, uv);
	float water = smoothstep(0.35, 0.65, d.b);
	float lum = dot(col, vec3(0.3, 0.55, 0.15));
	vec3 land = mix(holo_tint * lum * 1.6, col, colour_mix) * land_energy;
	vec3 sea = mix(ocean_color, col * 0.30 + ocean_color, 0.35);
	vec3 c = mix(land, sea, water);
	float alpha = mix(land_alpha, ocean_alpha, water);
	// coastline glow (both sides of the coast)
	float coast = pow(d.g, 1.6);
	c += coast_color * coast * coast_energy;
	alpha = max(alpha, coast * 0.95);
	// 15-degree grid
	vec2 g = vec2(uv.x * grid_lines_lon, uv.y * grid_lines_lat);
	vec2 gf = abs(fract(g + 0.5) - 0.5) / fwidth(g);
	float grid = 1.0 - smoothstep(0.0, 1.2, min(gf.x, gf.y));
	c += grid_color * grid * grid_energy * mix(1.0, 0.45, water);
	alpha = max(alpha, grid * mix(0.6, 0.3, water));
	// scan sweep (a bright band crossing left to right) and fine scanlines
	float sp = fract(anima_time * scan_speed);
	float dx = uv.x - sp;
	float sweep = exp(-pow(dx * 30.0, 2.0)) + 0.35 * exp(-pow((dx + 0.03) * 9.0, 2.0)) * step(dx, 0.0);
	c += holo_tint * sweep * scan_energy;
	float sl = 0.5 + 0.5 * sin(uv.y * scanline_density * TAU);
	c *= 1.0 - scanline_amount * sl;
	float flick = 1.0 - flicker_amount * (0.5 + 0.5 * sin(anima_time * 19.0 + sin(anima_time * 5.3) * 2.0));
	c *= flick;
	// soft fade at the edges of the table
	float e = smoothstep(0.0, edge_fade, uv.x) * smoothstep(0.0, edge_fade, 1.0 - uv.x)
			* smoothstep(0.0, edge_fade * 2.0, uv.y) * smoothstep(0.0, edge_fade * 2.0, 1.0 - uv.y);
	ALBEDO = c;
	ALPHA = clamp(alpha * e, 0.0, 1.0);
}
