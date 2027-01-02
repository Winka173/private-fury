shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D shelf:filter_linear,repeat_disable;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float chart_limit=0.;
uniform vec3 outer[16];
uniform float turn=0.;
uniform float spread=1.;
// Open sea: every island comes from outer[], nearest first. No baked shelf.
uniform bool open_sea=false;
uniform int near_count=16;
uniform vec3 tint=vec3(1.);
uniform float storm=0.;
uniform vec2 sea_state;
uniform float bolt=0.;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float aurora=0.;
uniform vec4 heat0;
uniform vec4 heat1;
uniform vec4 heat2;
// The Sky Sea only: painted clouds, tools/clouds.py.
uniform sampler2D billow:filter_linear_mipmap,repeat_enable;
// Rain that can be seen falling, 0 to 1.
uniform float rain=0.;
uniform vec4 ring0;
uniform vec4 ring1;
uniform vec4 ring2;
uniform bool fine=true;
uniform vec2 focus;
uniform float engagement=0.;
uniform float calm=0.;
uniform int region=-1;
// The Sky Sea only: how far the light is eaten.
uniform float darkness=0.;
uniform vec2 air;
// The Living Chart only: the ornaments of the mapmaker, and how far the paper has turned to water (x, y, radius).
uniform sampler2D doodle:filter_linear_mipmap,repeat_disable;
uniform vec3 thaw=vec3(0.);
float pulse(vec4 wave,vec2 p){
    if(wave.w<=0.)return 0.;
    float x=length(p-wave.xy)-wave.z;
    return wave.w*(1.-smoothstep(.03,.43,abs(x))+.43*(1.-smoothstep(.04,.22,abs(x+.67))));
}
vec3 firelight(vec4 source,vec2 p,vec2 chop){
    if(source.w<=.001)return vec3(0.);
    vec2 q=(p-source.xy)/(source.z+.01);
    q.y*=.71;
    float shine=max(0.,1.-length(q+chop*.26));
    return vec3(1.,.37,.063)*source.w*shine*shine*max(.03,.97+chop.y*1.72);
}
varying vec2 pos;
// Slow blotches from a few turned sines. No repeats within a screen, no texture seams.
float drift(vec2 p){
    p+=vec2(sin(p.y*.83+1.3),cos(p.x*.71-.4))*.9;
    return (sin(p.x*1.13+.6*p.y)+sin(p.y*1.37-.8*p.x+2.1)+.6*sin(dot(p,vec2(2.3,1.9))+.7*sin(p.x)))/2.6;
}
// One sheet of painted clouds: tone, cover.
vec2 clouds(vec2 p,float size,vec2 shift){
    vec4 c=texture(billow,p/size+shift);
    return c.ra;
}
float hash1(vec2 c){return fract(sin(dot(c,vec2(127.1,311.7)))*43758.5453);}
// A sheet of old paper with everything a mapmaker puts on it. d: how far the land is.
vec3 sheet(vec2 p,float d,vec4 n,float t){
    vec3 ink=vec3(.115,.170,.400);
    float fib=texture(grain,p*.31).g;
    float big=texture(grain,p*.017+.37).a;
    vec3 col=mix(vec3(.735,.585,.355),vec3(.905,.775,.535),smoothstep(.15,.80,big*.75+.25*fib))*(.92+.14*fib);
    // Creases of a sheet that was folded too often: one side catches the light.
    vec2 f=(fract(p/29.+vec2(.31,.17))-.5)*29.;
    vec2 e=exp(-abs(f)*1.7)*sign(f);
    col*=1.+.13*(e.x+e.y)-.10*(exp(-abs(f.x)*9.)+exp(-abs(f.y)*9.));
    // A wash of blue-green along every coast, thin where the brush was dry.
    float wash=exp(-max(d,0.)*.40)*(.62+.55*n.g);
    col=mix(col,vec3(.335,.610,.610),clamp(wash,0.,1.)*.70);
    float line=0.;
    // Coast lines, each fainter than the one before.
    float px=max(fwidth(d),.012);
    for(int i=0;i<4;i++){
        float at=.22+.52*float(i)+.10*float(i*i);
        line=max(line,(1.-smoothstep(.030,.030+px*1.6,abs(d-at)))*(.85-.19*float(i))*smoothstep(.20,.36,n.a+.10*float(3-i)));
    }
    // Roses of the winds, far apart, and the straight courses that leave them.
    const float REACH=58.;
    vec2 home=(floor(p/REACH+.5))*REACH;
    vec2 q=p-home;
    float r=length(q);
    float bearing=atan(q.y,q.x)/6.28318*16.;
    float off=abs(bearing-round(bearing))*6.28318/16.*r;
    float main=step(mod(abs(round(bearing)),4.),.5);
    float course=(1.-smoothstep(.018,.018+fwidth(off)*1.3,off))*smoothstep(4.1,4.6,r);
    col=mix(col,main>.5?vec3(.62,.16,.10):vec3(.20,.40,.34),course*.46*(1.-smoothstep(1.,6.,wash*6.)));
    if(r<4.05){
        vec2 uv=q/8.1+.5;
        line=max(line,smoothstep(.34,.62,texture(doodle,vec2(uv.x,1.+uv.y)*.5).r)*.86);
    }
    // Monsters and winds: they are drawn while you come nearer, from one side to the other.
    vec2 grid=floor(p/19.);
    float h=hash1(grid);
    vec2 mid=(grid+.5)*19.+vec2(h-.5,hash1(grid+7.)-.5)*8.;
    vec2 u=(p-mid)/7.4;
    if(h>.34 && abs(u.x)<.5 && abs(u.y)<.5 && length(mid-home)>9.){
        float come=clamp((17.5-length(mid-focus))/7.,0.,1.);
        if(h>.67)u.x=-u.x;
        int kind=int(h*41.)%3;
        vec2 cell=kind==0?vec2(0.):(kind==1?vec2(1.,0.):vec2(1.));
        float drawn=texture(doodle,(u+.5+cell)*.5).r;
        float pen=u.x+.5+.10*sin(u.y*31.);
        line=max(line,smoothstep(.34,.60,drawn)*.74*smoothstep(0.,.06,come*1.25-pen)*smoothstep(-.2,1.2,d));
    }
    // Little waves, put down one stroke at a time, gone again when the ink is dry.
    for(int k=0;k<2;k++){
        vec2 s=p*vec2(.40,.64)*(k==0?1.:.71)+float(k)*vec2(5.3,2.9);
        s.x+=.5*mod(floor(s.y),2.);
        vec2 c=floor(s);
        float seed=hash1(c+float(k)*19.);
        float beat=t*.105+seed*9.;
        float life=fract(beat);
        float go=hash1(c+floor(beat)*3.1+float(k)*5.);
        vec2 w=fract(s)-.5-vec2(go-.5,fract(go*7.)-.5)*.34;
        float y=w.y-.085*cos(w.x*(k==0?18.:11.));
        float thick=.030*(1.-.55*smoothstep(.0,.34,abs(w.x)));
        float stroke=(1.-smoothstep(thick,thick+fwidth(w.y)*1.4,abs(y)))*step(abs(w.x),.32);
        line=max(line,stroke*step(.46,go)*smoothstep(0.,.05,life*3.4-.25-(w.x+.32))*(1.-smoothstep(.62,.95,life))*smoothstep(1.9,3.1,d)*.72);
    }
    // Drops that fell off the pen
    vec2 spot=p*.37;
    float drop=hash1(floor(spot)+3.);
    float near_=length(fract(spot)-.5-.3*vec2(sin(drop*61.),cos(drop*97.)));
    line=max(line,step(.90,drop)*(1.-smoothstep(.045*fract(drop*91.)+.02,.045*fract(drop*91.)+.035,near_))*.75);
    col=mix(col,ink,clamp(line,0.,1.)*.86);
    // Here and there a candle stood too close.
    vec2 plot=floor(p/47.);
    float luck=hash1(plot+41.);
    vec2 hole=(plot+.5)*47.+(vec2(luck,fract(luck*17.))-.5)*24.;
    float burn=length(p-hole)-1.1-2.0*fract(luck*5.)+1.5*(texture(grain,p*.13).g-.5)+.7*(fib-.5);
    if(luck>.42){
        col*=mix(vec3(1.),vec3(.52,.32,.18),1.-smoothstep(.0,1.5,burn));
        col=mix(col,vec3(.040,.026,.030),1.-smoothstep(-.12,.02,burn));
        col+=vec3(1.,.36,.06)*(1.-smoothstep(.0,.09,abs(burn+.02)))*(.45+.55*sin(t*2.1+p.x*3.+p.y*2.));
    }
    return col;
}
void vertex(){
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
// Water of the harbour, then one body, shoal and foam colour for each of the twelve seas.
const vec3 DEEP[13]={vec3(.035,.36,.56),vec3(.030,.36,.60),vec3(.030,.335,.375),vec3(.100,.200,.360),vec3(.110,.390,.560),vec3(.060,.125,.200),vec3(.100,.245,.255),vec3(.025,.260,.520),vec3(.140,.070,.330),vec3(.016,.075,.165),vec3(.085,.215,.500),vec3(.020,.315,.345),vec3(.030,.330,.560)};
const vec3 SHOAL[13]={vec3(.25,.84,.78),vec3(.28,.88,.80),vec3(.31,.76,.60),vec3(.23,.48,.63),vec3(.60,.92,.96),vec3(.30,.38,.40),vec3(.29,.52,.44),vec3(.17,.84,.90),vec3(.37,.20,.68),vec3(.05,.66,.68),vec3(.62,.52,.74),vec3(.44,.88,.68),vec3(.34,.86,.80)};
const vec3 FOAM[13]={vec3(1.),vec3(1.),vec3(.95,1.,.93),vec3(.80,.89,1.),vec3(1.),vec3(1.,.84,.66),vec3(.82,.93,.87),vec3(.95,1.,1.),vec3(.85,.74,1.),vec3(.68,1.,.95),vec3(1.,.95,.90),vec3(.94,1.,.96),vec3(1.)};
// How each sea walks. x: how many crests, y: which way its streaks run against the wind, z: how strong they are, w: the net of light.
const vec4 GAIT[13]={vec4(1.,0.,.7,1.),vec4(.92,.15,.55,1.15),vec4(1.55,-.45,.9,.55),vec4(.58,.05,1.5,.30),vec4(1.15,-.6,.6,.6),vec4(.8,.35,.3,.35),vec4(.66,1.2,.15,.18),vec4(.46,-.75,.5,.45),vec4(.72,.95,.1,.50),vec4(1.,-.3,.3,1.),vec4(.5,.2,.3,.35),vec4(1.3,0.,.25,1.),vec4(1.)};
void fragment(){
    float t=clock;
    vec4 gait=GAIT[region+1];
    vec2 blow=mat2(vec2(cos(gait.y),sin(gait.y)),vec2(-sin(gait.y),cos(gait.y)))*air;
    vec4 n=texture(grain,pos*.083+vec2(t*.013,-t*.017));
    vec4 k=texture(grain,pos.yx*vec2(.046,-.046)+vec2(-t*.007,t*.006)+n.ga*.045);
    vec2 swell_dir=vec2(sin(pos.x*.53+pos.y*.29+t*.94),cos(pos.y*.78-pos.x*.25+t*.59));
    vec2 wave=(vec2(n.g,k.g)-.5)*1.1+(vec2(k.a,n.a)-.5)*.5+swell_dir*.041;
    float rim=pulse(ring0,pos)+pulse(ring1,pos)+pulse(ring2,pos);
    wave*=1.+.44*storm-.48*calm+rim*.77;
    float border=max(abs(pos.x),abs(pos.y));
    float d;
    float lee=0.;
    if(open_sea){
        // Banks and channels keep the open water from looking flat.
        d=mix(5.4,15.,smoothstep(-.8,.35,drift(pos*.055+vec2(3.1,.7))));
        vec2 shore=pos+wave*.34+.10*sin(pos.yx*3.1)+.30*sin(pos.yx*.83+1.7);
        // Islands bring their lobes along, so a few more circles than islands. Unused slots lie far off.
        int circles=min(near_count+6,16);
        for(int i=0;i<circles;i++){
            float h=length(shore-outer[i].xy)-outer[i].z;
            d=min(d,h);
            // Shade of the land, away from the sun.
            lee=max(lee,(1.-smoothstep(-.5,.7,length(pos-outer[i].xy-vec2(.62,-.29)*(.7+outer[i].z*.16))-outer[i].z))*.62);
        }
    }else{
        vec2 bed=texture(shelf,(mat2(vec2(cos(turn),-sin(turn)),vec2(sin(turn),cos(turn)))*pos/spread+wave*.33)/96.+.5).rg;
        d=bed.r*15.9375-2.;
        lee=bed.g;
        if(chart_limit>0. && border>21.){
            vec2 shore=pos+wave*.37+.069*sin(pos.yx*4.);
            for(int i=0;i<16;i++)d=min(d,length(shore-outer[i].xy)-outer[i].z);
        }
    }
    float tide=d+sea_state.x*.5;
    float open_water=smoothstep(3.,9.,d);
    float near=exp(-max(d,0.)*.52);
    vec3 foamy=FOAM[region+1];
    // Body of the water: bright over sand, patched by reefs, slowly mottled out at sea.
    float bank=1.-smoothstep(3.,13.,d);
    float depth=clamp(near*1.05+.30*bank+.17*(k.g-.5)+.10*(n.a-.5),0.,1.);
    vec3 col=mix(DEEP[region+1],SHOAL[region+1],depth);
    float reef=smoothstep(.53,.72,k.a+.12*(n.g-.5))*smoothstep(5.4,1.4,d)*smoothstep(.2,1.3,d);
    col=mix(col,col*vec3(.50,.72,.76),reef*.55);
    col*=.88+.25*k.g;
    // Long rollers and the shadows of passing clouds.
    float long_wave=sin(dot(pos,blow)*.36*gait.x-t*.72+.9*sin(dot(pos,blow.yx*vec2(-1.,1.))*.11));
    col*=1.+open_water*(.10*long_wave*long_wave*long_wave+.05*long_wave);
    col*=1.-.21*open_water*smoothstep(.15,.75,drift(pos*.105-air*t*.05+7.));
    // A net of light, strongest over the shallows.
    float net=(n.r*.58+k.r*.62)*gait.w;
    col+=foamy*net*(.055+.20*near)*(1.-.45*storm);
    // Short crests run before the wind. They break up where the noise is low.
    float along=dot(pos,blow)*gait.x;
    float run=sin(along*1.25-t*1.55+4.6*k.g+1.1*n.g);
    // A crisp leading edge with a soft back, like a drawn wave.
    float ph=fract((along*1.25-t*1.55+4.6*k.g+1.1*n.g)/6.2832);
    float cap=smoothstep(.0,.13,ph)*(1.-smoothstep(.150,.166+fwidth(along)*.4,ph))*smoothstep(.46,.74,n.a+.10*storm)*smoothstep(.40,.72,k.g+.12*storm);
    col+=foamy*cap*(.06+.42*storm+.10*sea_state.y)*(.35+.65*open_water);
    col*=1.-.10*smoothstep(.55,1.,sin(along*1.25-t*1.55+4.6*k.g+1.1*n.g-1.1))*open_water;
    if(fine){
        float streak=texture(grain,vec2(dot(pos,blow.yx*vec2(-1.,1.))*.15*mix(1.,gait.x,.5)+k.g*.10,along*.020-t*.014)).a;
        col+=foamy*.095*gait.z*smoothstep(.60,.80,streak)*open_water;
    }
    // One thing that only this sea has on its face.
    if(region==0){
        // Sand lies close under the water here and there, combed into ripples.
        float bar=smoothstep(.50,.80,drift(pos*.085+vec2(1.7,4.2))+.35*(k.a-.5))*open_water;
        float comb=sin(dot(pos,vec2(1.9,3.1))+2.2*sin(pos.x*.55+pos.y*.2)+3.*(n.g-.5));
        col=mix(col,vec3(.27,.74,.72)+vec3(.13,.10,.02)*smoothstep(-.2,.7,comb),bar*.42);
    }else if(region==1){
        // Weed drifts in long rows along the wind: gold-green, with its berries.
        float row=texture(grain,vec2(dot(pos,blow.yx*vec2(-1.,1.))*.060,along*.0085+t*.0016)).a;
        float leaf=texture(grain,pos*.34+n.ga*.10).b*.62+texture(grain,pos.yx*.71).a*.55;
        float weed=smoothstep(.63,.76,row)*smoothstep(.52,.62,leaf*.80+row*.26)*open_water;
        col=mix(col,col*.62,smoothstep(.57,.76,row)*.30*open_water);
        col=mix(col,mix(vec3(.16,.29,.10),vec3(.56,.58,.22),smoothstep(.55,.85,leaf)),weed*.88);
    }else if(region==2){
        // Gale: foam is combed down the backs of the rollers in long torn cords.
        float q=dot(pos,blow.yx*vec2(-1.,1.));
        float cord=texture(grain,vec2(q*.11+.35*(k.g-.5),along*.018-t*.010)).a;
        vec4 torn=texture(grain,vec2(q*.50,along*.16-t*.012)+n.ga*.10);
        float whole=smoothstep(.54,.82,cord+.16*(k.a-.5));
        float shred=smoothstep(1.02,1.18,whole*.85+torn.a*.55+.30*torn.g);
        col+=foamy*(shred*.34+whole*.06)*(.65+.55*max(0.,long_wave))*open_water;
    }else if(region==5){
        // Dead water: a skin that curls slowly and never breaks.
        vec2 slow=pos*.035+vec2(t*.0030,-t*.0022);
        vec2 bent=slow+(texture(grain,slow*1.1).ga-.5)*.62;
        float skin_=texture(grain,bent).a+.35*texture(grain,bent*2.3).g;
        float lines=1.-smoothstep(.0,.085,abs(fract(skin_*6.)-.5));
        col+=vec3(.20,.42,.32)*lines*.26*open_water*(.45+.9*n.a);
        col*=1.-.16*smoothstep(.45,.9,skin_)*open_water;
    }else if(region==6){
        // Two old swells cross here and cut the deep blue into slow diamonds.
        float s1=sin(dot(pos,vec2(.62,.50))+.7*sin(pos.y*.13)-t*.62);
        float s2=sin(dot(pos,vec2(-.66,.46))+.7*sin(pos.x*.11+1.)-t*.55);
        float peak=s1+s2;
        col*=1.+(.10*peak-.02)*open_water;
        col+=vec3(.06,.30,.36)*smoothstep(.2,2.,peak)*.22*open_water;
        col+=foamy*smoothstep(1.35,1.9,peak)*smoothstep(.52,.72,n.a+.25*(k.b-.5))*.30*open_water;
    }else if(region==7){
        // Veins of violet light run through the deep and meet.
        vec2 w=pos*.030+(texture(grain,pos*.014+vec2(t*.0018,0.)).ga-.5)*.55;
        float vein=abs(texture(grain,w+vec2(0.,t*.0012)).a-.5);
        float beat=.65+.35*sin(t*.8-pos.y*.25+pos.x*.17);
        col+=(vec3(.62,.24,1.)*(1.-smoothstep(.0,.055,vein))*.42+vec3(.95,.70,1.)*(1.-smoothstep(.0,.011,vein))*.40)*beat*open_water;
    }
    // Sea foam: a breathing edge and two sets of surf rolling in.
    float edge=tide+(n.g-.5)*.34;
    float surf=1.-smoothstep(.06,.26+.07*sin(t*1.3+pos.x),edge);
    // The harbour chart marks shoals that carry no land. They stay clear and shallow.
    if(!open_sea){surf*=smoothstep(-1.1,-.2,d);near*=1.-.45*(1.-smoothstep(-1.6,-.4,d));}
    float roll=fract(edge*.58+t*.13);
    float sets=smoothstep(.78,.93,roll)*(1.-smoothstep(.95,1.,roll))*(1.-smoothstep(.5,2.8,edge))*smoothstep(.10,.36,n.b+.38*k.g);
    float white=clamp(surf+sets*.78,0.,1.);
    // Whitecaps in heavy weather
    white=max(white,.62*storm*smoothstep(.86,1.,run)*smoothstep(.58,.70,n.a)*open_water);
    col=mix(col,foamy,white*.92);
    // Sun
    float path=exp(-abs(sin(pos.x*.125+pos.y*.041+wave.x*.22))*3.4);
    float soften=1.-engagement*(1.-smoothstep(4.,18.,length(pos-focus)))*.6;
    float spark=smoothstep(.60,.90,texture(grain,pos*vec2(.115,.370)+vec2(t*.010,-t*.021)+wave*.03).b)*smoothstep(.42,.66,k.a)*smoothstep(.40,.60,n.g);
    float spec=spark*(.05+.75*path*path)*soften*(1.-storm*.7);
    col+=vec3(.045,.062,.070)*path*(1.-storm);
    col+=spec*vec3(1.,1.,.93);
    // Heavy weather dims the sea. The dark seas dim less, or the whole fight turns black.
    float gloom=storm*(region==4?.34:(region==5||region>=7?.62:1.));
    col=mix(col,col*vec3(.46,.48,.63)+vec3(.030,.024,.050),gloom);
    // Evening
    float glowing=exp(-abs(sin(pos.x*.144+pos.y*.033+wave.x*.27))*4.6);
    vec3 sunset=col*vec3(1.02,.76,.68)+vec3(.27,.095,.060)*(.35+glowing);
    sunset+=vec3(1.,.62,.24)*(glowing*(spec*1.4+.16*net+.26*cap)+.10*long_wave*glowing);
    col=mix(col,sunset,amber*.90);
    // Night: the hue of each sea stays, and the moon lays a road of silver.
    vec3 moon=col*vec3(.21,.29,.45)+vec3(.010,.026,.066);
    moon+=vec3(.42,.66,.86)*glowing*(.13*net+.34*spec+.13*cap);
    moon+=vec3(.05,.22,.25)*white*.55;
    if(aurora>.0){
        float veil=sin(pos.x*.31+sin(pos.y*.33+t*.24)+wave.x*.27+t*.15);
        moon+=mix(vec3(.22,.045,.39),vec3(.02,.51,.39),k.g)*aurora*pow(abs(veil),7.)*(.40+net);
    }
    col=mix(col,moon,night);
    if(region==4)col+=vec3(.95,.22,.03)*(1.-smoothstep(.10,2.6,d))*(.15+net*net);
    // The fire sea is still a sea: dark water, and here and there a raft of crust that has come up, split by glowing cracks.
    if(region==4){
        vec4 bedn=texture(grain,pos*.027+vec2(.31,.73));
        float bed=bedn.a+.20*(bedn.g-.5)+.10*(k.a-.5);
        vec2 q=pos*.105+(n.ga-.5)*.055+vec2(t*.0012,0.);
        vec4 plate=texture(grain,q);
        vec4 chip=texture(grain,q*2.6+.37);
        float beat=.72+.28*sin(t*1.1+pos.x*.6+bedn.g*20.);
        // Near the rim the plates are small and far apart, so the raft falls to pieces instead of ending.
        float in_=(bed-.625)*9.*open_water;
        float crack=max(smoothstep(.34,.95,plate.r),.75*smoothstep(.45,1.,chip.r)*smoothstep(1.3,.3,in_));
        float solid=smoothstep(-.03,.05,in_-crack*.75-.35*(1.-plate.b)*smoothstep(1.2,.0,in_));
        // What glows lights the water round it, and the water steams.
        float near_=smoothstep(-1.5,.55,in_)*open_water;
        col+=vec3(.95,.24,.03)*near_*near_*(.20+.45*net)*beat*(1.-solid);
        vec3 hot=mix(vec3(.72,.10,.015),vec3(1.,.50,.08),smoothstep(.15,.60,crack));
        hot=mix(hot,vec3(1.,.90,.50),smoothstep(.62,.95,crack*beat+.15*(k.g-.3)));
        float lip=texture(grain,q+vec2(-.0065,.0052)).r;
        vec3 crust=mix(vec3(.085,.060,.068),vec3(.215,.150,.145),smoothstep(.35,.75,chip.a*.6+k.a*.45));
        crust+=vec3(.26,.19,.16)*smoothstep(.06,.34,lip-plate.r*.9)*(1.-smoothstep(.05,.25,plate.r));
        crust+=vec3(.55,.11,.02)*smoothstep(.10,.36,plate.r)*.6;
        float seam=smoothstep(.05,.9,in_)*smoothstep(.34,.58,plate.r);
        vec3 raft=mix(crust,hot,max(seam,smoothstep(.6,1.,chip.r)*.35*smoothstep(.55,.85,bedn.a)));
        col=mix(col,hot*(.55+.45*beat),smoothstep(.02,.42,in_)*(1.-solid)*.92);
        col=mix(col,raft,solid);
        float steam=texture(grain,pos*.050+vec2(-t*.011,t*.019)).a*.6+texture(grain,pos*.13+vec2(t*.008,t*.030)).a*.4;
        col=mix(col,vec3(.50,.42,.42)*(1.-.55*night),smoothstep(.52,.80,steam)*smoothstep(-1.2,.0,in_)*(1.-smoothstep(.4,1.8,in_))*.42);
    }
    // The ice sea carries fields of broken plates that drift with the stream: each has an edge, a wall, a part under water.
    if(region==3){
        vec2 q=(pos+wave*.10-vec2(t*.10,t*.033))*.43;
        vec2 c=floor(q);
        vec2 f=q-c;
        float d1=9.;
        float d2=9.;
        vec2 mine=vec2(0.);
        vec2 from=vec2(0.);
        for(int i=0;i<9;i++){
            vec2 o=vec2(float(i%3)-1.,float(i/3)-1.);
            vec2 h=fract(sin(vec2(dot(c+o,vec2(127.1,311.7)),dot(c+o,vec2(269.5,183.3))))*437.58);
            vec2 r=o+.5+(h-.5)*.82-f;
            float e=dot(r,r);
            if(e<d1){d2=d1;d1=e;mine=c+o;from=r;}
            else if(e<d2)d2=e;
        }
        float seed=fract(sin(dot(mine,vec2(41.3,289.1)))*457.3);
        // Fields of them, with open water between.
        float field=.5+.5*drift(mine*.31+5.3);
        float there=smoothstep(.60,.74,field+.34*(seed-.5));
        // A hull shoves them aside.
        there*=smoothstep(1.5,3.6,length((mine+.5)/.43+vec2(t*.10,t*.033)-focus-vec2(0.,1.4)));
        // Distance to the edge of the plate. It grows small at the rim of a field.
        float far=sqrt(d2)-sqrt(d1);
        float in_=far-(.09+.20*seed*seed)-(1.-there)*.9-.06*(n.a-.5)-max(0.,sqrt(d1)-.42)*.5;
        float sunny=dot(normalize(from+.0001),normalize(vec2(.74,-.34)));
        float soft=.7*fwidth(pos.y)+.004;
        float shallow=open_water*step(.01,there);
        col=mix(col,col*vec3(.42,.58,.74),shallow*smoothstep(-.20,-.02,in_)*smoothstep(-.2,.9,-sunny)*.75);
        col=mix(col,vec3(.24,.74,.84)+.14*net,shallow*smoothstep(-.115,-.02,in_)*.62);
        float plate=smoothstep(-soft,soft,in_)*open_water;
        // The side that looks at the sun is a bright rim, the other a wall in the shade.
        vec3 wall=mix(vec3(.30,.66,.84),vec3(.97,1.,1.),smoothstep(-.35,.45,sunny));
        float top=smoothstep(.030,.030+soft*1.5,in_);
        vec3 snow=mix(vec3(.54,.74,.87),vec3(.90,.97,1.),clamp(.5+2.3*(n.g-.5)+1.6*(k.a-.5)+.5*seed-.2,0.,1.));
        float crack=(1.-smoothstep(.0,.018,abs(k.g-.5)))*step(.45,seed);
        snow=mix(snow,vec3(.36,.72,.86),crack*.55);
        col=mix(col,mix(wall,snow,top),plate*.96);
    }
    if(region==5 || region==7 || region==6){
        // Lights that drift under the surface.
        vec2 cell=pos*.72;
        vec2 id=floor(cell);
        float seed=fract(sin(dot(id,vec2(2.64,41.8)))*391.1);
        float jelly=length(fract(cell)-.5-.20*vec2(sin(t*.4+seed*40.),cos(t*.33+seed*70.)));
        float beat=.5+.5*sin(t*1.68+seed*260.);
        vec3 lamp=region==7?vec3(.72,.34,1.):(region==5?vec3(.35,1.,.62):vec3(.25,.90,1.));
        col+=lamp*step(.90,seed)*(.12+.75*beat)*(.35+.65*max(night,storm))*(exp(-jelly*jelly*150.)+.28*exp(-jelly*jelly*22.))*open_water*(.45+.55*night);
    }
    if(region==8){
        // Lit from below: clouds of plankton that breathe, brightest along the crests and where the water is stirred.
        vec4 bloom=texture(grain,pos*.021+vec2(t*.0030,-t*.0022));
        float cloud=smoothstep(.44,.74,bloom.a*.62+bloom.g*.38+.10*(k.g-.5));
        float breath=.80+.20*sin(t*.7+pos.x*.13-pos.y*.09);
        float vein=net*net;
        col+=vec3(.02,.60,.56)*(cloud*(.16+.95*vein)+.10*vein)*breath;
        col+=vec3(.30,1.,.88)*(.34*cap+.12*long_wave*long_wave)*(.35+.65*cloud);
        col+=vec3(.05,.55,.50)*near*.45;
        // Single grains flare and die.
        vec2 cell=pos*1.15;
        float seed=fract(sin(dot(floor(cell),vec2(3.17,57.3)))*413.7);
        float grain_at=length(fract(cell)-.5-.3*vec2(sin(seed*61.),cos(seed*97.)));
        col+=vec3(.62,1.,.92)*step(.80,seed)*pow(.5+.5*sin(t*1.2+seed*310.),5.)*exp(-grain_at*grain_at*190.)*open_water;
    }
    if(region==9){
        // The sea on top of the sky: banks of morning cloud lie on deep blue, and where it is clear the stars show from below.
        // Three sheets at three heights: banks as long as a fleet, heaps the size of a ship, and tufts. Each throws its shadow on what lies under it.
        vec2 q=pos+(n.ga-.5)*.35;
        vec2 tuft=clouds(q,13.,vec2(t*.0150+.13,-t*.0050+.4));
        vec2 heap=clouds(q,23.,vec2(t*.0060,-t*.0021));
        vec2 wide=clouds(q,58.,vec2(t*.0021+.55,-t*.0008+.27));
        float shade=.34*clouds(q-vec2(.9,1.5),23.,vec2(t*.0060,-t*.0021)).y+.34*clouds(q-vec2(1.5,2.6),58.,vec2(t*.0021+.55,-t*.0008+.27)).y;
        col*=1.-min(.24,shade*.6);
        float bank=0.;
        for(int i=0;i<3;i++){
            vec2 c=i==0?tuft:(i==1?wide:heap);
            // Lilac foot, rose side, cream crown.
            vec3 puff=mix(vec3(.47,.42,.74),vec3(.74,.58,.82),smoothstep(.16,.42,c.x));
            puff=mix(puff,vec3(.96,.78,.84),smoothstep(.45,.72,c.x));
            puff=mix(puff,vec3(1.,.95,.90),smoothstep(.75,.98,c.x));
            // Far below the keel they are bluer, so the ships read in front of them.
            puff=mix(puff,vec3(.34,.40,.74),i==0?.60:(i==1?.46:.36));
            puff*=mix(vec3(1.),vec3(.26,.20,.56),smoothstep(0.,.75,darkness));
            col=mix(col,puff*(1.-.45*night)*mix(vec3(1.),vec3(1.05,.84,.76),amber*.7),c.y*(i==0?.66:(i==1?.80:.86)));
            bank=max(bank,c.y);
        }
        // Gold of the low sun along the swell
        col+=vec3(1.,.70,.36)*(.20*cap+.10*long_wave*long_wave+.10*net*net)*(1.-bank)*(1.-.8*darkness);
        vec2 cell=pos*.95;
        float seed=fract(sin(dot(floor(cell),vec2(3.17,57.3)))*413.7);
        float point=length(fract(cell)-.5-.3*vec2(sin(seed*61.),cos(seed*97.)));
        col+=vec3(1.,.95,.84)*step(.74,seed)*(.45+.55*pow(.5+.5*sin(t*1.1+seed*310.),3.))*exp(-point*point*260.)*open_water*(1.-bank)*(.55+.6*darkness);
    }
    if(region==10){
        // Water in a bottle: candle light falls in through thick glass and lies on it in long bent bands that hardly move.
        float bend=pos.y+2.4*sin(pos.x*.085+.4)+.5*sin(pos.x*.31+t*.05);
        float band=fract(bend*.071);
        float glassy=smoothstep(.30,.36,band)*(1.-smoothstep(.43,.52,band))+.6*smoothstep(.60,.62,band)*(1.-smoothstep(.635,.66,band));
        glassy*=.55+.45*sin(pos.x*.21+2.*sin(pos.y*.07));
        float warm=max(0.,glassy)*open_water*(.94+.06*sin(t*7.3));
        col+=vec3(1.,.74,.34)*warm*(.10+.34*net*net+.16*cap)+vec3(.05,.10,.06)*warm;
        // Glitter of the glass in the shallows, and small bubbles that come up and burst.
        col+=vec3(.60,1.,.84)*near*.10*net;
        vec2 cell=pos*1.05;
        float seed=fract(sin(dot(floor(cell),vec2(3.17,57.3)))*413.7);
        float life=fract(t*.23+seed*7.);
        float ring=abs(length(fract(cell)-.5-.3*vec2(sin(seed*61.),cos(seed*97.)))-.10*life);
        col+=vec3(.75,1.,.92)*step(.84,seed)*smoothstep(.028,.0,ring)*(1.-life)*.6*open_water;
    }
    if(region==11){
        vec3 paper=sheet(pos+wave*.05,d,n,t);
        // By candle at night, and the long light of evening: paper stays readable.
        paper*=mix(vec3(1.),vec3(1.08,.86,.70),amber*.8);
        paper*=mix(vec3(1.),vec3(.50,.47,.60),night);
        paper=mix(paper,paper*vec3(.74,.74,.82),storm);
        paper*=1.-.10*open_water*smoothstep(.15,.75,drift(pos*.105-air*t*.05+7.));
        paper*=1.+.035*long_wave*open_water;
        // When the pen is given away the sheet turns to water, from the middle outwards. Its edge runs like wet ink.
        float soaked=thaw.z>.01?length(pos-thaw.xy)-thaw.z+2.6*(n.g-.5)+1.4*(k.a-.5):9.;
        float dry=smoothstep(-.25,.25,soaked);
        col=mix(col,paper,dry);
        col=mix(col,vec3(.115,.170,.400),(1.-smoothstep(.0,.55,abs(soaked)))*.85*step(.01,thaw.z));
        rim*=mix(1.,.0,dry);
    }
    col+=vec3(.68,.9,1.)*rim*(.38+n.b*.5+net*.4);
    // Lightning catches crests and foam, never the net of light on the sea bed.
    col+=vec3(.26,.5,.73)*bolt*(.17+spec+.05*net+.55*cap+.30*glowing+.22*long_wave*long_wave+.35*white);
    if(fine && rain>.02){
        // Only where rain is seen to fall: a few rings at a time, each of its own size, spreading and gone.
        for(int i=0;i<2;i++){
            vec2 cell=pos*(i==0?.95:1.7)+float(i)*vec2(3.3,7.7);
            vec2 id=floor(cell);
            float own=hash1(id+float(i)*31.);
            float beat=t*(1.1+.5*own)+own*9.;
            float u=fract(beat);
            float go=hash1(id+floor(beat)*7.);
            vec2 r=fract(cell)-.5-.42*(vec2(go,fract(go*23.))-.5);
            float wide=(.12+.26*fract(go*91.))*sqrt(u);
            float px=fwidth(cell.x);
            float ring=1.-smoothstep(px*.5,px*.5+.022+.02*u,abs(length(r)-wide));
            col+=vec3(.26,.38,.42)*ring*(1.-u)*(1.-u)*rain*step(1.-.22*rain,fract(go*57.))*(1.-.5*night);
        }
    }
    vec3 glint=firelight(heat0,pos,wave)+firelight(heat1,pos,wave)+firelight(heat2,pos,wave);
    glint*=.30+.75*net+.5*spark;
    col+=glint/(1.+glint*1.4);
    if(chart_limit>0.){
        float limit=border-chart_limit;
        float eddy=abs(limit-.33+wave.x*.33);
        float rim_surf=1.-smoothstep(.05,.49,eddy);
        col=mix(col,vec3(.026,.09,.16),.78*smoothstep(-.15,4.,limit));
        col+=vec3(.52,.76,.79)*rim_surf*(.3+.43*net);
    }
    ALBEDO=col*tint*mix(vec3(1.),vec3(.50,.68,.78),lee*(1.-white*.4));
}
void light(){
    DIFFUSE_LIGHT+=(.7+.30*ATTENUATION);
}

