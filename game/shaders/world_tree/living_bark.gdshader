shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D bark_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local_position;
varying vec3 local_normal;
float field(vec3 p) {
	vec3 i=floor(p); vec3 f=fract(p); f=f*f*(3.0-2.0*f);
	vec3 h=vec3(127.1,311.7,74.7);
	float a=fract(sin(dot(i,h))*43758.5453);
	float b=fract(sin(dot(i+vec3(1,0,0),h))*43758.5453);
	float c=fract(sin(dot(i+vec3(0,1,0),h))*43758.5453);
	float d=fract(sin(dot(i+vec3(1,1,0),h))*43758.5453);
	float e=fract(sin(dot(i+vec3(0,0,1),h))*43758.5453);
	float g=fract(sin(dot(i+vec3(1,0,1),h))*43758.5453);
	float j=fract(sin(dot(i+vec3(0,1,1),h))*43758.5453);
	float k=fract(sin(dot(i+vec3(1,1,1),h))*43758.5453);
	return mix(mix(mix(a,b,f.x),mix(c,d,f.x),f.y),mix(mix(e,g,f.x),mix(j,k,f.x),f.y),f.z);
}
void vertex() {local_position=VERTEX; local_normal=NORMAL;}
void fragment() {
	vec3 n=normalize(local_normal);
	float habitat=field(local_position/155.0)*.7+field(local_position/48.0)*.3;
	float upper=smoothstep(.2,.85,n.y);
	float moss_weight=clamp(upper*smoothstep(.32,.75,habitat)*.82+smoothstep(.72,.95,habitat)*.15,0.0,.88);
	vec3 wood=texture(bark_texture,UV).rgb*(.82+.22*field(local_position/210.0));
	vec3 moss=texture(moss_texture,local_position.xz/42.0).rgb*vec3(.62,.78,.57);
	ALBEDO=mix(wood,moss,moss_weight);
	NORMAL_MAP=texture(bark_normal,UV).rgb;
	NORMAL_MAP_DEPTH=.4*(1.0-moss_weight*.5);
	ROUGHNESS=1.0;
}
