shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D shelf:filter_linear,repeat_disable;
uniform sampler2D swell:filter_linear_mipmap,repeat_enable;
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
uniform vec4 cyclone0;
uniform vec4 cyclone1;
uniform vec4 heat0;
uniform vec4 heat1;
uniform vec4 heat2;
uniform sampler2D turbulence:repeat_enable,filter_linear_mipmap;
uniform vec4 ring0;
uniform vec4 ring1;
uniform vec4 ring2;
uniform bool fine=true;
uniform vec2 focus;
uniform float engagement=0.;
uniform float calm=0.;
uniform int region=-1;
uniform vec2 air;
float pulse(vec4 wave,vec2 p){
    if(wave.w<=0.)return 0.;
    float x=length(p-wave.xy)-wave.z;
    return wave.w*(1.-smoothstep(.03,.43,abs(x))+.43*(1.-smoothstep(.04,.22,abs(x+.67))));
}
vec3 whirl(vec3 col,vec4 cell,vec2 p,vec2 chop){
    if(abs(cell.w)<.001)return col;
    vec2 v=(p-cell.xy)/cell.z;
    float d=length(v);
    if(d>1.28)return col;
    float a=atan(v.y,v.x+.00001);
    float depth=abs(cell.w)*(1.-smoothstep(.54,1.26,d));
    d+=.064*sin(a*3.+clock*1.92)+.055*chop.x;
    float spin=a+1.71*log(.14+abs(d))-clock*2.11+.12*sin(a*2.+d*13.-clock*2.);
    vec2 q=vec2(cos(spin),sin(spin))*d;
    vec3 n=texture(turbulence,.93*q+chop*.054).rgb;
    float streak=sin(3.*spin+3.41*n.b+chop.y*1.54);
    float foam=smoothstep(.65,1.,n.r*.46+n.g*.32+.46*streak+.31*(1.-d));
    vec3 light=cell.w<0.?vec3(.95,.56,1.):vec3(.73,1.,1.);
    vec3 bed=cell.w<0.?vec3(.24,.04,.38):vec3(.01,.23,.29);
    vec3 surf=mix(bed,col,.21+.36*d+.14*streak);
    return mix(col,mix(surf,light,foam*.64+.11*n.r),depth);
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
void vertex(){
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 u=pos*vec2(.068,.092);
    float t=clock;
    vec3 a=texture(swell,u+vec2(t*.024,t*.015)).rgb;
    vec3 b=texture(swell,u.yx*vec2(.73,-.86)+vec2(-t*.014,t*.01)).rgb;
    vec3 c=texture(swell,u*2.1+vec2(-t*.02,t*.022)).rgb;
    vec2 swell_dir=vec2(sin(pos.x*.53+pos.y*.29+t*.94),cos(pos.y*.78-pos.x*.25+t*.59));
    vec2 wave=(a.xy-.5)+(b.yx-.5)*.72+(c.xy-.5)*.26+swell_dir*.041;
    float rim=pulse(ring0,pos)+pulse(ring1,pos)+pulse(ring2,pos);
    wave*=1.+.44*storm-.48*calm+rim*.77;
    vec2 bed=texture(shelf,(mat2(vec2(cos(turn),-sin(turn)),vec2(sin(turn),cos(turn)))*pos/spread+wave*.33)/96.+.5).rg;
    float d=bed.r*15.9375-2.;
    float border=max(abs(pos.x),abs(pos.y));
    float lee=bed.g;
    if(open_sea){
        // Banks and channels keep the open water from looking flat.
        float bank=drift(pos*.055+vec2(3.1,.7));
        d=mix(6.2,15.,smoothstep(-.75,.15,bank));
        lee=0.;
        vec2 shore=pos+wave*.4+.09*sin(pos.yx*3.1)+.42*sin(pos.yx*.83+1.7);
        for(int i=0;i<near_count;i++){
            float h=length(shore-outer[i].xy)-outer[i].z;
            d=min(d,h);
            lee=max(lee,(1.-smoothstep(-.6,.9,length(pos-outer[i].xy-vec2(.62,.37)*(.8+outer[i].z*.17))-outer[i].z))*.85);
        }
    }else if(chart_limit>0. && border>21.){
        vec2 shore=pos+wave*.37+.069*sin(pos.yx*4.);
        for(int i=0;i<16;i++){
            vec2 offset=shore-outer[i].xy;
            float h=length(offset)-outer[i].z;
            d=min(d,h);
        }
    }
    float depth=smoothstep(.5,10.4,d);
    float roller=sin(dot(pos,air)*.93-t*1.89+.4*swell_dir.y);
    float crest=smoothstep(.76,1.,roller)*smoothstep(.35,.81,a.b+b.g*.38);
    wave+=air*roller*(.018+.068*storm);
    vec3 col=mix(vec3(.22,.80,.74),vec3(.032,.50,.55),smoothstep(.2,4.7,d));
    col=mix(col,vec3(.025,.18,.33),smoothstep(3.,10.3,d));
    col+=.058*wave.x+.047*wave.y+.017*swell_dir.x;
    if(open_sea){
        // Long ocean rollers and the shadows of passing clouds, only off soundings.
        float far=smoothstep(4.,11.,d);
        float long_wave=sin(dot(pos,air)*.36-t*.72+.9*sin(dot(pos,air.yx*vec2(-1.,1.))*.11));
        col*=1.+far*(.13*long_wave*long_wave*long_wave+.05*long_wave);
        col*=1.-.20*far*smoothstep(.15,.75,drift(pos*.105-air*t*.05+7.));
    }
    if(fine){
        float reef=texture(swell,pos*.037+vec2(-t*.004,t*.005)+wave*.011).b;
        vec2 caustic=pos*vec2(4.7,5.3)+wave*1.27+vec2(sin(t*.83+pos.y),cos(t*.65+pos.x));
        float caustics=abs(sin(caustic.x)+cos(caustic.y)+.38*sin(caustic.x*.71+caustic.y));
        col+=vec3(.101,.147,.098)*(1.-smoothstep(.02,.28,caustics))*(1.-depth)*(.55+reef);
    }
    float lace=texture(swell,pos*.083+wave*.009+vec2(t*.006,.0)).b;
    col+=vec3(.13,.19,.15)*(lace*.7+a.b*b.b)*(1.-depth);
    if(fine){
        vec3 cloud=texture(turbulence,pos*.012-air*t*.0045).rgb;
        float shadow=smoothstep(.41,.83,cloud.r*.76+cloud.g*.38);
        col*=1.-shadow*(.19+.099*storm);
        float rock=texture(turbulence,pos*.137+wave*.057).g;
        float reef=smoothstep(.31,.9,rock*.8+cloud.b*.29)*(1.-smoothstep(1.1,4.8,d));
        col=mix(col,vec3(.058,.365,.28),reef*.38);
        col+=vec3(.25,.31,.27)*crest*(.18+storm*.76);
        float wash=abs(d-1.16+.67*sin(t*1.84+.59*d+wave.x*.92));
        col+=vec3(.31,.38,.37)*(1.-smoothstep(.0,.32,wash))*smoothstep(.43,.92,lace+.32*b.b);
    }
    col=mix(col,col*vec3(.41,.39,.58)+vec3(.048,.022,.055),storm);
    float spark=dot(wave,vec2(.85,.48));
    float light=.5+.5*sin(pos.x*.51+pos.y*.27+sin(pos.y*.34));
    float sunpath=exp(-abs(sin(pos.x*.125+pos.y*.041+wave.x*.22)) * 3.4);
    float soften=1.-engagement*(1.-smoothstep(4.,18.,length(pos-focus)))*.78;
    float spec=smoothstep(.23,.54,spark)*(.058+1.25*sunpath+.22*pow(light,4.))*soften;
    col+=vec3(.061,.084,.098)*sunpath*(1.-storm);
    col+=spec*vec3(1.,1.,.93)*(1.-storm*.5);
    float crest_phase=dot(pos,vec2(.61,.37))-t*1.48;
    float swell_front=sin(crest_phase+.28*wave.x+.12*sin(dot(pos,vec2(.7,-1.1))));
    float breaker=smoothstep(.82,.995,swell_front)*sea_state.y*smoothstep(.8,3.,d);
    col*=1.+.089*sea_state.y*sin(crest_phase-.65);
    col+=vec3(.40,.65,.75)*breaker*smoothstep(.51,.96,a.g+.32*b.b)*soften;
    d+=sea_state.x+.16*sea_state.y*swell_front;
    float line=abs(d-.33-.23*sin(t*2.+a.x*4.));
    float backwash=(1.-smoothstep(.15,1.93,abs(d-1.)))*smoothstep(.31,.93,a.b+.38*b.g);
    col+=vec3(.16,.23,.21)*backwash*smoothstep(.54,.97,cos(5.1*d+t*2.1+wave.x));
    float foam=(1.-smoothstep(.04,.44,line))*.72+(1.-smoothstep(.0,1.08,d))*(a.b+b.b+.29);
    foam+=.38*(1.-smoothstep(.07,.52,abs(d-.54-.24*swell_dir.x)))*smoothstep(.18,.46,a.b+lace);
    col=mix(col,vec3(.9,1.,1.)*(1.-storm*.42),clamp(foam,0.,1.));
    float path=exp(-abs(sin(pos.x*.144+pos.y*.033+wave.x*.27))*4.6);
    vec3 sunset=col*vec3(1.03,.73,.59)+vec3(.36,.115,.052)*(.4+path);
    sunset+=vec3(1.,.61,.19)*path*(spec*1.8+max(.0,spark));
    col=mix(col,sunset,amber*.90);
    vec3 moon=col*vec3(.135,.247,.424)+vec3(.012,.027,.09);
    moon+=vec3(.28,.60,.8)*path*(max(.0,spark)*.34+spec);
    moon+=vec3(.02,.21,.20)*foam*(.3+lace);
    if(aurora>.0){
        float veil=sin(pos.x*.31+sin(pos.y*.33+t*.24)+wave.x*.27+t*.15);
        moon+=mix(vec3(.22,.045,.39),vec3(.02,.51,.39),light)*aurora*pow(abs(veil),7.)*(.48+lace);
    }
    col=mix(col,moon,night);
    if(region==4)col+=vec3(.49,.074,.014)*(1.-smoothstep(.16,2.4,d))*pow(lace,2.);
    if(region==3)col+=vec3(.21,.25,.3)*smoothstep(.75,.98,lace)*(1.-depth);
    if(region==5 || region==7 || region==6){
        vec2 cell=pos*1.25;
        float seed=fract(sin(dot(floor(cell),vec2(2.64,41.8)))*391.1);
        float jelly=length(fract(cell)-.5-.136*swell_dir);
        col+=vec3(.19,.84,.96)*step(.945,seed)*(.5+.5*sin(t*1.68+seed*260.))*(1.-smoothstep(.015,.17,jelly))*depth;
    }
    col+=vec3(.68,.9,1.)*rim*(.42+a.b+b.b*.7);
    col+=vec3(.26,.5,.73)*bolt*(.24+spec+.33*lace);
    if(fine && storm>.12){
        vec2 cell=pos*2.5;
        vec2 r=fract(cell)-.5;
        float id=fract(sin(dot(floor(cell),vec2(5.723,17.03)))*3897.);
        float u=fract(t*2.16+id);
        float ring=1.-smoothstep(.015,.083,abs(length(r)-.38*u));
        col+=vec3(.24,.36,.4)*ring*(1.-u)*storm*step(.61,id);
    }
    col=whirl(whirl(col,cyclone0,pos,wave),cyclone1,pos,wave);
    vec3 glint=firelight(heat0,pos,wave)+firelight(heat1,pos,wave)+firelight(heat2,pos,wave);
    col+=glint/(1.+glint*.55);
    if(chart_limit>0.){
        float limit=border-chart_limit;
        float eddy=abs(limit-.33+wave.x*.33);
        float rim_surf=1.-smoothstep(.05,.49,eddy);
        col=mix(col,vec3(.026,.09,.16),.78*smoothstep(-.15,4.,limit));
        col+=vec3(.52,.76,.79)*rim_surf*(.3+.43*lace);
    }
    ALBEDO=col*tint*mix(vec3(1.),vec3(.41,.668,.726),lee);
}
void light(){
    DIFFUSE_LIGHT+=(.7+.30*ATTENUATION);
}

