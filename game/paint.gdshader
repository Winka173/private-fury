shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://rime.gdshaderinc"
uniform bool fine=true;
uniform float blast_age=8.;
uniform vec2 blast_origin;
uniform vec3 kick;
uniform vec2 spar_hit;
uniform vec4 tear;
uniform bool shattered=false;
uniform bool empty_rack=false;
uniform int rig_mask=7;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float storm=0.;
uniform float bolt=0.;
uniform bool dramatic=false;
uniform vec4 livery=vec4(0.);
uniform float refit=-1.;
uniform bool spectral=false;
uniform float wraith=0.;
uniform float soaked=0.;
uniform bool treasure=false;
uniform int biome=-1;
uniform int beast=0;
uniform float frost=0.;
uniform vec3 dye=vec3(1.);
uniform vec3 contact;
uniform sampler2D marks:filter_nearest,repeat_disable;
uniform sampler2D sources:filter_nearest,repeat_disable;
uniform bool broken_rig=false;
uniform float canvas_damage=0.;
uniform float slack=0.;
uniform float afloat=0.;
uniform vec3 player_clear=vec3(0.);
uniform float fallen=1.;
varying vec3 world_point;

float glow(vec4 source){
    vec2 q=world_point.xz-source.xy;
    float d=length(vec3(q,world_point.y-.74));
    return source.w*pow(max(0.,1.-d/max(.001,source.z*1.72)),2.);
}
uniform float bruise=0.;
uniform float flash=0.;
uniform float wear=0.;
uniform float embers=0.;
uniform float wind=0.;
uniform float breeze=.42;
uniform bool vessel=false;
uniform float foe=0.;
uniform bool is_land=false;
uniform sampler2D visibility_map:filter_linear,repeat_disable;
varying vec3 local_pos;
varying vec2 uv_light;

