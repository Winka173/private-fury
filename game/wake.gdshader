shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
#include "res://sea_tone.gdshaderinc"
#include "res://wake_dye.gdshaderinc"
uniform sampler2D swell:repeat_enable,filter_linear_mipmap;
uniform float speed=0.;
uniform float pressure=1.;
uniform float heel=0.;
uniform float clock=0.;
uniform float night=0.;
uniform int dye=0;
void fragment(){
    vec2 p=(UV-.5)*vec2(8.,4.4);
    // The small pressure ridge belongs to the bow. Older foam lives in world space.
    vec4 q=texture(swell,p*vec2(.12,.17)+vec2(clock*.12,0.));
    vec3 n=vec3(q.g,q.a,smoothstep(.40,.62,q.a));
    float x=abs(p.x);
    float edge=abs(length(vec2(p.x*.327,p.y))-(1.02+.18*speed)+.2*(n.r-.5));
    float ridge=1.-smoothstep(.01,.19+.18*speed,edge);
    float foam=1.-smoothstep(.09,.31,abs(abs(p.y)-1.04-.11*speed+.21*(n.g-.5)));
    float aft=smoothstep(-3.,-.84,p.x);
    float fill=mix(foam,ridge,smoothstep(-.86,.92,p.x));
    float power=.05+speed*(.74+.52*smoothstep(1.,2.87,p.x))*(1.+.32*heel*sign(p.y));
    ALBEDO=at_sea(mix(vec3(.85,1.,1.),vec3(.19,.83,.96),night));
    if(dye>0)ALBEDO=wake_dye(dye,.35+.5*n.b,night);
    ALPHA=pressure*fill*aft*power*(.41+.6*n.b+.65*n.g)*(1.-smoothstep(3.62,4.,x));
}

