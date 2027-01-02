shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// Chimney smoke that leans with the wind, and the mist at the foot of a fall. Soft all round: no card, no outline.
// INSTANCE_CUSTOM: phase, size, steam lit by molten iron, 1 = mist that spreads low.
uniform sampler2D puff:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform vec2 drift;
varying float age;
varying float glow;
varying float turn;
varying float mist;
void vertex(){
    age=fract(clock*.13*(1.+INSTANCE_CUSTOM.z)+INSTANCE_CUSTOM.x);
    glow=INSTANCE_CUSTOM.z;
    mist=INSTANCE_CUSTOM.w;
    if(mist>.5)age=fract(clock*.34+INSTANCE_CUSTOM.x);
    turn=INSTANCE_CUSTOM.x*17.;
    float s=INSTANCE_CUSTOM.y*mix(.62,2.7,sqrt(age));
    vec3 p=MODEL_MATRIX[3].xyz;
    p.y+=INSTANCE_CUSTOM.y*mix(4.2,.75,mist)*age;
    p.xz+=(drift+vec2(.45,-.10))*INSTANCE_CUSTOM.y*mix(2.8,.5,mist)*age*age+.10*sin(clock+turn+age*6.);
    vec2 q=VERTEX.xy*s;
    float a=turn+age*1.3;
    q=vec2(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a));
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y,1.);
}
void fragment(){
    vec2 q=UV*2.-1.;
    float r=length(q);
    vec2 shift=vec2(turn*.37,turn*.19);
    float n=texture(puff,q*.17+shift+vec2(0.,age*.10)).a;
    float m=texture(puff,q*.36+shift.yx-vec2(age*.13,0.)).a;
    float body=1.-smoothstep(.10,.98,r+(n-.5)*.85+(m-.5)*.35);
    body*=smoothstep(1.,.72,r);
    vec3 col=mix(vec3(.50,.48,.52),vec3(.93,.93,.95),smoothstep(.15,.85,age*.5+n*.7));
    col=mix(col,vec3(1.,.72,.40),glow*.7);
    col=mix(col,vec3(.94,.99,1.),mist);
    col=mix(col,col*vec3(.30,.36,.54)+vec3(.45,.18,.05)*(1.-smoothstep(0.,.35,age))*(1.-mist),night);
    ALBEDO=col;
    ALPHA=body*mix(.50,.62,mist)*smoothstep(0.,.14,age)*pow(1.-age,1.35)*(1.-glow*.35);
}
