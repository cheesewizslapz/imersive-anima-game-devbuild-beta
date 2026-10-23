shader_type spatial;
varying vec3 model_position;
uniform bool flat_diagnostic=false;
uniform bool unlit_diagnostic=false;
uniform sampler2D bark_detail : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D bark_surface : filter_linear_mipmap, repeat_enable;
varying vec3 model_normal;
float hash(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float noise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){model_position=VERTEX;model_normal=NORMAL;}
void fragment(){
 vec3 p=model_position;
 float grain=noise(p*vec3(8.,.8,8.));
 float pores=noise(p*vec3(19.,3.,19.));
 float stains=noise(p*.8);
 float fissure=pow(1.-smoothstep(.25,.57,noise(p*vec3(5.,.32,5.)+vec3(stains*1.7))),3.);
 vec3 weights=pow(abs(normalize(model_normal)),vec3(4.));weights/=max(.001,weights.x+weights.y+weights.z);
 vec3 detail=texture(bark_detail,p.zy*.62).rgb*weights.x+texture(bark_detail,p.xz*.62).rgb*weights.y+texture(bark_detail,p.xy*.62).rgb*weights.z;
 float fibre=dot(detail,vec3(.2126,.7152,.0722));
 float finish=texture(bark_surface,p.zy*.62).g*weights.x+texture(bark_surface,p.xz*.62).g*weights.y+texture(bark_surface,p.xy*.62).g*weights.z;
 ALBEDO=mix(vec3(.22,.25,.17),vec3(.50,.51,.35),grain*.55+stains*.45)+(pores-.5)*.014;
 ALBEDO*=1.-fissure*.24;
 ALBEDO*=mix(.58,1.12,smoothstep(.025,.24,fibre));
 ROUGHNESS=clamp(.76+finish*.20+pores*.03,.76,.99);
 SPECULAR=.24;
 float height=fissure*.026+pores*.003+fibre*.07;
 vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
 vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
 float det=dot(dx,r1);
 vec3 gradient=sign(det)*(dFdx(height)*r1+dFdy(height)*r2);
 if(!flat_diagnostic && !unlit_diagnostic){NORMAL=normalize(abs(det)*NORMAL-gradient);}
 if(flat_diagnostic){ALBEDO=vec3(.42,.43,.32);ROUGHNESS=1.;SPECULAR=0.;}
 if(unlit_diagnostic){ALBEDO=vec3(0.);EMISSION=vec3(.42,.43,.32);ROUGHNESS=1.;SPECULAR=0.;}
}
