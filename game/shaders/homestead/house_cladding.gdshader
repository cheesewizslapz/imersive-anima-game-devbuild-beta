shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wood_colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D wood_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D wood_arm : filter_linear_mipmap, repeat_enable;
uniform vec4 timber_tint : source_color = vec4(.86,.77,.62,1.);
void fragment(){
 vec3 grain=texture(wood_colour,UV).rgb;
 ALBEDO=grain*timber_tint.rgb*COLOR.rgb;
 ROUGHNESS=clamp(texture(wood_arm,UV).g*.24+.65,.65,.94);
 NORMAL_MAP=texture(wood_normal,UV).rgb;
 NORMAL_MAP_DEPTH=.38;
 SPECULAR=.3;
}