void vertex(){
    local_pos=VERTEX;
    if(beast==1) {
        float d=length(VERTEX.xz);
        float a=atan(VERTEX.x+.0001,VERTEX.z);
        float weight=smoothstep(1.38,4.1,d);
        VERTEX.y+=weight*.49*sin(clock*3.6+d*1.8+3.*a);
        VERTEX.xz+=weight*.085*cos(clock*3.+a*2.)*vec2(VERTEX.z,-VERTEX.x);
    } else if(beast==2) {
        VERTEX.z+=smoothstep(1.1,3.8,-VERTEX.x)*sin(clock*5.+VERTEX.x)*.52;
    }
    uv_light=vec2(VERTEX.x,dot(VERTEX.yz,vec2(-.6691306,.7431448)))/16.+.5;
    float w=COLOR.a;
    if(is_land && w>.03){
        vec3 org=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
        float sway=sin(clock*2.25+org.z*.78)+.44*cos(org.x*3.+clock*4.7);
        float jolt=sin(blast_age*16.)*exp(-blast_age*3.5)*(1.-smoothstep(.0,8.,distance(org.xz,blast_origin)));
        VERTEX.xz+=w*(vec2(cos(wind),sin(wind))*(breeze*.32*sway+.075)+vec2(1.,-.38)*jolt*1.28);
    }
    if(vessel){
        float driven=(.61+.54*breeze)*(.63+.37*cos(wind));
        if(w>.055 && w<.45){
            float edge=smoothstep(.12,1.24,abs(VERTEX.z));
            float flutter=sin(clock*5.7+VERTEX.y*5.2+VERTEX.z*2.7);
            float panel=.5+.5*cos(VERTEX.z*15.+VERTEX.y*1.7);
            if(tear.w>0.){
                vec3 delta=VERTEX-tear.xyz;
                float loose=tear.w*exp(-1.62*abs(delta.x)-.64*abs(delta.z))*smoothstep(.0,.65,-delta.y);
                VERTEX.y-=loose*(.39+.18*edge);
                VERTEX.x+=loose*(.19+.14*sin(clock*6.3+delta.z*4.));
            }
            float pressure=max(0.,1.-edge)*(.045+.155*driven);
            float ripple=sin(clock*2.52+VERTEX.y*2.4+VERTEX.z*3.5);
            VERTEX.x+=.046*driven*ripple*(1.-edge*.79);
            VERTEX.y+=.023*edge*sin(clock*4.53+VERTEX.z*5.7+VERTEX.y);
            VERTEX.x+=(.055*flutter+.108*driven+.017*panel)*edge+pressure;
            VERTEX.z+=kick.z*.11*exp(-abs(VERTEX.x-kick.x))*sin(kick.y*31.);
            VERTEX.z+=.106*sin(wind)*edge;
            float fold=sin(VERTEX.z*8.+VERTEX.y*1.4);
            VERTEX.x+=slack*(.13*fold-.24)*(1.-edge*.38);
            VERTEX.y-=slack*(.18+.19*abs(fold))*(1.-edge);
            VERTEX.z*=1.-.38*slack;
            VERTEX.z+=kick.z*.077*sin(28.*kick.y-1.54*VERTEX.y)*edge;
        }
        if(w<.01 && VERTEX.y>1.33 && abs(VERTEX.z)>.18)
            VERTEX.z+=.011*breeze*sin(VERTEX.y*2.+clock*3.4);
        if(w>.6 && w<.88)VERTEX.z+=(.13+.24*breeze)*sin(wind+VERTEX.x*1.3+clock*3.1);
        if(spar_hit.y!=0. && !broken_rig)
            VERTEX.z+=.14*spar_hit.y*exp(-2.*abs(VERTEX.x-spar_hit.x))*smoothstep(1.,4.6,VERTEX.y);
        float broken=broken_rig?0.:.34*smoothstep(.62,.96,wear);
        if(broken>0. && VERTEX.y>2.51 && VERTEX.x<.96+.68*VERTEX.z){
            float tilt=broken*.91*fallen;
            vec2 top=VERTEX.yz-vec2(2.51,0.);
            VERTEX.yz=vec2(top.x*cos(tilt)-top.y*sin(tilt)+2.51,top.x*sin(tilt)+top.y*cos(tilt));
        }
    }
    if(w>.91 && !broken_rig){
        float lever=max(abs(VERTEX.z)-.79,0.);
        VERTEX.x+=lever*.405*sin(clock*4.2);
        VERTEX.y+=lever*.138*cos(clock*4.2);
    }else if(w<=.91){
        VERTEX.z+=min(w,.67)*.107*sin(clock*5.1+VERTEX.x*6.7+VERTEX.z);
        if(w>.6)VERTEX.y+=.042*sin(clock*4.7+VERTEX.x*5.45);
    }
    world_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    if(soaked>.001 && w>.055 && w<.45){
        float wet=min(1.,soaked)*(1.-smoothstep(-.18,1.38,world_point.y));
        float skin=.012+.028*sin(clock*3.5+world_point.x*1.8+world_point.z*3.);
        float dy=min(0.,skin-world_point.y)*wet;
        VERTEX+=transpose(mat3(MODEL_MATRIX))*vec3(0.,dy,0.)/max(.01,dot(MODEL_MATRIX[1].xyz,MODEL_MATRIX[1].xyz));
        world_point.y+=dy;
    }
}

