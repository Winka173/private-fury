shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// How the sea meets a thing that stands or floats in it: a dark wet edge, a short shadow away from the sun, a breathing ring of foam.
// INSTANCE_CUSTOM: reach of the thing, its height, seed, kind (0 thing, 1 pool of light) + strength below 1.
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float paper=0.;
varying vec2 at;
varying vec2 world;
varying vec4 what;
void vertex(){
    what=INSTANCE_CUSTOM;
    at=VERTEX.xz*2.;
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    float r=what.x;
    float strength=fract(what.w*.999);
    vec2 p=at*r*2.3;
    vec4 n=texture(grain,world*.16+clock*vec2(.011,-.008));
    vec4 m=texture(grain,world*.50+what.z);
    float cells=texture(grain,world*.72+n.ga*.1).b;
    float d=length(p);
    if(what.w>=1.){
        // Light of a flame on the swell: broken into bands that reach towards the eye.
        vec2 q=p*vec2(1.,.72);
        float glow=max(0.,1.-length(q)/(r*2.0));
        float ripple=sin(p.y*5.2/max(.5,r*.45)-clock*2.2+4.*(n.g-.5)+3.*(m.a-.5));
        float road=(1.-smoothstep(.0,.55,abs(p.x+.35*ripple*.3)/(.25*r+.16*abs(p.y))))*smoothstep(-.3*r,.25*r,p.y)*(1.-smoothstep(.8*r,2.*r,p.y));
        float hot=road*smoothstep(-.1,.5,ripple);
        ALBEDO=mix(vec3(.16,.86,.55),vec3(.86,1.,.88),clamp(hot+glow*glow*.5,0.,1.));
        ALPHA=strength*clamp(glow*glow*(.42+.25*ripple+.35*n.r)+hot*.75,0.,1.)*(1.-smoothstep(r*1.9,r*2.3,d));
    }else{
    float breath=.07*sin(clock*1.7+what.z*6.)+.04*sin(clock*2.9+what.z*11.);
    float a=atan(p.y,p.x);
    float rough=d/r+.10*sin(a*3.+what.z*9.)+.16*(n.a-.5);
    // The shadow lies to the side the sun does not see.
    vec2 away=vec2(.90,-.42);
    float far=what.y*.55;
    float along=clamp(dot(p,away)/max(dot(away,away)*far,.01),0.,1.);
    float shade=(1.-smoothstep(.62,1.12,length(p-away*far*along)/(r*mix(1.,.72,along))))*(1.-night*.7)*.46;
    float wet=(1.-smoothstep(.85,1.42,rough))*.58;
    float ring=1.-smoothstep(0.,.20,abs(rough-1.10-breath));
    float outer=1.-smoothstep(0.,.11,abs(rough-1.42-.30*fract(clock*.33+what.z)));
    outer*=1.-fract(clock*.33+what.z);
    float white=lace(max(ring*(.72+.5*m.a),outer*.62*(.5+m.a)),cells,m.r,.08);
    vec3 dark=mix(vec3(.010,.085,.13),vec3(.004,.02,.05),night);
    vec3 col=mix(dark,at_sea(froth_tone(.9,night)),white);
    float alpha=max(max(shade,wet),white*.92);
    if(paper>.5){col=vec3(.115,.170,.400);alpha=max(white*.7,wet*.5);}
    ALBEDO=col;
    ALPHA=alpha*strength*(1.-smoothstep(r*2.05,r*2.3,d));
    }
}
