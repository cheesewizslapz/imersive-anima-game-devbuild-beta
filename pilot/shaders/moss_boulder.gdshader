shader_type spatial;
uniform sampler2D rock_colour : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D rock_normal : hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D rock_arm : hint_default_white,filter_linear_mipmap,repeat_enable;
uniform vec4 moss_colour : source_color = vec4(.24,.36,.105,1.);
varying vec3 world_point;
varying vec3 world_normal;
float hash(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float field(vec3 p){
 vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex(){world_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec3 rock=texture(rock_colour,UV).rgb;
 vec3 arm=texture(rock_arm,UV).rgb;
 float patches=field(world_point*2.1);
 float grain=field(world_point*27.);
 float uphill=smoothstep(.13,.72,normalize(world_normal).y+patches*.35);
 float moss=uphill*smoothstep(.26,.64,patches)*.73;
 ALBEDO=mix(rock,moss_colour.rgb*(.72+patches*.55+grain*.14),moss);
 NORMAL_MAP=texture(rock_normal,UV).rgb;
 NORMAL_MAP_DEPTH=.65;
 ROUGHNESS=mix(clamp(arm.g,.45,.95),.96,moss);
 AO=arm.r;
 SPECULAR=.3;
}
