shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
#include "res://sea_tone.gdshaderinc"
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform float night;
uniform vec3 tone;
uniform int kind;
uniform float strength;
varying vec3 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 tint=tone;
    float alpha=0.;
    if(kind==1){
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
    ALPHA=alpha;
}

