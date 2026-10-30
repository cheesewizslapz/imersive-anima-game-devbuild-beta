shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void fragment() {
 vec2 p = vec2(UV.x, 1.0 - UV.y); float t = TIME * 3.0;
 float wobble = sin(p.y * 14.0 - t) * 0.07 + sin(p.y * 25.0 + t * 1.7) * 0.035;
 float width = (1.0 - p.y) * 0.42;
 float edge = width - abs(p.x - 0.5 + wobble);
 float alpha = smoothstep(-0.025, 0.04, edge) * (1.0-smoothstep(0.7, 1.0, p.y)) * smoothstep(0.0, 0.08, p.y);
 ALBEDO = mix(vec3(1.0,0.12,0.01), vec3(1.0,0.8,0.18), clamp((1.0-p.y)*1.4-abs(p.x-.5),0.0,1.0));
 EMISSION = ALBEDO * 1.2; ALPHA = alpha;
}
