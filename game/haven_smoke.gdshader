shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// Chimney smoke that leans with the wind. INSTANCE_CUSTOM: phase, size, steam lit by molten iron.
uniform sampler2D puff:filter_linear_mipmap,repeat_disable;
uniform float clock;
uniform float night;
uniform vec2 drift;
varying float age;
varying float glow;
varying float turn;
void vertex(){
    age=fract(clock*.13*(1.+INSTANCE_CUSTOM.z)+INSTANCE_CUSTOM.x);
    glow=INSTANCE_CUSTOM.z;
    turn=INSTANCE_CUSTOM.x*17.;
    float s=INSTANCE_CUSTOM.y*mix(.42,2.1,sqrt(age));
    vec3 p=MODEL_MATRIX[3].xyz;
    p.y+=INSTANCE_CUSTOM.y*3.6*age;
    p.xz+=(drift+vec2(.45,-.10))*INSTANCE_CUSTOM.y*2.4*age*age+.10*sin(clock+turn+age*6.);
    vec2 q=VERTEX.xy*s;
    float a=turn+age*1.3;
    q=vec2(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a));
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y,1.);
}
void fragment(){
    vec4 t=texture(puff,UV);
    vec3 col=mix(vec3(.46,.44,.48),vec3(.90,.90,.92),smoothstep(.0,.8,age+t.r*.25));
    col=mix(col,vec3(1.,.72,.40),glow*.7);
    col=mix(col,col*vec3(.30,.36,.54)+vec3(.45,.18,.05)*(1.-smoothstep(0.,.35,age)),night);
    ALBEDO=col;
    ALPHA=t.a*.62*smoothstep(0.,.10,age)*(1.-smoothstep(.45,1.,age))*(1.-glow*.35);
}
