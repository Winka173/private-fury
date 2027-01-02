shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// Billboard clouds. Custom: picture, kind (0 veil, 1 sky, 2 smoke, 3 mist), phase, density.
#include "res://atlas_air.gdshaderinc"
uniform sampler2D puff:filter_linear_mipmap,repeat_disable;
uniform float front=999.;
varying vec4 tintv;
varying vec3 dark;
varying vec4 air;
void vertex(){
    vec3 o=MODEL_MATRIX[3].xyz;
    float s=length(MODEL_MATRIX[0].xyz);
    float kind=INSTANCE_CUSTOM.y;
    float ph=INSTANCE_CUSTOM.z;
    float a=INSTANCE_CUSTOM.w;
    float turn=0.;
    float d=-o.z;
    if(kind<.5){
        // The veil draws aside, near rows first, left and right from the middle.
        float open=smoothstep(0.,9.,front-d+ph*2.);
        o.x+=sign(o.x+.01)*open*(13.+4.*ph);
        o.y+=open*2.;
        a*=1.-smoothstep(.35,1.,open);
        s*=1.28+.06*sin(clock*.5+ph*20.);
        o.x+=.7*sin(clock*.17+ph*17.);o.y+=.22*sin(clock*.4+ph*31.);
        turn=.10*sin(clock*.13+ph*9.);
    }else if(kind<1.5){
        o.x=mod(o.x+clock*(.22+.16*ph)+24.,48.)-24.;
        a*=smoothstep(24.,19.,abs(o.x))*(.10+.90*smoothstep(5.,12.,abs(o.x)));
    }else if(kind<2.5){
        float u=fract(clock*.075+ph);
        o+=vec3(2.6*u*u+.35*sin(u*9.+ph*40.),6.5*u,-1.2*u);
        s*=.45+1.7*u;turn=u*2.+ph*6.;
        a*=smoothstep(0.,.08,u)*(1.-smoothstep(.45,1.,u));
    }else{
        o.x=mod(o.x+clock*(.30+.3*ph)+20.,40.)-20.;
        a*=smoothstep(20.,14.,abs(o.x))*(.75+.25*sin(clock*.4+ph*20.));
    }
    vec2 c=vec2(cos(turn),sin(turn));
    vec2 q=mat2(vec2(c.x,c.y),vec2(-c.y,c.x))*VERTEX.xy*s;
    q.y*=.86;
    // Slide along the sight line so the sea never slices a cloud in half.
    vec3 c3=(VIEW_MATRIX*vec4(o,1.)).xyz;
    float near=1.-s*.60/length(c3);
    VERTEX=(c3+vec3(q,0.))*near;
    MODELVIEW_MATRIX=mat4(1.);
    float pic=INSTANCE_CUSTOM.x;
    UV=(UV+vec2(mod(pic,2.),floor(pic*.5)))*.5;
    tintv=vec4(COLOR.rgb,a);
    dark=tone_at(d,5.);
    air=vec4(tone_at(d,3.),haze_at(d)*.8);
}
void fragment(){
    vec4 c=texture(puff,UV);
    vec3 col=mix(tintv.rgb*mix(dark,vec3(1.),.12),tintv.rgb,smoothstep(.12,.92,c.r));
    col+=vec3(.35,.4,.55)*bolt*c.r*(1.-smoothstep(20.,34.,abs(focus-118.)));
    ALBEDO=show(mix(col,air.rgb,air.a));
    ALPHA=c.a*tintv.a;
}
