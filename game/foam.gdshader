shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
#include "res://sea_tone.gdshaderinc"
#include "res://wake_dye.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform float night;
uniform vec3 tone;
uniform int kind;
uniform float strength;
uniform int dye=0;
varying vec3 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 tint=tone;
    float alpha=0.;
    if(kind==0){
        vec3 n=texture(turbulence,world.xz*.26+clock*vec2(.042,.013)).rgb;
        vec3 fizz=texture(turbulence,world.zx*.68+clock*vec2(-.067,.028)).rgb;
        float d=abs(UV.x-.5)*2.;
        float foam=smoothstep(.22,.79,n.g*.75+fizz.r*.46-.44*d);
        float crest=1.-smoothstep(.14,.48,d+.4*n.b-.12);
        float trail=smoothstep(.0,.16,UV.y)*(1.-smoothstep(.87,1.,UV.y));
        float bubble=smoothstep(.48,.86,n.b*fizz.r);
        alpha=clamp(foam*1.21+crest*.62+bubble,0.,1.)*trail*(.54+.40*UV.y)*(1.-smoothstep(.57,1.,d));
        tint=mix(tone,vec3(.8,1.,1.),.28+.57*foam);
        tint=mix(tint,vec3(.05,.91,1.)+bubble*.68,night*.73);
        alpha=clamp(alpha*(.27+night*.41),0.,1.);
    }else if(kind==1){
        vec3 n=texture(turbulence,UV*vec2(3.,1.5)+vec2(clock*.12,clock*.041)).rgb;
        float fres=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.3);
        float vein=smoothstep(.39,.92,n.r)*smoothstep(.41,.8,n.g);
        float surge=1.-smoothstep(.0,.19,abs(fract(UV.y+.44*clock)-.5));
        alpha=(.014+fres*.65+vein*(.08+surge*.26))*strength*smoothstep(.0,.36,world.y);
        tint=mix(vec3(.05,.65,.92),vec3(.82,.99,1.),fres+.22*vein);
    }else{
        vec2 p=UV*2.-1.;
        vec3 n=texture(turbulence,world.xz*.32+clock*vec2(.12,.055)).rgb;
        float dist=length(p);
        float surf=abs(dist-.86+.11*(n.x-.5)+.056*sin(9.*atan(p.y,p.x+.001)+clock*3.));
        alpha=(1.-smoothstep(.005,.13,surf))*(.22+n.b)*strength;
        tint=mix(tone,vec3(1.),n.g*.52);
    }
    ALBEDO=at_sea(tint);
    if(kind==0 && dye>0){
        float glint=wake_glint(dye,world.xz,clock);
        ALBEDO=mix(wake_dye(dye,.30+alpha,night),vec3(1.,.99,.92),glint);
        alpha=min(1.,alpha*1.2+glint*(1.-abs(UV.x-.5)*2.)*smoothstep(.0,.2,UV.y)*.8);
    }
    ALPHA=alpha;
}

