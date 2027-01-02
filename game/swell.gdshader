shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_always,shadows_disabled;
// One body of water that runs over the sea: a long back, a crest, a lip that falls where it breaks, a trough in front.
// The mesh (fury/swell.gd) carries two cross sections, the round swell and the breaker. Every stretch of the crest goes
// from one to the other and back in its own time. ring>0 bends the same wave into a circle.
// VERTEX x,y: the swell, z: place along the crest -1..1.  UV2: the breaker.  UV.x: 0 wake, .5 crest, 1 trough.  COLOR.r: spray.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform vec3 deep=vec3(.03,.36,.60);
uniform vec3 shoal=vec3(.28,.88,.80);
uniform vec3 foam=vec3(1.);
uniform vec3 dye=vec3(1.);
uniform vec4 glow=vec4(0.);  // a warning colour that runs along the crest
uniform float gloom=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float bolt=0.;
uniform float clock=0.;
uniform float high=1.6;
uniform float wide=1.;
uniform float curl=.6;      // how much of the crest breaks
uniform float half_=13.;
uniform float gap=0.;
uniform float open=0.;      // half width of the way through, 0 for none
uniform float ring=0.;
uniform float seed=0.;
uniform float rise=1.;
uniform float wash=1.;      // foam left on the water behind
uniform bool fine=true;
varying vec3 wp;
varying vec3 form;          // place across the wave, height 0..1, how far it breaks
varying float mask;
varying float fleck;
varying vec3 round_;         // the side the water turns to, without facets
float wander(float z){return sin(z*.55+seed+clock*.55)*.6+sin(z*1.27-seed*2.-clock*.9)*.4;}
void vertex(){
    bool drop=COLOR.r>.5;
    float z=VERTEX.z*half_;
    float span=z;
    float edge=0.;
    float around=0.;
    if(ring>0.){
        around=VERTEX.z*3.14159265;
        // Two ways through, facing each other.
        float hole=min(abs(around),3.14159265-abs(around));
        mask=open>0.?smoothstep(-.35,1.25,(hole-open)*max(ring,1.)):1.;
        span=around*max(ring,3.);
    }else{
        mask=smoothstep(half_,half_-3.2,abs(z));
        if(open>0.)mask*=smoothstep(open-.45,open+1.2,abs(z-gap));
    }
    float breaks=clamp(curl*1.15+.55*(ring>0.?sin(around*5.+seed+clock*.7)*.7:wander(z))-.12,0.,1.)*smoothstep(.45,.95,rise)*mask;
    float lift=(ring>0.?.90+.10*sin(around*9.+seed):.84+.13*sin(z*.83+seed+clock*.35)+.07*sin(z*2.1-clock*.8+seed))*mask;
    // A breaking stretch stands a little higher.
    lift*=.92+.14*breaks;
    vec2 cut=mix(VERTEX.xy,UV2,breaks);
    cut.x*=wide*(.72+.28*lift*rise);
    float bend=ring>0.?.12*sin(around*7.+seed):.34*sin(z*.31+seed)+.13*sin(z*.93+seed*3.);
    form=vec3(UV.x,cut.y,breaks);
    // The lip hangs in rags, not in a straight hem.
    float hem=breaks*(1.-smoothstep(.0,.075,abs(UV.x-.63)));
    cut+=vec2(.10*sin(z*2.3+seed*5.),-.13*sin(z*3.7+seed*3.)-.07*sin(z*8.1))*hem;
    fleck=0.;
    if(drop){
        // Spray: thrown up off the lip, left behind by the wave. UV: birth and size of the drop, NORMAL: its corner.
        float life=fract(clock*(.75+.5*UV.y)+UV.x*7.31);
        float s=(.035+.11*UV.y*UV.y)*sin(3.14159*sqrt(life))*step(.25,breaks)*rise*(.6+.4*high/1.6);
        cut=vec2(.35-3.4*life*(.4+UV2.x),(1.02+(1.2+1.5*UV2.y)*life-2.9*life*life))*vec2(wide,1.);
        z+=(UV2.x-.5)*life*1.2;
        fleck=1.;
        form=vec3(.5,1.,1.);
        vec3 p=vec3(cut.x+bend,max(.02,cut.y*lift*high*rise),z);
        if(ring>0.)p=vec3((ring+p.x)*cos(around),p.y,(ring+p.x)*sin(around));
        VERTEX=p+NORMAL*s;
    }else{
        vec3 p=vec3(cut.x+bend,cut.y*lift*high*rise,z);
        if(ring>0.){float r=max(.02,ring+p.x);p=vec3(r*cos(around),p.y,r*sin(around));}
        VERTEX=p;
        VERTEX.y+=.035;
    }
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 side=vec3(NORMAL.x*(.6+.4*lift*rise),NORMAL.y,0.);
    if(ring>0.)side=vec3(side.x*cos(around),side.y,side.x*sin(around));
    round_=mat3(MODEL_MATRIX)*side;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    vec3 eye=INV_VIEW_MATRIX[2].xyz;
    if(dot(n,eye)<0.)n=-n;
    // Water keeps a hint of facets, no more: hard ones belong to the ice.
    if(fleck<.5)n=normalize(mix(n,normalize(round_+.001),.72));
    float high_=clamp(form.y,0.,1.1);
    // The pattern of the water is fixed to the sea. The wave runs through it, it does not carry it along.
    vec2 at=wp.xz;
    vec4 a=texture(grain,at*.083+vec2(clock*.013,-clock*.017));
    vec4 b=texture(grain,at.yx*vec2(.19,-.19)+a.ga*.08+vec2(-clock*.012,clock*.01));
    float net=a.r*.58+b.r*.62;
    float front=smoothstep(.50,.56,form.x);
    float lit=dot(n,normalize(vec3(-.62,.74,.26)));
    // Thick water is dark. Towards the crest it thins and the light comes through.
    float thin=smoothstep(.25,1.,high_);
    vec3 col=mix(deep,mix(deep,shoal,.34),smoothstep(.0,.7,high_)*.8+.2*(a.g-.3));
    col=mix(col,mix(deep,shoal,.80),thin*thin*mix(.42,.74,front));
    col*=1.-.22*front*(1.-smoothstep(.15,.75,high_));
    // Under the lip lies the shade of the wave.
    float hollow=front*form.z*smoothstep(.62,.70,form.x)*(1.-smoothstep(.84,.93,form.x));
    col*=1.-.42*hollow;
    col*=.76+.40*clamp(lit,0.,1.);
    col+=shoal*net*(.05+.12*thin)+vec3(.05,.07,.07)*smoothstep(.80,.97,lit)*(1.-front);
    // Water drawn up the face: long threads towards the crest.
    float along=ring>0.?atan(at.y-NODE_POSITION_WORLD.z,at.x-NODE_POSITION_WORLD.x)*ring:dot(at,vec2(-MODEL_MATRIX[0].z,MODEL_MATRIX[0].x));
    along+=.9*(form.x-.5)*front+.12*sin(form.x*9.+along*.8)*front;
    float thread=texture(grain,vec2(along*.27,form.x*.55-clock*.34)).a;
    float fine_thread=texture(grain,vec2(along*.85+.3*thread,form.x*.8-clock*.5)).g;
    col*=1.-.13*front*smoothstep(.55,.30,thread)*smoothstep(.02,.3,high_);
    col+=mix(shoal,foam,.6)*front*(.17*smoothstep(.50,.72,thread)+.09*smoothstep(.54,.70,fine_thread))*smoothstep(.02,.35,high_)*(1.-hollow*.6);
    // Foam: a bright line on the crest, lace that slides down the back, a boiling foot, a torn sheet left behind.
    float lace=texture(grain,at*.23+vec2(.0,clock*.008)).a*.55+texture(grain,at.yx*.57-vec2(clock*.011,.0)).g*.42+(fine?.26*(texture(grain,at*1.31+vec2(clock*.02,0.)).a-.38):0.);
    float comb=texture(grain,vec2(along*.62,form.x*.9-clock*.11)).g*.38+lace*.77;
    // A thin bright line where the wave is whole, a torn mane where it breaks.
    float line=smoothstep(.47,.493,form.x+.02*(comb-.5))*(1.-smoothstep(.512,.535,form.x));
    float reach=mix(.505,.60,form.z)+.05*form.z*smoothstep(.40,.70,fine_thread);
    float mane=smoothstep(mix(.49,.452,form.z),.505,form.x)*(1.-smoothstep(reach-.014,reach+.014,form.x+.13*(comb-.55)));
    float white=max(line*.85*smoothstep(.3,.7,high_),mane*smoothstep(.505,.60,comb+.19*form.z*smoothstep(.44,.52,form.x)-.06));
    white*=smoothstep(.02,.3,form.z+.55*line);
    float crest=max(line,mane);
    float back=(1.-front)*smoothstep(.13,.46,form.x);
    white=max(white,back*smoothstep(.69,.79,lace+.22*form.z*smoothstep(.25,.48,form.x))*.75);
    float foot=smoothstep(.79,.87,form.x+.05*(lace-.5))*(1.-smoothstep(.885,.95,form.x+.10*(b.a-.5)));
    white=max(white,foot*smoothstep(.49,.60,comb+.14*form.z)*mix(.55,.95,form.z));
    float tail=(1.-smoothstep(.13,.30,form.x))*wash;
    float sheet=tail*smoothstep(.0,.13,form.x);
    float torn=smoothstep(.60,.72,lace+.20*form.x/.13*form.z-.02);
    white=max(white,sheet*torn*.72);
    if(fleck>.5)white=1.;
    vec3 froth=mix(mix(foam,shoal,.35)*vec3(.72,.86,.92),vec3(1.)*mix(foam,vec3(1.),.4),clamp(.10+.62*lit+1.5*(comb-.52),0.,1.));
    col=mix(col,froth,white);
    col*=dye;
    col=mix(col,glow.rgb,glow.a*clamp(.45*thin+.75*crest+.35*front*thin,0.,1.));
    // The same weather as the sea around it, see water.gdshader.
    col=mix(col,col*vec3(.46,.48,.63)+vec3(.030,.024,.050),gloom);
    vec3 sunset=col*vec3(1.02,.76,.68)+vec3(.16,.06,.035)+vec3(1.,.62,.24)*.12*crest;
    col=mix(col,sunset,amber*.90);
    vec3 moon=col*vec3(.21,.29,.45)+vec3(.010,.026,.066)+mix(shoal,vec3(.42,.66,.86),.5)*(.09*thin+.05*net)+vec3(.10,.25,.29)*white;
    col=mix(col,moon,night);
    col+=vec3(.26,.5,.73)*bolt*(.15+.5*white+.3*thin);
    ALBEDO=col;
    // At both feet the wave is the sea itself: only its foam stays.
    float body=smoothstep(.10,.27,form.x)*(1.-smoothstep(.90,.995,form.x));
    body*=smoothstep(.0,.14,high_*rise+.10*front);
    float fade=mask*smoothstep(.02,.30,rise);
    ALPHA=clamp(max(body*.97,white),0.,1.)*mix(smoothstep(.0,.35,mask),1.,step(.999,mask))*smoothstep(.02,.30,rise);
    if(fleck<.5 && ALPHA<.02)discard;
}
void light(){}
