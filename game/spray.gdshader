shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float age;
uniform float power;
uniform float night;
uniform float salt;
uniform float gust;
uniform float bolt;
uniform bool hostile;
varying vec4 tint;
varying vec2 coords;
varying float category;
void vertex(){
    vec4 rnd=INSTANCE_CUSTOM;
    float t=age+salt;
    float kind=rnd.w;
    float u=fract(rnd.x+t*(.26+.25*rnd.z));
    float angle=rnd.y*6.283185+t*(3.2+rnd.z*1.2)+u*3.;
    float h=u;
    float width=.19;
    float height=.22;
    float size=.36+.64*power;
    float radius=.48+1.34*h+2.17*pow(h,4.)+.83*rnd.y;
    float y=h*10.4*size;
    float opacity=smoothstep(.0,.105,u)*(1.-smoothstep(.74,1.,u));
    vec3 col=hostile?vec3(.89,.71,1.):vec3(.82,.98,1.);
    // The torn clouds and sheets of the old storm are gone: only drops and threads of foam ride here now.
    if(kind<.68)opacity=0.;
    if(kind<.2){
        // wind-torn rolling clouds at the crown
        y=(8.4+1.75*rnd.z+u*.85)*size;
        angle=rnd.y*6.28+t*1.24+u*.83;
        h=.86;
        radius=1.87+u*2.31;
        width=3.45+u*2.;
        height=1.67+1.55*u;
        col=mix(hostile?vec3(.21,.105,.35):vec3(.053,.14,.208),col,.16+.26*rnd.z-.21*cos(angle));
        opacity*=.55;
    }else if(kind<.43){
        // The foot throws a low sheet of foam inwards.
        radius=.5+(1.-u)*(2.5+2.*rnd.z);
        h=.05*u;
        y=.12+(1.8+.9*rnd.z)*u*u*power;
        width=1.15+u*.65;
        height=.47+.84*u;
        opacity*=.47;
    }else if(kind<.68){
        radius+=rnd.x*.65;
        width=1.21+1.13*u;
        height=.42+.58*rnd.z;
        opacity*=.24;
        col*=.64+.36*rnd.z;
    }else{
        radius+=rnd.x*1.28;
        width=.095+.37*rnd.z;
        height=.024+.045*rnd.y;
        if(kind>.955){
            col=vec3(.32,.158,.066);
            height*=1.89;
        }
    }
    vec2 drift=vec2(2.28+.46*gust,-2.94)*h+vec2(sin(h*6.3-t*2.6),cos(h*8.9-t*1.9))*(.53*h+.085);
    vec2 side=vec2(cos(angle),sin(angle));
    vec3 point=vec3(drift.x+radius*side.x*size,y,drift.y+radius*side.y*size);
    float rot=kind<.2?.04*cos(angle):(-.31*cos(angle)-.11);
    if(kind>.67)rot=atan(-.74*cos(angle)+.28,-sin(angle));
    vec2 q=VERTEX.xy*vec2(width,height)*size;
    vec2 quad=mat2(vec2(cos(rot),sin(rot)),vec2(-sin(rot),cos(rot)))*q;
    VERTEX=point+INV_VIEW_MATRIX[0].xyz*quad.x+INV_VIEW_MATRIX[1].xyz*quad.y;
    tint=vec4(col*(1.-night*.29)+vec3(.47,.7,1.)*bolt*h,opacity*power);
    coords=rnd.xy+vec2(t*.087,t*.026);
    category=kind;
}
void fragment(){
    vec2 uv=UV-.5;
    float a=1.-smoothstep(.12,.5,length(uv));
    vec3 col=tint.rgb;
    if(category<.68){
        vec3 n=texture(turbulence,coords+UV*.47).rgb;
        a=smoothstep(.14,.72,(.50-length(uv))*.98+n.x*.61+n.y*.26-.22);
        // Thick noise reached the border and showed the square of the sprite.
        a*=1.-smoothstep(.30,.49,length(uv));
        col*=.63+.56*n.x+.26*(1.-UV.y);
    }
    ALBEDO=hostile?col:at_sea(col);
    ALPHA=a*tint.a;
}

