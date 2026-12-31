shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// What hangs in the air of each sea: leaves, snow, embers, mist, gold dust, violet sparks.
// Each mote keeps to a box that follows the captain and wraps round, so nothing is ever spawned.
uniform float clock;
uniform vec2 focus;
uniform vec2 air;
uniform float night;
uniform int kind;
uniform vec3 tone_a;
uniform vec3 tone_b;
uniform vec4 motion; // drift, fall, sway, size
varying vec4 shade;
varying float self;
const vec2 BOX=vec2(20.,34.);
const float TOP=7.;
void vertex(){
    vec4 r=INSTANCE_CUSTOM;
    self=r.w;
    float t=clock*(.75+.5*r.w);
    vec2 p=r.xy*BOX+air*motion.x*t+motion.z*vec2(sin(t*1.3+r.z*40.),cos(t*.9+r.x*50.));
    p=mod(p-focus,BOX)-BOX*.5+focus;
    float h=fract(r.z-motion.y*t/TOP);
    float y=h*TOP;
    float a=smoothstep(0.,.10,h)*(1.-smoothstep(.82,1.,h));
    float spin=t*(1.+2.*r.x)+r.y*6.28;
    vec2 q=VERTEX.xy*motion.w*(.6+.8*r.w);
    if(kind==1)q.y*=.42*abs(sin(spin*1.7))+.10;
    if(kind==5)q.x*=2.8;else q=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*q;
    vec3 w=vec3(p.x,y,p.y)+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y;
    float blink=(kind==4 || kind==6 || kind==7)?.45+.55*pow(.5+.5*sin(t*3.+r.y*30.),2.):1.;
    shade=vec4(mix(tone_a,tone_b,r.y),a*blink);
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
}
void fragment(){
    vec2 p=UV*2.-1.;
    float d=length(p);
    float a;
    vec3 c=shade.rgb;
    if(kind==1){
        // A leaf: two arcs and a lighter rib
        a=1.-smoothstep(.86,1.,length(vec2(p.x,abs(p.y)+.35))*1.02);
        c*=.85+.35*step(p.y,0.);
    }else if(kind==3)a=(1.-smoothstep(.45,1.,d))*.9;
    else if(kind==5)a=exp(-d*d*3.2)*.13;
    else{
        // A bright grain inside a soft halo
        a=(1.-smoothstep(.16,.26,d))+.38*exp(-d*d*5.);
        c=mix(c,vec3(1.),(1.-smoothstep(.0,.22,d))*.55);
    }
    ALBEDO=c*((kind==4||kind==6||kind==7)?1.:1.-.55*night);
    ALPHA=clamp(a,0.,1.)*shade.a;
}
