shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
uniform sampler2D noise_map:repeat_enable,filter_linear_mipmap;
uniform float clock;
uniform float night;
uniform vec2 flow;
uniform float paper=0.;  // 1 on the Living Chart: water is drawn with a pen there
varying float age;
varying float strength;
varying float kind;
varying vec2 world;
void vertex(){
    kind=INSTANCE_CUSTOM.y;
    strength=INSTANCE_CUSTOM.z;
    float seconds=max(0.,clock-INSTANCE_CUSTOM.x);
    float life=kind>6.5?1.83:(kind>5.5?.94:(kind==4.?3.2:(kind==3.?1.56:(kind==2.?1.04:(.78+2.16*strength)))));
    age=min(seconds/life,1.);
    float drift=1.-exp(-seconds*.72);
    if(kind==0.)VERTEX.x+=drift*(.25+.88*strength);
    if(kind==2.)VERTEX.x+=drift*.39;
    if(kind>5.5){
        VERTEX.xz*=.53+age*.81;
        VERTEX.x+=age*.135;
    }
    if(kind==5.){
        VERTEX.x+=min(seconds,1.)*1.2;
        VERTEX.z*=.65+age*2.;
        age=min(seconds/1.08,1.);
    }
    if(kind==4.)VERTEX.x+=age*1.16;
    if(kind==1.||kind==3.)VERTEX.xz*=.68+age*.65;
    if(age>=1.)VERTEX=vec3(0.);
    if(kind<3. || kind>5.5){
        vec3 drift_local=transpose(mat3(MODEL_MATRIX))*vec3(flow.x,0.,flow.y);
        VERTEX.xz+=drift_local.xz*.13*drift*drift;
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 p=UV*2.-1.;
    vec4 n=texture(noise_map,world*.20+clock*vec2(.012,-.020));
    vec4 m=texture(noise_map,world.yx*.41+n.ga*.08);
    float cells=texture(noise_map,world*.44+n.ag*.16).b;
    float edge=length(p);
    float cover=1.-smoothstep(.55,1.,edge);
    float whole=0.;      // how much foam, 1 whole, 0 none
    float opacity=1.;
    float lit=.80+.5*(m.g-.5);
    if(kind==8.){
        vec2 seed=UV*4.2;
        vec2 q=fract(seed)-.5;
        float j=fract(41.22*sin(dot(floor(seed),vec2(19.5,2.7))));
        float f=clamp(age*1.7-j*.48,0.,1.);
        float radius=.095+.22*f;
        float dist=length(q+vec2(j-.5,.5-j)*.24);
        float bubble=1.-smoothstep(.0,.073,abs(dist-radius));
        whole=1.;
        opacity=cover*bubble*smoothstep(.01,.08,f)*(1.-smoothstep(.43,1.,f));
    }else if(kind>5.5){
        // Where something fell in: a ring that runs out, uneven, thinner as it grows, and a boil in the middle that soon closes.
        float a=atan(p.y,p.x);
        float run=1.-(1.-age)*(1.-age);
        float round_=mix(.16,.78,run)*(1.+.07*sin(a*3.+world.x+world.y)+.16*(n.a-.5));
        float thick=mix(.20,.10,run);
        float ring=edge>round_?1.-smoothstep(0.,thick*.5,edge-round_):1.-smoothstep(0.,thick*1.9,round_-edge);
        float gap=.55+.9*(m.a-.25);
        whole=ring*mix(1.25,.38,age)*mix(1.,clamp(gap,0.,1.2),age);
        float boil=(1.-smoothstep(.10,.16+.34*run,edge+.25*(n.g-.5)))*(1.-smoothstep(.0,kind<6.5?.55:.8,age));
        whole=max(whole,boil*(kind<6.5?.95:.62)*(.5+m.a));
        if(kind>6.5)whole=max(whole,(1.-smoothstep(round_*.6,round_,edge))*.34*(1.-age));
    }else if(kind==0.||kind==2.){
        float band=abs(p.x+.34*(n.a-.5)+.35*p.y*p.y-.12);
        float ridge=1.-smoothstep(.0,.20+age*.34,band);
        whole=cover*ridge*mix(1.1,.45,age)*(.65+.7*m.a);
    }else if(kind==5.){
        float wave=abs(p.x+.5*p.y*p.y-.18+(m.a-.5)*.4);
        whole=cover*(1.-smoothstep(.04,.42,wave))*.9;
    }else if(kind==4.){
        // A gust: one long thread that frays.
        float line=abs(p.y+.18*(n.g-.5)+.14*sin(p.x*3.4+age));
        float streak=texture(noise_map,vec2(p.x*.21-age*.5,p.y*.9)).a;
        whole=1.;
        opacity=cover*smoothstep(.45,.75,streak)*.22*(1.-smoothstep(.02,.16,line));
    }else{
        float crest=1.-smoothstep(.02,.20,abs(edge-.26-age*.50+(n.a-.5)*.24));
        whole=cover*(.55*(1.-age)*(.5+m.a)+crest*.75*(1.-.5*age));
    }
    float foam=kind==8.||kind==4.?1.:lace(whole*(.55+.45*min(strength,1.)),cells,m.r,.06+.05*age);
    ALBEDO=at_sea(froth_tone(lit,night));
    // Water full of air round the foam, a tone lighter than the sea.
    float alpha=kind==8.||kind==4.?opacity:max(foam*.92,clamp(whole,0.,1.)*(kind>5.5?0.:.16));
    // Pen strokes have an edge.
    if(paper>.5){
        ALBEDO=vec3(.115,.170,.400);
        alpha=smoothstep(.34,.44,alpha)*.68;
    }
    ALPHA=alpha*min(strength,1.)*(1.-smoothstep(.45,1.,age))*smoothstep(.0,.054,age);
}
