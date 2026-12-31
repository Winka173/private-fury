shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
uniform vec4 shadows[8];
uniform bool fine;
uniform float clock;
uniform float fade;
uniform sampler2D swell:repeat_enable,filter_linear_mipmap;
void fragment(){
    vec2 p=(UV-.5)*14.;
    vec2 chop=texture(swell,p*.2+vec2(.05,.08)*clock).xy-.5;
    p+=chop*.41;
    float shade=1.-smoothstep(.95,2.56,length(p));
    if(fine){
        for(int i=0;i<8;i++){
            vec4 ends=shadows[i];
            vec2 d=ends.zw-ends.xy;
            float t=clamp(dot(p-ends.xy,d)/max(dot(d,d),.01),.0,1.);
            float dist=length(p-ends.xy-d*t);
            shade=max(shade,.78*(1.-smoothstep(.03,1.13-.61*t,dist)));
        }
    }
    ALBEDO=vec3(.004,.028,.073);
    ALPHA=shade*.69*(1.-fade);
}