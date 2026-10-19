// Boss glowing cracks / lava / rift glow: a colour-cycling emissive that flows and pulses.
shader_type spatial;
render_mode cull_back, unshaded;

uniform vec4 color_a : source_color = vec4(1.0, 0.1, 0.8, 1.0);
uniform vec4 color_b : source_color = vec4(0.1, 0.9, 1.0, 1.0);
uniform float energy : hint_range(0.0, 16.0) = 5.0;
uniform float flow_speed : hint_range(0.0, 6.0) = 1.0;
uniform float flow_scale : hint_range(0.1, 8.0) = 1.2;
uniform float flare : hint_range(0.0, 4.0) = 0.0;

varying vec3 lpos;
void vertex() { lpos = VERTEX; }

void fragment() {
	float f = 0.5 + 0.5 * sin(lpos.y * flow_scale - TIME * flow_speed * 2.0 + sin(lpos.x * flow_scale * 0.7 + TIME * 0.6) * 1.8);
	float p = 0.75 + 0.25 * sin(TIME * 2.2 + lpos.x * 0.3);
	vec3 c = mix(color_a.rgb, color_b.rgb, f);
	ALBEDO = c * (energy + flare * 4.0) * p * 0.25;
	EMISSION = c * (energy + flare * 4.0) * p * 0.35;
}
