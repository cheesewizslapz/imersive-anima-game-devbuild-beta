shader_type spatial;
render_mode cull_disabled;
uniform sampler2D forest_colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_colour : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_normal : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 world_position;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void vertex(){world_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float path = smoothstep(0.12,0.88,COLOR.r);
 float macro=noise(world_position.xz*.075);
 vec2 turned=mat2(vec2(.8,.6),vec2(-.6,.8))*UV;
 vec3 forest = mix(texture(forest_colour,UV).rgb,texture(forest_colour,turned*.63+vec2(17.3,9.7)).rgb,.35+macro*.25);
 forest*=mix(vec3(.58,.77,.63),vec3(.92,.94,.78),smoothstep(.2,.85,macro));
 vec3 soil = texture(path_colour,UV*1.25).rgb;
 ALBEDO=mix(forest*vec3(.80,.94,.78),soil*vec3(.88,.83,.72),path);
 NORMAL_MAP=mix(texture(forest_normal,UV).rgb,texture(path_normal,UV*1.25).rgb,path);
 NORMAL_MAP_DEPTH=.7;
 ROUGHNESS=.94;
}
