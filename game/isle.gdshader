shader_type spatial;
render_mode unshaded,cull_disabled;
// Battle islands. Sun, sky and bounce are baked in the corners by tools/isles.py, as on the chart.
// Alpha: 1-80 sways (1 stands still: made by hand, no ice look), 128 falling water, 132 water strip, 140 still water of a lagoon, 160 lava (r heat), 180 lava strip, 200 own light.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform sampler2D sources:filter_nearest,repeat_disable;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float storm=0.;
uniform float bolt=0.;
uniform float wind=0.;
uniform float breeze=.42;
uniform float blast_age=8.;
uniform vec2 blast_origin;
uniform vec3 player_clear=vec3(0.);
uniform int biome=0;
// Small things afloat never open for the player: their lamp stays lit.
uniform bool whole=false;
// The Living Chart: where the reader is. Land further off is only a drawing; it stands up as he comes near.
uniform vec3 reader=vec3(0.);
// Lanterns of the home port: x, z, height, reach. Zero of them in battle.
// Older kits have no light of their own in the glass, so the port finds panes by their yellow. Islands need no guess.
uniform bool panes=true;
uniform int lamp_count=0;
uniform vec4 lamps[16];
#include "res://places.gdshaderinc"
const vec3 FOAM[12]={vec3(1.),vec3(.95,1.,.93),vec3(.80,.89,1.),vec3(1.),vec3(1.,.62,.30),vec3(.82,.93,.87),vec3(.95,1.,1.),vec3(.85,.74,1.),vec3(.55,1.,.92),vec3(1.,.93,.88),vec3(.92,1.,.96),vec3(.17,.24,.50)};
varying vec3 wp;
varying float sketch;
varying vec3 home;      // the place on the island itself
float glow(vec4 source){
    return source.w*pow(max(0.,1.-length(vec3(wp.xz-source.xy,wp.y-.74))/max(.001,source.z*1.72)),2.);
}
// Shallow water shut in by sand: the beach runs under it, then ripples, then coral, and blue only in the middle. out_: 0 middle, 1 shore.
vec3 lagoon(float out_,vec2 p,vec4 n){
    bool lit=biome==8;
    vec4 b=texture(grain,p*.21+.3);
    vec4 c=texture(grain,p*.46+n.ga*.05);
    vec3 sand=lit?vec3(.52,.74,.80):vec3(.98,.87,.78);
    vec3 shallow=lit?vec3(.17,.80,.78):vec3(.55,.82,.88);
    vec3 mid=lit?vec3(.05,.50,.60):vec3(.34,.58,.86);
    vec3 deep=lit?vec3(.02,.22,.38):vec3(.24,.37,.72);
    float d=out_+.13*(b.a-.5)+.05*(c.a-.5);
    vec3 col=mix(deep,mid,smoothstep(.18,.50,d));
    col=mix(col,shallow,smoothstep(.46,.74,d));
    col=mix(col,sand*.86,smoothstep(.72,.90,d));
    // Ripples of sand seen through the shallows.
    float comb=sin(dot(p,vec2(5.2,8.4))+2.6*sin(p.x*1.6)+4.*(n.g-.5));
    col*=1.+.07*comb*smoothstep(.55,.78,d);
    // Heads of coral, three colours, dark at the foot.
    float field=smoothstep(.50,.62,b.g+.12*(c.a-.5))*smoothstep(.34,.48,d)*(1.-smoothstep(.72,.82,d));
    float knob=c.b;
    vec3 coral=mix(lit?vec3(.10,.62,.66):vec3(.86,.45,.55),lit?vec3(.36,.96,.74):vec3(.96,.70,.48),smoothstep(.42,.58,b.b));
    col=mix(col,col*.58,field*smoothstep(.05,.25,knob));
    col=mix(col,mix(coral*.62,coral,smoothstep(.40,.80,knob)),field*smoothstep(.22,.38,knob)*.80);
    // Light that plays on the bottom.
    float net=texture(grain,p*.17+n.ga*.08+vec2(-clock*.010,clock*.007)).r;
    col+=mix(vec3(.16,.20,.16),vec3(.10,.26,.24),float(lit))*smoothstep(.30,.9,net)*smoothstep(.15,.6,d);
    if(lit)col+=vec3(.10,.75,.62)*pow(texture(grain,p*.30+clock*.006).b,3.)*(1.-smoothstep(.3,.9,d))*(.45+.55*sin(clock*1.2+p.x*2.));
    // A thin edge of foam that breathes, and the wet sand it leaves.
    float at=out_+.045*(c.a-.5)+.030*(b.a-.5);
    float tide=.925+.012*sin(clock*1.1+p.x*1.3)+.008*sin(clock*1.9+p.y*2.1);
    col=mix(col,sand*.80,smoothstep(tide,tide+.02,at));
    float foam=(1.-smoothstep(.0,.020,abs(at-tide)))*.95+(1.-smoothstep(.0,.014,abs(at-tide+.075)))*.35*c.a;
    return mix(col,vec3(1.,1.,.98),clamp(foam,0.,1.)*(lit?.72:.9));
}
void vertex(){
    home=VERTEX;
    sketch=0.;
    if(reader.z>.5){
        float far=length((MODEL_MATRIX*vec4(0.,0.,0.,1.)).xz-reader.xy);
        float up=1.-smoothstep(11.6,16.6,far);
        sketch=1.-smoothstep(.35,1.,up);
        // Up like a page of a pop-up book, a little too far, and back.
        VERTEX.y*=max(.012,up*up*(3.-2.*up)+.30*sin(3.14159*up)*up);
    }
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float w=COLOR.a*255.;
    if(w>1.5 && w<81.){
        float s=w/80.;
        float jolt=sin(blast_age*16.)*exp(-blast_age*3.5)*(1.-smoothstep(0.,9.,distance(wp.xz,blast_origin)));
        float sway=(.55+breeze)*sin(clock*1.9+wp.x*.8+wp.z*.6)+.4*sin(clock*3.9+wp.z*2.);
        VERTEX.xz+=s*(vec2(cos(wind),sin(wind))*(.10+.17*sway)+vec2(.9,-.3)*jolt);
        VERTEX.y+=s*.05*sin(clock*2.6+wp.x*2.);
    }
}
void fragment(){
    float w=COLOR.a*255.;
    vec3 col=COLOR.rgb;
    float own=0.;
    // The lagoon of the two late seas. Its place on the island is known: tools/isles.py, pool(0,.35,2.7).
    vec2 from=vec2(home.x,-home.z-.35);
    float way=atan(from.y,from.x);
    float out_=length(from)/(2.7*(1.+.06*sin(3.*way)+.03*sin(5.*way+1.)));
    if(w>190. && (biome==8||biome==9) && home.y<.075 && home.y>.03 && out_<1.03){
        own=biome==8?.75:.35;
        col=lagoon(out_,wp.xz,texture(grain,wp.xz*.13+vec2(clock*.012,-clock*.016)));
    }else if(w>190.){
        own=1.;
        col*=1.05+.22*sin(clock*2.1+wp.x*1.7+wp.z*1.3);
        col+=col*col*.35;
    }else if(w>172.){
        own=1.;
        float edge=min(COLOR.r,1.-COLOR.r)*2.;
        col=melt(grain,vec2(COLOR.r*.26,COLOR.g*4.2),smoothstep(-.10,.75,edge)*(1.-.6*COLOR.b),clock,-clock*.085);
    }else if(w>150.){
        own=1.;
        col=melt(grain,vec2(wp.x+wp.y*.5,wp.z-wp.y*.7)*.36,COLOR.r,clock,clock*.012);
    }else if(w>134.){
        vec4 n=texture(grain,wp.xz*.13+vec2(clock*.012,-clock*.016));
        float net=texture(grain,wp.zx*.17+n.ga*.08+vec2(-clock*.010,clock*.007)).r;
        col=col*(.80+.30*n.g)+vec3(.20,.26,.24)*smoothstep(.45,.85,net+.3*(n.a-.5));
    }else if(w>130.){
        float hole;
        col=falls(grain,COLOR.rgb,clock,hole);
        if(hole>.5)discard;
    }else if(w>100.){
        float f=texture(grain,vec2((wp.x-wp.z*.6)*.36,wp.y*.13+clock*.30)).a;
        float g=texture(grain,vec2((wp.x-wp.z*.5)*.7,wp.y*.10+clock*.42)).g;
        float h=texture(grain,vec2((wp.x-wp.z*.55)*.95,wp.y*.07+clock*.36)).b;
        col*=mix(vec3(.50,.68,.86),vec3(1.08),smoothstep(.25,.80,f*.55+g*.35+h*.28));
    }else{
        // Wet foot of the island, and a thread of foam that climbs with each wave.
        float level=.040+.022*sin(clock*1.3+wp.x*1.7+wp.z);
        col=mix(col,col*vec3(.52,.62,.66),1.-smoothstep(level,level+.10,wp.y));
        col=mix(col,FOAM[clamp(biome,0,11)],(1.-smoothstep(level-.03,level,wp.y))*.8);
        col*=1.-.15*smoothstep(.56,.74,texture(grain,wp.xz*.017+vec2(clock*.0042,clock*.0016)).g);
    }
    if(sketch>.001){
        float lum=dot(COLOR.rgb,vec3(.35,.50,.15));
        float hatch=step(.58,fract((wp.x-wp.z*.8)*4.6+.15*sin(wp.z*7.)))*smoothstep(.52,.34,lum);
        float pen=max(hatch,smoothstep(.20,.13,lum));
        float edge=smoothstep(.10,.26,fwidth(lum));
        col=mix(col,mix(vec3(.90,.78,.55),vec3(.115,.170,.400),clamp(max(pen,edge)*.85,0.,1.)),sketch);
    }
    if(biome==3 && w<.5 && !whole){
        // Ice has no black in it: what is in the shade is deep blue-green, and light comes through the thin edges.
        float lum=dot(col,vec3(.30,.55,.15));
        float cold=smoothstep(.05,-.02,col.r-col.b);
        vec3 deep_ice=mix(vec3(.10,.42,.56),vec3(.40,.78,.90),smoothstep(.05,.55,lum));
        col=mix(col,deep_ice,cold*(1.-smoothstep(.42,.70,lum))*.85);
        float flaw=abs(texture(grain,wp.xz*.11+wp.y*.23).a-.5);
        col+=vec3(.30,.42,.42)*cold*(1.-smoothstep(.004,.022,flaw))*(1.-smoothstep(.80,.97,lum));
        col+=vec3(.03,.12,.13)*cold*(1.-smoothstep(.0,.9,wp.y))*smoothstep(.95,.6,lum);
    }
    if(!whole && player_clear.z>.01 && wp.y>.5){
        if(veiled(wp,player_clear,FRAGCOORD.xy))discard;
    }
    col=mix(col,col*vec3(.70,.74,.86),storm*(1.-own));
    col*=mix(vec3(1.),vec3(1.14,.82,.62),amber*(1.-own));
    vec3 dusk=col*vec3(.27,.36,.58)+vec3(.012,.026,.060);
    // Lit windows are the only strong yellow in the baked colours.
    float glass=1.-smoothstep(.02,.07,abs(COLOR.r-COLOR.g*1.16)+abs(COLOR.b-COLOR.g*.53));
    dusk=mix(dusk,vec3(1.,.78,.34),glass*step(.45,COLOR.r)*step(w,1.)*.85*float(panes));
    col=mix(col,mix(dusk,col*1.12,own),night);
    col+=vec3(.34,.49,.71)*bolt*.35;
    vec3 skin=w>130. && w<190. ? col:COLOR.rgb;
    col+=skin*vec3(1.,.50,.18)*.9*(glow(texelFetch(sources,ivec2(0,0),0))+glow(texelFetch(sources,ivec2(1,0),0))+glow(texelFetch(sources,ivec2(2,0),0)));
    if(lamp_count>0 && night>.01){
        float warm=0.;
        for(int i=0;i<lamp_count;i++){
            vec3 q=wp-vec3(lamps[i].x,lamps[i].z,lamps[i].y);
            warm+=1./(1.+dot(q,q)*5./(lamps[i].w*lamps[i].w));
        }
        col+=skin*vec3(1.35,.80,.34)*pooled(warm)*(.92+.08*sin(clock*7.+wp.x))*night*.62*(1.-own);
    }
    ALBEDO=col;
}
