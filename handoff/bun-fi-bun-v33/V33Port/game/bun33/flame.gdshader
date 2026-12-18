shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D flame : source_color, filter_linear, repeat_disable;
uniform float frame_clock;
uniform float opacity = 1.0;
uniform int phase;
uniform bool mirror;
vec4 sample_impact(vec2 uv) {
 float u=uv.x, t=(frame_clock-44.0)*0.35;
 vec2 st=vec2(u,uv.y+0.116*(1.0-smoothstep(0.0,0.72,u)));
 vec2 d=vec2(0.00069,0.00122);
 vec4 c=(texture(flame,st+d)+texture(flame,st-d)+texture(flame,st+vec2(d.x,-d.y))+texture(flame,st+vec2(-d.x,d.y)))*0.25;
 float age=frame_clock-44.0;
 float body=smoothstep(0.60,0.81,u);
 float mask=smoothstep(0.018,0.22,u)*(1.0-smoothstep(0.79,0.95,st.y));
 float wave_phase=u*24.0-age*0.65+st.y*9.0;
 float curl=sin(wave_phase)+0.6*sin(1.58*wave_phase+12.0*st.y);
 vec2 drift=vec2(0.019*sin(wave_phase*0.82+4.0*st.y),0.019*curl);
 drift=mix(drift,vec2(0.009*sin(28.0*st.y+t),0.020*sin(21.0*st.y+t+u*16.0)),body);
 vec2 flow=st+mask*drift;
 vec4 paint=0.25*(texture(flame,flow-d)+texture(flame,flow+d)+texture(flame,flow+vec2(d.x,-d.y))+texture(flame,flow+vec2(-d.x,d.y)));
 vec2 edge=st+drift*mask*vec2(0.18,0.54)*(1.0-body);
 float alpha=texture(flame,edge).a;
 vec3 ink=mix(texture(flame,edge).rgb,paint.rgb,smoothstep(0.82,1.0,paint.a)*0.87);
 float noise=sin(wave_phase+curl*0.45+ink.g*3.0)*0.5+0.5;
 float rush=1.0-smoothstep(0.025,0.155,abs(fract(u*0.79-age*0.071+0.5)-0.5));
 float hit=exp(-0.24*age);
 float rise=sin(st.y*28.0+age*0.48+u*17.0)*0.5+0.5;
 float light=mask*(0.32*mix(noise,rise,body)+0.25*rush+0.23*hit-0.16);
 vec3 lit=ink+light*vec3(0.63,1.0,0.7)*smoothstep(0.09,0.69,ink.g);
 return vec4(lit,alpha);}
vec4 sample_miss(vec2 uv) {
 float u=uv.x,t=frame_clock*0.39;
 float outflow=smoothstep(65.0,78.0,frame_clock);
 float flow=19.0*u-t*1.45;
 
 float v=(uv.y-0.38)*1.55+0.535-0.25*u+0.16*smoothstep(0.63,1.0,u)*smoothstep(46.0,69.0,frame_clock)+0.16*outflow*u+smoothstep(0.02,0.55,u)*(0.032*sin(flow)+0.018*sin(flow*1.57+uv.y*10.0));
 vec2 st=vec2(0.027+0.973*u+0.024*sin(flow*0.81)*sin(3.14159*u),v+0.012);
 vec2 dx=vec2(0.00072,0.0),dy=vec2(0.0,0.002);
 vec4 c=0.25*(texture(flame,st-dx-dy)+texture(flame,st+dx-dy)+texture(flame,st-dx+dy)+texture(flame,st+dx+dy));
 float fold=sin(flow+v*19.0+c.g*2.5)*0.5+0.5;
 float line=sin(flow*0.71-v*29.0)*0.09+sin(flow*1.36+v*38.0)*0.06;
 float fade=smoothstep(0.0,0.11,0.99-outflow+0.42*(u-1.0)+0.23*(c.g-0.65)+line-0.46*outflow*outflow+0.2*(1.0-outflow));
 c.a*=fade;
 c.rgb*=vec3(0.99,0.97,0.95);
 c.rgb+=vec3(0.48,0.75,0.6)*(0.33*fold-0.12)*smoothstep(0.11,0.7,c.g);
 
 return vec4(c.rgb,c.a*opacity*(1.0-smoothstep(0.94,1.0,u)));}
vec4 sample_spark(vec2 uv) {
 float u=uv.x;
 vec2 q=vec2(0.022+0.978*u,uv.y+0.044+0.23*u*(frame_clock==42.0?1.0:0.18));
 vec4 c=texture(flame,q);
 return vec4(c.rgb,c.a);}
void fragment(){
 vec2 uv = UV;
 if(mirror){uv.x=1.0-uv.x;}
 vec4 result;
 if(phase==0){result=sample_spark(uv);}
 else if(phase==1){result=sample_impact(uv);}
 else{result=sample_miss(uv);}
 ALBEDO=clamp(result.rgb,vec3(0.0),vec3(1.0));
 ALPHA=result.a;
}
