shader_type spatial;
render_mode unshaded,cull_disabled;
// The fortress of the siege: the skin of the battle islands, and on top of it haze, cracks with fire in them and the glow of the part that is called.
// Battle islands. Sun, sky and bounce are baked in the corners by tools/isles.py, as on the chart.
// Alpha: 1-80 sways, 128 falling water, 132 water strip, 140 still water of a lagoon, 160 lava (r heat), 180 lava strip, 200 own light.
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
// Lanterns of the home port: x, z, height, reach. Zero of them in battle.
// Older kits have no light of their own in the glass, so the port finds panes by their yellow. Islands need no guess.
uniform bool panes=true;
uniform int lamp_count=0;
uniform vec4 lamps[16];
#include "res://places.gdshaderinc"
const vec3 FOAM[9]={vec3(1.),vec3(.95,1.,.93),vec3(.80,.89,1.),vec3(1.),vec3(1.,.62,.30),vec3(.82,.93,.87),vec3(.95,1.,1.),vec3(.85,.74,1.),vec3(.55,1.,.92)};
uniform float haze=0.;
uniform float heat=0.;
uniform float flash=0.;
uniform vec3 struck=vec3(0.);
uniform float called=0.;
varying vec3 wp;
float glow(vec4 source){
    return source.w*pow(max(0.,1.-length(vec3(wp.xz-source.xy,wp.y-.74))/max(.001,source.z*1.72)),2.);
}
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float w=COLOR.a*255.;
    if(w>.5 && w<81.){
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
    if(w>190.){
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
        col=mix(col,FOAM[clamp(biome,0,8)],(1.-smoothstep(level-.03,level,wp.y))*.8);
        col*=1.-.15*smoothstep(.56,.74,texture(grain,wp.xz*.017+vec2(clock*.0042,clock*.0016)).g);
    }
    if(heat>.01 && own<.5){
        // Soot first, then cracks that open and glow as the part gives way.
        float patchy=texture(grain,wp.xy*.045+wp.zy*.03).g;
        col*=mix(1.,.50,heat*smoothstep(.62-.35*heat,.75,patchy+.12*sin(wp.y*1.3)));
        float line=abs(texture(grain,wp.xy*.085+wp.zx*.05).r-.5);
        float crack=1.-smoothstep(.012,.030+.022*heat,line);
        col=mix(col,mix(vec3(.10,.06,.05),vec3(1.5,.55,.12),smoothstep(.45,.9,heat)*(.65+.35*sin(clock*5.+wp.x))),crack*smoothstep(.12,.4,heat));
    }
    if(player_clear.z>.01 && wp.y>.5){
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
    col+=vec3(1.,.66,.22)*called*.08*(1.-own);
    // Only the stones round the hit light up, and they keep their colour.
    vec3 hurt=(wp-struck)*vec3(1.,1.,.45);
    col=mix(col,col*1.5+vec3(.34,.24,.13),clamp(flash,0.,1.)*exp(-dot(hurt,hurt)*.28));
    // Out of the mist: pale at the water, clearing from the top down.
    // In banks, never as one pale sheet: the near stones come out first, towers above the low fog.
    float bank=texture(grain,vec2(wp.x*.021+wp.z*.006,wp.y*.05-wp.z*.02)+vec2(clock*.006,0.)).a;
    float deep=clamp((-9.-wp.z)/26.,0.,1.);
    float mist=smoothstep(.25,1.05,haze*(1.55+.35*deep)+(bank-.5)*.9*haze-.018*max(0.,wp.y)*(1.-haze*haze));
    vec3 air=mix(mix(vec3(.66,.77,.83),vec3(.88,.93,.95),clamp(bank*.7+wp.y*.03,0.,1.)),vec3(.13,.19,.28),night);
    col=mix(col,air,mist*.95);
    ALBEDO=col;
}
