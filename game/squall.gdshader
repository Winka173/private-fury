shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float age;
uniform float power;
uniform float night;
uniform float salt;
uniform float bolt;
uniform float gust;
uniform bool hostile;
varying vec3 polar;
varying float sun;
varying float back;
const float TURN=6.2831853;

void vertex(){
    float h=UV.y;
    float layer=UV2.x;
    float a=UV.x*TURN;
    float t=age+salt;
    float spin=a-t*(3.6-1.5*h)-h*8.4;
    float flute=sin(spin*3.+h*3.)*.074+sin(spin*8.0-h*7.)*.046;
    float swirl=sin(h*10.-t*3.2+spin*2.);
    float funnel=.36+1.13*pow(h,1.56)+2.12*pow(h,4.)+.56*exp(-h*23.);
    float r=funnel*(1.+flute+.056*swirl)*mix(.72,1.,power);
    r+=layer*(.29+1.08*h+.35*sin(h*17.-t*4.))*.65;
    vec2 drift=vec2(2.28+gust*.46,-2.94)*h;
    drift+=vec2(sin(h*6.3-t*2.6),cos(h*8.9-t*1.9))*(.53*h+.085);
    vec2 side=vec2(cos(a),sin(a));
    float y=h*(10.65+sin(a*3.-t*3.)*.31+swirl*.25)*(.31+.69*power);
    VERTEX=vec3(drift.x+r*side.x,y,drift.y+r*side.y);
    polar=vec3(UV.x,h,layer);
    sun=.5+.5*dot(side,vec2(-.89,.45));
    back=side.y;
}

void fragment(){
    float t=age+salt;
    float h=polar.y;
    float layer=polar.z;
    float rising=h*2.86-t*.94;
    vec2 u=vec2(polar.x-t*.51-h*1.36,rising);
    vec3 n=texture(turbulence,u+vec2(0.,.1*layer)).rgb;
    vec3 detail=texture(turbulence,vec2(2.*u.x+n.b*.21, u.y*3.6-n.r*.24-t*.57)).rgb;
    float bands=sin(6.28318*(polar.x*3.-h*5.2-t*1.63+.23*n.r+.17*detail.r));
    float density=n.r*.43+n.b*.15+detail.r*.22+detail.g*.2+.118*bands;
    float edge=smoothstep(.0,.085,h)*(1.-smoothstep(.76,1.,h+(.5-n.b)*.14));
    float alpha=smoothstep(.06+.19*layer,.53+.13*layer,density)*(.99-.23*layer);
    float helix=sin(6.283185*(polar.x*2.-h*6.3-t*1.62+.13*n.r+.05*detail.r));
    float light=clamp(.035+sun*.32+(.42-h)*.22+density*.26+.12*bands,0.,1.);
    vec3 shadow=hostile?vec3(.105,.046,.20):vec3(.012,.062,.095);
    vec3 middle=hostile?vec3(.42,.27,.68):vec3(.19,.406,.47);
    vec3 surf=hostile?vec3(1.,.69,.93):at_sea(vec3(.85,.998,1.));
    vec3 col=mix(shadow,middle,smoothstep(.16,.66,light));
    col=mix(col,surf,smoothstep(.54,.98,light+.12*detail.b));
    float froth=smoothstep(.62,.89,density+.12*bands+layer*.055);
    float wisps=smoothstep(.63,.99,helix)*(.31+detail.r*.46);
    col=mix(col,surf,clamp(froth*.78+wisps,0.,1.));
    alpha=max(alpha,wisps*(.86-.19*layer));
    col*=1.-night*.34;
    col+=bolt*vec3(.51,.81,1.)*(.15+.85*h)*n.b;
    ALBEDO=col;
    ALPHA=alpha*power*edge*(.71+.21*back)*(.88+.12*bands);
}

