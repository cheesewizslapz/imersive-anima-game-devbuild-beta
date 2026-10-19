// Tree leaf cards: look/anima_toon/toon_foliage.gdshader (sway, player push, toon light) plus a crown colour
// per tree (hub_polish, Oct 11, 2026; see flora_tint.gdshaderinc). Copied from the foliage shader as it was on
// Oct 11; only the lines marked 'polish' differ.
shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;

#include "res://look/anima_toon/toon_light.gdshaderinc"
#include "res://assets/polish/flora_tint.gdshaderinc"   // polish

global uniform float wind_strength;
global uniform vec2 wind_dir;
global uniform vec3 player_pos;
global uniform float anima_time;

uniform vec4 albedo : source_color = vec4(0.42, 0.70, 0.34, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform vec3 tip_tint : source_color = vec3(1.15, 1.12, 0.85);    // tips a little lighter and warmer
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.5;              // leaf edge: below this is cut away
uniform float sway_amount : hint_range(0.0, 1.0) = 0.12;           // metres at full wind
uniform float sway_speed : hint_range(0.0, 5.0) = 1.4;
uniform float plant_base = 0.0;                                    // height (mesh space) of the still point: the plant's foot
uniform float plant_height = 1.0;                                  // metres from plant_base to the tip that moves most
uniform bool sway_hang = false;                                    // hanging plants: the top stays still and the bottom sways
uniform bool use_vertex_color_mask = false;                        // or: stiffness painted in vertex colour red
uniform float push_radius = 1.2;                                   // metres around the player
uniform float push_amount : hint_range(0.0, 1.0) = 0.35;
uniform float normal_up_blend : hint_range(0.0, 1.0) = 0.6;  // light leaves as if they face up: brighter, flatter, anime-style

varying float v_height;
varying flat vec4 v_pick;   // polish

void vertex() {
	float up = clamp((VERTEX.y - plant_base) / max(plant_height, 0.01), 0.0, 1.0);   // 0 at the foot, 1 at the top
	float mask = use_vertex_color_mask ? COLOR.r : (sway_hang ? 1.0 - up : up);
	v_height = mask;
	vec3 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_pick = ft_pick(origin);   // polish
	float clock = anima_time > 0.0 ? anima_time : TIME;          // our own clock; TIME resets every hour
	float t = clock * sway_speed + INSTANCE_CUSTOM.x * 6.2831 + dot(origin.xz, vec2(0.37, 0.21));
	vec2 dir = normalize(wind_dir + vec2(0.0001));
	float sway = (sin(t) * 0.7 + sin(t * 2.31 + 1.7) * 0.3) * wind_strength * sway_amount * mask;
	vec3 offset = vec3(dir.x, 0.0, dir.y) * sway;
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 away = world_pos - player_pos;
	away.y = 0.0;
	float d = length(away);
	float k = (1.0 - smoothstep(0.0, push_radius, d)) * push_amount * mask;
	if (d > 0.001) {
		offset += away / d * k;
	}
	offset.y -= k * 0.4;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * offset;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALBEDO = ft_apply(albedo.rgb * tex.rgb, v_pick) * mix(vec3(1.0), tip_tint, v_height);   // polish
	ALPHA = tex.a * albedo.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ALPHA_ANTIALIASING_EDGE = clamp(alpha_cut - 0.2, 0.0, 1.0);
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(albedo_texture, 0));
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, normal_up_blend));
}

void light() {
	DIFFUSE_LIGHT += toon_diffuse(NORMAL, LIGHT, ATTENUATION, LIGHT_COLOR, LIGHT_IS_DIRECTIONAL);
}
