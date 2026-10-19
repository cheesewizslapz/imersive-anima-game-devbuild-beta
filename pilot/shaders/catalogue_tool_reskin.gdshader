shader_type spatial;
uniform sampler2D colour_map : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D surface_map : filter_linear_mipmap,repeat_enable;
uniform sampler2D normal_map : hint_normal,filter_linear_mipmap,repeat_enable;
void fragment(){
 vec3 source=texture(colour_map,UV).rgb;
 vec3 surface=texture(surface_map,UV).rgb;
 float luminance=dot(source,vec3(.2126,.7152,.0722));
 vec3 veyrite=vec3(.38,.55,.47)*luminance*1.8;
 ALBEDO=mix(source,veyrite,clamp(surface.b*.78,0.,.78));
 ROUGHNESS=max(.38,surface.g);METALLIC=surface.b;
 NORMAL_MAP=texture(normal_map,UV).rgb;NORMAL_MAP_DEPTH=.65;AO=surface.r;
}