void fragment(){
    vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    if(n.z<0.){n=-n;}
    n=mat3(INV_VIEW_MATRIX)*n;
    vec3 dir=normalize(vec3(-.74,1.,.34));
    vec3 col=COLOR.rgb;
    if(COLOR.a>.06)col*=dye;
    // A true hash. The old gradient noise drew zebra stripes on scorched sails.
    float noise=fract(sin(dot(floor(local_pos.xz*67.+local_pos.y*31.),vec2(12.99,78.23)))*4375.85)-.5;
    float lambert=max(0.,dot(n,dir));
    if (is_land){
        vec2 mask=texture(visibility_map,uv_light).rg;
        float ao=mask.r;
        float shade=mask.g;
        float sky=smoothstep(-.56,.99,n.y);
        vec3 ambient=mix(vec3(.63,.65,.74),vec3(.834,.842,.864),sky);
        vec3 beam=vec3(.404,.372,.294)*(.32+.68*lambert);
        col*=ambient*(1.-.54*ao)+beam*(1.-shade)*1.14;
        if(COLOR.a>.03){
            if(fine){
                vec3 seed=floor(local_pos*vec3(15.,18.,15.));
                float fleck=fract(dot(seed,vec3(.411,.127,.387))+.41*sin(dot(seed,vec3(.68,1.36,.81))));
                col*=.85+.23*fleck+.13*smoothstep(.68,.96,fleck);
            }
            float leaf=smoothstep(.08,.9,abs(dot(n,dir)));
            col*=.84+.33*leaf+.08*sin(local_pos.y*37.+local_pos.x*9.);
            col+=vec3(.068,.083,.016)*leaf*(1.-shade);
        }else if(fine){
            float strata=sin(local_pos.y*21.+local_pos.x*1.8+local_pos.z*.68);
            float cliff=(1.-smoothstep(.55,1.4,local_pos.y))*(1.-sky*.83);
            col*=1.+cliff*(.132*strata+.11*noise);
            float moss=smoothstep(.08,.28,local_pos.y)*(1.-smoothstep(.29,.46,local_pos.y+.05*noise));
            col=mix(col,col*vec3(.54,.91,.48),moss*.7);
            float canopy=smoothstep(.1,.9,shade)*(1.-smoothstep(1.,2.5,local_pos.y));
            col*=1.+.081*canopy*breeze*sin(local_pos.x*11.+sin(local_pos.z*8.+clock*1.3)+clock*2.);
        }
        col*=mix(vec3(1.),vec3(.799,.832,.91),shade);
        col*=1.+noise*.09;
        col+=vec3(.016,.026,.038)*ao;
        if(biome==3){
            float snow=smoothstep(.12,.75,n.y+noise*.13);
            col=mix(col*vec3(.68,.86,1.18),vec3(.81,.93,1.)*(.68+.32*lambert),snow*.84);
        }else if(biome==4){
            if(col.g>col.r)col=col.grb*vec3(1.25,.61,.47);
            col*=vec3(1.,.82,.69);
        }else if(biome==5 || biome==7){
            col=mix(col,vec3(dot(col,vec3(.31,.48,.21))),.55)*vec3(.65,.69,.98);
        }else if(biome==6){
            col*=vec3(.76,1.03,1.24);
        }
    }else{
        float cloth=step(.058,COLOR.a)*(1.-step(.9,COLOR.a));
        // Sun shines through canvas: a sail turned away keeps its colour instead of falling to the grey of the shade.
        float canvas=vessel && beast==0?cloth:0.;
        float lit=max(lambert,mix(cloth*.59*abs(dot(n,dir)),.58+.42*abs(dot(n,dir)),canvas));
        vec3 key=vec3(.46,.415,.330)*lit;
        vec3 fill=mix(vec3(.663,.672,.75),vec3(.817,.809,.823),max(n.y,canvas*.85));
        col*=fill+key;
        if(vessel && beast==0){
            vec3 p=local_pos;
            float u=p.x+.17*p.z;
            float v=p.y+.042*p.z;
            float height=world_point.y;
            float brass=step(COLOR.b*2.,COLOR.r)*step(COLOR.r*.58,COLOR.g)*step(.44,COLOR.r);
            vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
            float gloss=pow(max(0.,dot(n,normalize(dir+eye))),26.);
            if(cloth>.5){
                float fold=cos(p.z*16.+p.y*1.3);
                float thread=sin(p.y*134.)*sin(p.z*119.);
                float hem=abs(fract(p.z*3.25+.04*sin(p.y*2.))-.5);
                float seam=1.-smoothstep(.0,.042+fwidth(hem)*.3,hem);
                float belly=cos(p.y*5.3+p.z*.47);
                float shade=smoothstep(.0,.95,abs(p.z))*.11;
                col*=1.+.072*fold+.063*belly-.12*seam-shade;
                col+=vec3(.107,.083,.039)*pow(abs(dot(n,dir)),2.)*(1.-night);
                col+=vec3(.116,.093,.043)*max(0.,-dot(n,dir))*(1.-storm);
                if(fine)col*=1.+.030*thread*(1.-smoothstep(.003,.010,fwidth(p.y)));
            }else{
                float tops=smoothstep(.54,.85,n.y);
                float stain=smoothstep(-.1,.09,p.y)*(1.-smoothstep(.14,.39,p.y+.041*noise));
                col=mix(col,col*vec3(.4,.67,.49),stain*.73);
                float wetline=1.-smoothstep(.04,.37,height);
                col+=vec3(.075,.128,.167)*wetline*(.5+.5*lambert);
                if(fine && p.y<1.87){
                    vec2 shadow_pos=p.xz-vec2(.21,.08)*max(.0,1.52-p.y);
                    float shaft=min(abs(shadow_pos.x+.3),min(abs(shadow_pos.x+1.9),abs(shadow_pos.x-1.54)));
                    float occlusion=exp(-shaft*shaft*39.-p.z*p.z*4.);
                    col*=1.-.34*tops*occlusion;
                }
                float across=mix(v,p.z,tops);
                float knot=sin(4.7*u+across*12.);
                float grain=sin(across*105.+knot*1.96+sin(u*1.81));
                float seam=abs(fract(across*7.4+.026*sin(4.*u))-.5);
                float gap=1.-smoothstep(.016,.062+fwidth(seam)*.22,seam);
                float hull=1.-smoothstep(1.18,1.6,p.y);
                float rim=pow(1.-max(0.,dot(n,eye)),3.);
                if(fine){
                    float detail=1.-smoothstep(.006,.022,fwidth(across));
                    col*=1.+(.078*grain+.045*knot)*detail-.245*gap*hull*(1.-brass);
                    float stud=length((fract(vec2(2.06*u,7.4*v)+.23)-.5)*vec2(3.2,1.));
                    col+=vec3(.22,.15,.073)*(1.-smoothstep(.065,.16,stud))*hull*(1.-tops);
                    
                }
                float wet=1.-smoothstep(.07,.4,height+.034*knot);
                col*=mix(vec3(1.),vec3(.54,.68,.76),wet);
                col+=vec3(.021,.081,.109)*hull*(1.-tops)+vec3(.14,.24,.29)*wet*rim;
                col+=vec3(.81,.55,.19)*brass*(gloss+.34*rim)+vec3(.12,.14,.16)*gloss;
                if(p.y<1.44 && !broken_rig && rig_mask!=0){
                    vec3 sun=transpose(mat3(MODEL_MATRIX))*dir;
                    vec2 cast=sun.xz/max(.01,sun.y);
                    vec2 q=p.xz+cast*(2.57-p.y);
                    float shade=0.;
                    for(int i=0;i<3;i++){
                        if((rig_mask & (1<<i))==0)continue;
                        float pole=i==0?-1.79:(i==1?-.23:1.54);
                        vec2 rel=p.xz-vec2(pole,0.);
                        float along=clamp(-dot(rel,cast)/max(.001,dot(cast,cast)),0.,3.3);
                        float mast=1.-smoothstep(.03,.125,length(rel+along*cast));
                        float sail=(1.-smoothstep(.34,.75,abs(q.x-pole-.62*q.y)))*(1.-smoothstep(.68,1.14,abs(q.y)));
                        shade=max(shade,max(.63*sail,mast));
                    }
                    col*=1.-shade*.39*(1.-storm);
                }
            }
        }
        col*=1.+noise*.058;
        if(COLOR.a>.38 && COLOR.a<.41){
            vec2 uv=vec2(local_pos.z*1.2,local_pos.y-3.578);
            float ang=atan(uv.y,uv.x+.00001);
            float radius=length(uv);
            float star=abs(cos(ang*4.));
            float edge=.104+.269*pow(star,5.)*(.75+.25*cos(ang*4.));
            vec3 ink=col.r>col.g*1.4?vec3(1.,.772,.342):vec3(.027,.25,.305);
            if(radius<edge || abs(radius-.208)<.019)col=ink;
            if(radius<.068)col=vec3(1.,.704,.211);
        }
        if(cloth>.1 && COLOR.a<.45){
            float seam=abs(fract(local_pos.z*4.1)-.5);
            col*=1.-.126*smoothstep(.469,.5,seam);
        }
    }
    if(is_land && player_clear.z>.01 && world_point.y>.4){
        vec2 projected=world_point.xz-player_clear.xy-vec2(0.,.9*world_point.y);
        float dist=length(projected*vec2(.87,1.));
        float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.00583))));
        if(dither<.84*(1.-smoothstep(1.36,3.12,dist/player_clear.z)))discard;
    }
    if(broken_rig && vessel && COLOR.a>.055 && COLOR.a<.45){
        col*=mix(vec3(1.),vec3(.39,.51,.62),soaked);
        col=mix(col,vec3(.04,.29,.31),.49*soaked*(1.-smoothstep(.01,.21,world_point.y)));
    }
    if(treasure && COLOR.a>.06 && COLOR.a<.9)col=vec3(1.,.72,.17)*(.67+.32*lambert);
    if(wear>.18 && vessel){
        float scars=sin(local_pos.x*3.6+local_pos.z*2.6)+.42*cos(local_pos.z*17.-local_pos.y*3.4)+noise*.64;
        float charred=smoothstep(.91,1.59,scars+wear*.76);
        col=mix(col,col*vec3(.33,.218,.18),charred*smoothstep(.18,.75,wear));
        if(COLOR.a>.054 && COLOR.a<.45 && wear>.36){
            vec2 uv=vec2(local_pos.z,local_pos.y);
            float gap_distance=length((fract(uv*vec2(1.24,.91)+sin(floor(uv.y*1.82)*3.)*.116)-.5)*vec2(1.,2.8));
            float gap=(wear-.36)*.37+.07*noise+.063*scars;
            if(gap_distance<gap)discard;
            if(gap_distance<gap+.048)col*=.34;
        }
    }
    vec3 origin=vec3(-1.23,1.16,.72);
    if(vessel){
        vec3 cut0=texelFetch(marks,ivec2(0,0),0).xyz;
        vec3 cut1=texelFetch(marks,ivec2(1,0),0).xyz;
        vec3 cut2=texelFetch(marks,ivec2(2,0),0).xyz;
        vec3 cut3=texelFetch(marks,ivec2(3,0),0).xyz;
        vec3 cut4=texelFetch(marks,ivec2(4,0),0).xyz;
        vec2 hole=texelFetch(marks,ivec2(5,0),0).xy;
        origin=texelFetch(marks,ivec2(6,0),0).xyz;
        float dist=min(min(distance(local_pos,cut0),distance(local_pos,cut1)),min(distance(local_pos,cut2),min(distance(local_pos,cut3),distance(local_pos,cut4))));
        float chipped=dist+.047*noise+.052*sin(local_pos.y*46.+local_pos.x*7.);
        if(empty_rack && local_pos.y>.83 && local_pos.y<1.2 && distance(local_pos.xz,vec2(.18,.61))<.145)discard;
        if(shattered && local_pos.x< -2.16 && local_pos.y>1.03 && COLOR.b>COLOR.r*1.22 && COLOR.a<.01){
            if(noise>.13)discard;
            col*=.23;
        }
        if(wear>.35 && local_pos.y>.87){
            float fracture=.0;
            for(int i=0;i<5;i++){
                vec3 wound=texelFetch(marks,ivec2(i,0),0).xyz;
                vec2 gap=local_pos.xz-wound.xz;
                if(local_pos.y<1.23 && abs(local_pos.z)>.72)fracture=max(fracture,1.-smoothstep(.095,.42,length(gap)));
                if(wound.y>1.35 && COLOR.a<.01 && abs(gap.x)<.14 && local_pos.y>wound.y && abs(local_pos.z)>.31)fracture=1.;
            }
            if(fracture>.54+noise*.35)discard;
        }
        if(local_pos.y<.86 && abs(local_pos.z)>.61 && chipped<.28){
            if(chipped<(.13+wear*.10)*(.73+.46*noise))discard;
            col=mix(col,vec3(.096,.055,.027),.58);
        }
        if(chipped<.137 || (distance(local_pos.xz,hole)<.31 && local_pos.y<.8))discard;
        col*=.21+.79*smoothstep(.13,.49,chipped);
        if(tear.w>0. && COLOR.a>.054 && COLOR.a<.45){
            vec3 q=local_pos-tear.xyz;
            float split=abs(q.z+.19*q.y+.064*sin(27.*q.y+q.x));
            float rip=tear.w*(1.-smoothstep(.17,.60,abs(q.x)))*(1.-smoothstep(.18,1.12,abs(q.y+.29)));
            if(split<rip*(.105+.085*noise))discard;
            col*=1.-.47*rip*(1.-smoothstep(.12,.24,split));
        }
        if(COLOR.a>.054 && COLOR.a<.45 && chipped<.26+.072*noise)discard;
        col+=vec3(.71,.16,.014)*embers*(1.-smoothstep(.112,.29,chipped))*(.75+.25*sin(clock*9.+local_pos.y*5.));
        if(COLOR.a>.054 && COLOR.a<.45 && local_pos.y>1.25){
            float front=abs(local_pos.x-origin.x)*.69+local_pos.y-1.26+noise*.43+.12*sin(local_pos.z*12.);
            float scorch=(wear-.59)*3.4+1.6*max(embers,canvas_damage);
            if(front<scorch)discard;
            if(embers>.06 && front<scorch+.15)col+=vec3(1.,.26,.02)*embers;
        }
    }
    if(broken_rig){
        float scorch=smoothstep(.12,.91,wear)*(1.-smoothstep(.62,1.96,abs(local_pos.x-contact.x)));
        col*=mix(vec3(1.),vec3(.43,.31,.25),scorch);
        float wet=1.-smoothstep(.05,.66,world_point.y+.08*noise);
        col*=1.-.32*wet;
    }
    if(spectral){
        float ghost=.5+.5*sin(clock*2.+local_pos.y*4.);
        col=mix(vec3(.02,.13,.18),vec3(.3,1.,.8),col.r)+vec3(.02,.12,.13)*ghost;
    }
    if(dramatic && beast!=0){
        float drip=fract(local_pos.x*9.2+.3*sin(local_pos.z*4.)+.11*noise);
        float run=smoothstep(.89,.99,drip)*smoothstep(.04,.87,fract(clock*1.1+local_pos.y*.51+local_pos.x));
        float edgewet=1.-smoothstep(.0,.32,world_point.y+.1*noise);
        col=mix(col,vec3(.55,.9,.96),edgewet*.62+run*.36);
    }
    if(dramatic){
        float edge=pow(1.-clamp(dot(n,normalize(mat3(INV_VIEW_MATRIX)*VIEW)),0.,1.),2.8);
        col=col*vec3(.86,.9,1.)+edge*vec3(.19,.31,.32)+max(0.,n.y)*vec3(.07,.08,.09);
    }
    col*=mix(vec3(1.),vec3(1.13,.78,.55),amber);
    vec3 dusk=col*vec3(.32,.41,.66)+vec3(.016,.035,.082);
    float moonlit=clamp(dot(n,vec3(-.56,.8,.28)),0.,1.);
    dusk+=vec3(.034,.071,.12)*moonlit;
    float candle=smoothstep(.76,.96,COLOR.r)*smoothstep(.55,.83,COLOR.g)*(1.-smoothstep(.46,.68,COLOR.b));
    float glass=1.-smoothstep(.012,.037,min(distance(COLOR.rgb,vec3(.396,.584,.608)),distance(COLOR.rgb,vec3(.173,.333,.380))));
    dusk=mix(dusk,vec3(1.,.74,.25),max(glass,vessel?0.:candle)*(.93+.07*sin(clock*3.)));
    if(beast!=0)dusk+=.32*col+vec3(.06,.047,.08);
    if(vessel && beast==0){
        // Ships carry their own light after dark: lanterns fore and aft, moon on the edges.
        float lamp=exp(-1.15*length(local_pos-vec3(-2.5,1.7,0.)))+.75*exp(-1.25*length(local_pos-vec3(.9,1.5,0.)));
        float rim=pow(1.-clamp(dot(n,normalize(mat3(INV_VIEW_MATRIX)*VIEW)),0.,1.),2.2);
        dusk+=col*vec3(.10,.13,.17)+col*lamp*vec3(1.25,.74,.30)+rim*mix(vec3(.10,.20,.30),vec3(.50,.11,.07),foe);
    }
    col=mix(col,dusk,night)+vec3(.34,.49,.71)*bolt*moonlit;
    // Code 250: paper with a flame behind it, embers, a glowing pan (tools/foes_sea.py lantern, tools/trade_kits.py).
    if(vessel && COLOR.a>.96)col=COLOR.rgb*(1.02+.10*sin(clock*9.3+local_pos.y*2.)*sin(clock*5.1)+.07*sin(clock*23.))+vec3(.10)*night;
    col=rime(col,n,INV_VIEW_MATRIX[2].xyz,local_pos,world_point.y,frost,clock)*mix(1.,mix(1.,.50,night),step(.002,frost));
    if(embers>.01 && vessel){
        float a=length(local_pos-origin);
        float b=length(local_pos-vec3(1.03,1.16,-.61));
        float light=exp(-a*1.13)+smoothstep(.79,.99,wear)*exp(-b*1.13);
        float flicker=.92+.13*sin(clock*11.45)+.094*cos(19.7*clock+local_pos.y);
        col=col*(1.+.62*light*embers)+vec3(.93,.27,.023)*light*flicker*embers;
    }
    if(vessel||is_land)col+=(col*1.5+vec3(.05))*vec3(1.,.50,.16)*(.75+night*.55)*(glow(texelFetch(sources,ivec2(0,0),0))+glow(texelFetch(sources,ivec2(1,0),0))+glow(texelFetch(sources,ivec2(2,0),0)));
    if(wraith>.01){
        // A shade: every other point is let through, what stays is pale and rim-lit.
        vec2 cell=mod(floor(FRAGCOORD.xy),4.);
        float order=fract((cell.x*.5+cell.y*.25+mod(cell.x+cell.y,2.)*.125)+.0625);
        if(order<wraith*.52)discard;
        float edge=pow(1.-clamp(dot(n,normalize(mat3(INV_VIEW_MATRIX)*VIEW)),0.,1.),1.6);
        float gray=dot(col,vec3(.3,.5,.2));
        col=mix(col,vec3(.30,.62,.58)*(.35+1.5*gray)+vec3(.30,.75,.64)*edge,wraith*.9);
    }
    if(afloat>.5){
        // A crate that swims: dark below a line that rocks with it, and a thin bright edge where the water touches.
        float line=.20+.05*sin(world_point.x*5.+clock*2.6);
        col*=mix(1.,.46,step(world_point.y,line+.13));
        col=mix(col,vec3(.72,.93,.97),step(world_point.y,line)*step(line-.07,world_point.y));
    }
    float range_hit=length(local_pos-contact);
    float scar=smoothstep(.0,.35,bruise)*(1.-smoothstep(.24,.86,range_hit+.24*noise));
    col=mix(col,col*vec3(.29,.165,.102),scar);
    // Only the planks round the hit light up, and only for a blink.
    float heat=flash*(bruise>.03?2.6*exp(-2.7*range_hit):.05);
    if(livery.w>0.){
        float stripe=abs(fract((local_pos.y+.14*abs(local_pos.z))*mix(1.,2.,step(3.,livery.w)))-.5);
        float panel=step(.058,COLOR.a)*(1.-step(.9,COLOR.a));
        if(panel>.5 && livery.w<90.){
            // A bought sail dyes the whole canvas, seams stay a little darker.
            float seam=1.-.14*(1.-smoothstep(.03,.07,stripe));
            col=mix(col,livery.rgb*(.46+.62*max(lambert,.58+.42*abs(dot(n,dir))))*seam,.86);
        }
        if(refit>=0.){
            float glow=1.-smoothstep(.0,.62,abs(local_pos.x+4.-refit*8.));
            col+=vec3(1.,.68,.18)*glow*.83;
        }
    }
    ALBEDO=col*mix(vec3(1.),vec3(.78,.756,.873),storm*(1.-night*.7))+vec3(1.,.42,.07)*heat;
}

