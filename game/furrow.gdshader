shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// The furrow a hull leaves: two arms that open behind it and churned water between, all of it older the further back it lies.
// Written once per step by fury/wakes.gd and never touched again. MODEL_MATRIX is a store, one end of the step in [0].xyz and [2].xyz, the other in [1] and [3]:
// place x, place z, when / across x, across z, pace. INSTANCE_CUSTOM: size of the ship, bought look, way sailed so far, weight.
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
#include "res://wake_dye.gdshaderinc"
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float paper=0.;
uniform bool fine=true;
uniform vec2 run=vec2(0.);  // only in port, where the water has to run past a ship at rest
varying vec4 how;      // across in world units, way sailed, age in seconds, pace
varying vec4 what;     // size, look, weight, half width
varying vec2 world;
void vertex(){
    float v=VERTEX.z;
    vec2 a=MODEL_MATRIX[0].xy,b=MODEL_MATRIX[1].xy;
    vec2 na=MODEL_MATRIX[2].xy,nb=MODEL_MATRIX[3].xy;
    float far=length(b-a);
    // A curve through both ends, so a turning ship draws no corners.
    vec2 ta=vec2(na.y,-na.x)*far,tb=vec2(nb.y,-nb.x)*far;
    float v2=v*v,v3=v2*v;
    vec2 mid=(2.*v3-3.*v2+1.)*a+(v3-2.*v2+v)*ta+(3.*v2-2.*v3)*b+(v3-v2)*tb;
    vec2 n=normalize(mix(na,nb,v)+vec2(1e-5));
    float age=clock-mix(MODEL_MATRIX[0].z,MODEL_MATRIX[1].z,v);
    float pace=mix(MODEL_MATRIX[2].z,MODEL_MATRIX[3].z,v);
    float size=INSTANCE_CUSTOM.x;
    float dye=INSTANCE_CUSTOM.y;
    float half_=size*.78+age*(.22+1.02*pace)*sqrt(size);
    if(dye>4.5 && dye<5.5)half_*=1.25;
    float x=VERTEX.x*(half_+.42*size);
    vec2 at=mid+n*x;
    world=at+run;
    how=vec4(x,INSTANCE_CUSTOM.z+far*v,age,pace);
    what=vec4(size,dye,INSTANCE_CUSTOM.w,half_);
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at.x,.027,at.y,1.);
    if(age>6.5)POSITION=vec4(0.,0.,-9.,1.);
}
float speck(vec2 c){return fract(sin(dot(c,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
    float size=what.x;
    float life=(1.7+1.5*clamp(how.w,0.,1.))*sqrt(size);
    int look=int(what.y+.5);
    if(look==5)life*=1.25;
    float u=clamp(how.z/life,0.,1.);
    if(u>=1.)discard;
    // Over the last third everything goes to nothing.
    float fade=1.-smoothstep(.45,1.,u);
    vec4 n=texture(grain,world*.085);
    vec4 k=texture(grain,world*.27+n.ga*.10);
    float cells=texture(grain,world*.33+n.ag*.16).b;
    float far=abs(how.x);
    float half_=what.w;
    // The arms: short crests laid like tiles, each a little further out than the last.
    float tile=how.y/size*.58+far/size*.62;
    float step_=fract(tile);
    float own=speck(vec2(floor(tile),sign(how.x)));
    float wander=(n.a-.5)*.55*size*(.3+u)+(.34*step_-.18)*size*(.25+.9*u);
    float off=far-half_+wander;
    // Every crest is broad where it starts and trails off inward and aft, like one barb of a feather.
    float thick=size*.13;
    float barb=size*(.20+(.35+1.25*smoothstep(0.,.5,u))*(1.-step_)*(.6+.7*own));
    float arm=off>0.?1.-smoothstep(0.,thick*.7,off):1.-smoothstep(thick,thick+barb,-off);
    arm*=(.45+.55*smoothstep(0.,.12,step_))*(1.-.55*step_*smoothstep(.0,thick*2.,-off));
    arm*=mix(1.,.45+.85*own,smoothstep(.05,.5,u));
    arm*=1.-smoothstep(.15,.95,u)*.80;
    // The churn: as wide as the stern, boiling first, then a lace that the sea closes over.
    float core=size*(.62+.50*smoothstep(0.,.5,u))*(.86+.34*(n.g-.5)+.20*(k.a-.5));
    float churn=1.-smoothstep(core*.45,core*1.08,far);
    churn*=mix(1.02,.0,smoothstep(.0,.52,u))*(.66+.70*n.a);
    float between=(1.-smoothstep(half_*.5,half_,far))*.34*(1.-smoothstep(.10,.75,u))*smoothstep(.02,.15,u)*(.1+1.4*k.a);
    float power=max(max(arm*.96,churn),between)*fade*clamp(.28+how.w*.95,0.,1.);
    float soft=.055+.05*u;
    float foam=lace(power,cells,k.r,soft);
    // Water full of air lies under it, a tone lighter than the sea.
    float air_=clamp(max(churn*1.1,arm*.75),0.,1.)*fade;
    // The side of each bubble that looks away from the sun is a shade darker: foam has a body.
    float lit=fine?clamp(.72+(cells-texture(grain,(world+vec2(.055,-.045))*.42+n.ag*.16).b)*1.7+.35*(k.g-.5),0.,1.):.85;
    vec3 col=mix(froth_tone(.10,night),froth_tone(lit,night),foam);
    float alpha=max(foam*.94,air_*.30);
    col=at_sea(col);
    if(look>0){
        float thing=0.;
        vec3 tint=wake_matter(look,world,clock,how.z,u,thing);
        col=mix(wake_dye(look,look==6?.15+.25*n.a:foam*lit,night),tint,thing);
        alpha=max(alpha,thing*fade*(1.-smoothstep(half_*.8,half_*1.1,far)));
        if(look==5)alpha=max(alpha*.35,(1.-smoothstep(half_*.3,half_*1.1,far))*fade*.78*smoothstep(.25,.70,n.a*.6+k.a*.5));
        if(look==6)alpha=max(smoothstep(.45,.55,foam)*.9,air_*.35);
    }
    if(paper>.5 && look==0){
        col=vec3(.115,.170,.400);
        alpha=smoothstep(.45,.55,foam)*.72*fade;
    }
    ALBEDO=col;
    // It begins in a point, not at a cut.
    ALPHA=alpha*what.z*smoothstep(0.,.10,how.z)*(run==vec2(0.)?smoothstep(0.,2.2*size,how.y+.8*size*(k.a-.5)):1.);
}
