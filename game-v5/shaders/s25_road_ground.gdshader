shader_type spatial;
uniform sampler2D forest_colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_normal : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 wp;
float segment(vec2 p, vec2 a, vec2 b) { vec2 v=b-a; return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.0,1.0)); }
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=wp.xz-vec2(432.0,288.0);
 float d=segment(p,vec2(-30.0,0.0),vec2(33.0,-4.0));
 float lane=1.0-smoothstep(2.2,4.7,d+(noise(p*0.55)-0.5)*1.5);
 float branch=10.0;
 branch=min(branch,segment(p,vec2(-12,0),vec2(-12,-11)));
 branch=min(branch,segment(p,vec2(0,0),vec2(0,-13)));
 branch=min(branch,segment(p,vec2(15,-1),vec2(15,-12)));
 branch=min(branch,segment(p,vec2(-11,0),vec2(-11,12)));
 branch=min(branch,segment(p,vec2(4,0),vec2(4,13)));
 float tracks=1.0-smoothstep(0.6,2.1,branch+(noise(p*0.65)-0.5)*0.8);
 float side_path = 1.0-smoothstep(1.1,2.8,segment(wp.xz,vec2(252.0,198.0),vec2(300.0,154.0))+(noise(wp.xz*0.45)-0.5)*1.2);
 float m=max(max(lane,tracks),side_path)*mix(0.72,0.98,noise(p*0.8));
 vec2 uv=wp.xz;
 ALBEDO=mix(texture(forest_colour,uv).rgb*vec3(.42,.47,.39), texture(path_colour,uv/2.8).rgb*vec3(.75,.72,.63),m);
 NORMAL_MAP=mix(texture(forest_normal,uv).rgb,texture(path_normal,uv/2.8).rgb,m);
 NORMAL_MAP_DEPTH=.55; ROUGHNESS=.9;
}
