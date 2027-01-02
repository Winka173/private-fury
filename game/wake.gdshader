shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// The bow wave: a thin sheet of water on each side of the stem that rises, curls over and falls back along the hull, and a line of foam at the waterline.
// Mesh: fury/wakes.gd. x 0 at the stem, 1 where the sheet has fallen. y 0 at the water, 1 at the lip. z the side. UV2.x 0 sheet, 1 waterline.
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
#include "res://wake_dye.gdshaderinc"
uniform sampler2D swell:repeat_enable,filter_linear_mipmap;
uniform float speed=0.;
uniform float pressure=1.;
uniform float heel=0.;
uniform float clock=0.;
uniform float night=0.;
uniform int dye=0;
uniform vec3 hull=vec3(3.1,3.24,1.16);   // stern, nose, half beam, in units of the ship
uniform float seed=0.;
varying vec4 how;
varying vec3 at;
float beam(float x){
    float n=x/hull.y,s=-x/hull.x;
    float w=x>0.?(n>.77?mix(.58,.0,(n-.77)/.23):(n>.46?mix(.91,.58,(n-.46)/.31):mix(1.,.91,n/.46))):(s>.74?mix(.90,.54,(s-.74)/.26):1.);
    return w*hull.z;
}
void vertex(){
    float a=VERTEX.x,b=VERTEX.y,side=VERTEX.z;
    bool flat_=UV2.x>.5;
    float pace=clamp(speed*pressure,0.,1.2);
    vec3 p;
    if(flat_){
        // Hugs the planks from stem to stern.
        float x=mix(hull.y*.93,-hull.x*.94,a);
        float breath=.06*sin(x*3.+clock*2.1+side)+.05*sin(x*7.-clock*3.);
        p=vec3(x,.012,side*(beam(x)*.80+(b-.35)*(.34+.24*pace+breath)));
    }else{
        float x=hull.y*.95-a*(1.5+2.2*pace);
        float rise=smoothstep(0.,.13,a)*(1.-smoothstep(.22,1.,a));
        float beat=1.+.16*sin(clock*5.2+side*1.3+seed)+.10*sin(a*17.-clock*9.+seed);
        float lean=1.+.35*heel*side;
        float high=(.16+1.02*pace)*rise*beat*lean;
        // Up, then out and over: the lip hangs lower than the crest.
        float y=high*sin(min(b,1.)*2.25);
        float out_=.06+a*(.25+.75*pace)+high*.95*(1.-cos(b*1.9))*.62;
        p=vec3(x+.10*b*pace,y,side*(beam(x)*.78+out_));
    }
    how=vec4(a,b,side,flat_?1.:0.);
    at=p;
    VERTEX=p;
}
void fragment(){
    float pace=clamp(speed*pressure,0.,1.2);
    vec2 run=vec2(at.x*.30+clock*(.25+.55*pace)+seed,how.z*3.1+how.y*.22+at.z*.08);
    vec4 n=texture(swell,run);
    float cells=texture(swell,run*vec2(1.5,2.1)+n.ga*.1).b;
    vec3 col;
    float alpha;
    if(how.w>.5){
        float w=1.-smoothstep(.15,1.,how.y);
        float foam=lace(w*(.50+.55*pace)*(1.-.35*how.x)*(.7+.6*n.a),cells,n.r,.07);
        float wet=(1.-smoothstep(.35,.9,how.y));
        col=mix(vec3(.02,.12,.18),at_sea(froth_tone(.9,night)),foam);
        alpha=max(foam*.92,wet*.30)*smoothstep(0.,.03,how.x)*(1.-smoothstep(.93,1.,how.x));
    }else{
        // Clear green water at the foot, white where it tears.
        float streak=texture(swell,vec2(at.x*.22+clock*(.3+.5*pace)+seed,how.y*.55+how.z)).a;
        float white=smoothstep(.25,.62,how.y*.75+streak*.55-.12+.30*how.x);
        col=mix(at_sea(vec3(.42,.78,.84))*mix(vec3(1.),vec3(.30,.40,.55),night),at_sea(froth_tone(1.,night)),white);
        float torn=smoothstep(-.02,.06,1.02-how.y*(.55+.75*n.b)-how.x*how.x*(.5+.5*cells));
        alpha=torn*mix(.55,.96,white)*(1.-smoothstep(.55,1.,how.x))*smoothstep(.03,.22,pace)*smoothstep(0.,.12,how.x-.05*how.y);
    }
    if(dye>0){
        col=mix(col,wake_dye(dye,.75,night),.8);
        if(dye==5)alpha*=.6;
    }
    ALBEDO=col;
    ALPHA=alpha;
}
