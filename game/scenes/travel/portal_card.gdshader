shader_type canvas_item;
// Background of the portal's loading card (travel helper, Oct 11, 2026): deep space in navy and violet, two soft
// teal/violet glows, twinkling stars and faint speed lines rushing out from the planet.

uniform vec4 top : source_color = vec4(0.025, 0.035, 0.10, 1.0);
uniform vec4 bottom : source_color = vec4(0.07, 0.03, 0.13, 1.0);
uniform vec4 teal : source_color = vec4(0.247, 0.941, 0.847, 1.0);
uniform vec4 violet : source_color = vec4(0.706, 0.361, 1.0, 1.0);
uniform float aspect = 1.7777778;
uniform vec2 planet_at = vec2(0.30, 0.50);

float hash(vec2 q) {
	return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	vec3 col = mix(top.rgb, bottom.rgb, uv.y);
	vec2 q = uv - planet_at;
	q.x *= aspect;
	col += teal.rgb * 0.16 * exp(-dot(q, q) * 2.6);
	vec2 q2 = uv - vec2(0.82, 0.22);
	q2.x *= aspect;
	col += violet.rgb * 0.14 * exp(-dot(q2, q2) * 3.5);
	// stars
	vec2 g = uv * vec2(aspect, 1.0) * 80.0;
	vec2 cell = floor(g);
	float h = hash(cell);
	vec2 f = fract(g) - 0.5 - (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.6;
	float star = step(0.94, h) * smoothstep(0.10, 0.0, length(f)) * (0.55 + 0.45 * sin(TIME * 2.3 + h * 40.0));
	col += vec3(0.9, 0.95, 1.0) * star * 0.7;
	// speed lines from the planet
	float a = atan(q.y, q.x);
	float lane = hash(vec2(floor(a * 40.0), 1.7));
	float run = fract(length(q) * 1.6 - TIME * (0.6 + lane * 0.8) - lane * 5.0);
	float line = step(0.8, lane) * smoothstep(0.0, 0.08, run) * (1.0 - smoothstep(0.08, 0.3, run)) * smoothstep(0.3, 0.6, length(q));
	col += mix(teal.rgb, violet.rgb, lane) * line * 0.22;
	COLOR = vec4(col, 1.0);
}
