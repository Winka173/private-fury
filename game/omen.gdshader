shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// Danger as the sea shows it: the water darkens, foam gathers at the edge, one thin line says exactly how far it reaches.
// A front of foam runs through the dark water and gets to the far side at the moment of the blow. All lengths are in sea units,
// so a line is as thin on a wide mark as on a small one. Filled by fury/omen.gd.
// INSTANCE_CUSTOM: kind, t (0 to 1, the blow), one number of the kind, strength. COLOR: tone, a second number of the kind.
#include "res://sea_tone.gdshaderinc"
#include "res://froth.gdshaderinc"
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock=0.;
uniform float night=0.;
uniform float paper=0.;
uniform bool fine=true;
const float ROOM=.8;      // the foam outside the line: fury/omen.gd adds as much to every side
const float PI2=6.2831853;
varying vec2 q;
varying vec2 world;
varying vec2 size;
varying vec4 data;
varying vec4 tone;
void vertex(){
    data=INSTANCE_CUSTOM;
    tone=COLOR;
    size=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[2].xyz));
    q=VERTEX.xz*size;
    size=size*.5-ROOM;
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
// Wavelets like arrow heads that run along x. 1 on the crest.
float heads(float x,float side,float gap,float pace,float torn){
    float u=fract((x+side*.9+torn)/gap-clock*pace);
    return smoothstep(.0,.30,u)*(1.-smoothstep(.30,.42,u));
}
void fragment(){
    float kind=data.x;
    float t=clamp(data.y,0.,1.);
    vec4 n=texture(grain,world*.13+clock*vec2(.013,-.009));
    vec4 m=texture(grain,world*.47-clock*vec2(.006,.011));
    float cells=texture(grain,world*1.05+n.ga*.1).b;
    float rag=(m.a-.5)*.55;
    float torn=rag+(n.a-.5)*1.1;
    float r=length(q);
    float a=atan(q.y,q.x);
    float e=-9.;          // how far inside the line, in units
    float front=-9.;      // how far behind the running front
    float ends=1.;        // where the mark fades for want of an edge
    float core=0.;        // the shadow of what falls
    float streak=0.;      // wavelets
    float bite=0.;        // teeth
    float facet=1.;
    float calm=1.;        // 0 for what is no danger: no dark, no line
    float foam=0.;
    float line=1.;
    if(kind<.5){
        // A blow from above. Its shadow grows until it fills the circle. z: teeth that close. a: hole in the middle, share of the reach.
        float R=size.x;
        e=R-r;
        if(tone.a>.01){
            e=min(e,r-R*tone.a);
            front=r-mix(R,R*tone.a,t);
        }else if(data.z>.5){
            float many=floor(7.+R*1.6);
            float turn=fract(a/PI2*many);
            float one=floor(a/PI2*many+.0001);
            float long=R*(.14+.50*t)*(.80+.20*sin(one*5.3));
            float into=(r-(R-long))/long;
            float edge=into-abs(turn*2.-1.);
            bite=step(r,R)*smoothstep(0.,.05,edge);
            // Cut like all teeth of this sea: one face in the light, one in the shade, the root lost in the dark.
            facet=(turn<.5?1.:.62)*mix(1.,.45,smoothstep(.45,1.,into));
            core=(1.-smoothstep(R*.35,R*.95,r))*.75;
            front=-9.;
        }else{
            float reach=R*(.10+.90*t);
            // Below 0 nothing falls here: the place itself hurts.
            if(data.y>=0.){
                core=1.-smoothstep(reach-.30-.25*(1.-t),reach+.05,r+(m.a-.5)*.08);
                front=reach-r;
            }
        }
    }else if(kind<1.5){
        // A fan: guns, breath, jaws. z: half its angle. a: 1 when its far side has no edge.
        float R=size.x;
        float off=abs(a);
        e=off>data.z+1.5?-9.:r*sin(clamp(data.z-off,-1.5,1.5));
        if(tone.a>.5)ends=1.-smoothstep(.52,.97,r/R);
        else e=min(e,R-r);
        ends*=smoothstep(.5,1.6,r);
        front=R*t-r;
        streak=heads(r,off*r*.45,2.1,1.5,torn)*.62;
    }else if(kind<2.5){
        // A lane: a charge, a beam, a shot. Arrow heads of foam run the way the blow will run. a: 1 a quiet lane, no more than a seam in the water.
        float L=size.x*2.;
        float x=q.x+size.x;
        float side=abs(q.y);
        e=size.y-side;
        ends=smoothstep(-.3,1.3,x)*(1.-smoothstep(L-2.2,L,x));
        front=L*t-x;
        streak=heads(x,side,2.7,1.35,torn)*smoothstep(0.,.25,e);
        streak*=mix(1.,.55,tone.a);
        line=mix(1.,.55,tone.a);
    }else if(kind<3.5){
        // A circle of lights that swim round something open, or round the ship herself.
        float R=size.x;
        calm=0.;
        float turn=fract(a/PI2*3.+clock*.42);
        float tail=pow(turn,1.6)*(1.-smoothstep(.93,1.,turn));
        foam=(1.-smoothstep(.02+.10*tail,.05+.17*tail,abs(r-R*(.955+.02*sin(clock*5.)))))*smoothstep(.12,.5,tail)*1.25;
        foam=max(foam,(1.-smoothstep(.0,.045,abs(r-R*.80)))*.30*(.6+.8*m.a));
    }else if(kind<4.5){
        // Under a storm: cloud wound round a dark eye, ragged at the rim. z: seed.
        float R=size.x;
        float spin=a+1.5*log(r/R+.12)+clock*.24;
        vec2 w=vec2(cos(spin),sin(spin))*r;
        float puff=texture(grain,w*.085+data.z).a*.65+texture(grain,w*.24-data.z).a*.35;
        float body=1.-smoothstep(.62,1.06,r/R+(puff-.5)*.85);
        vec3 low=mix(vec3(.010,.008,.030),vec3(.085,.060,.170),smoothstep(.35,.72,puff));
        ALBEDO=low;
        ALPHA=body*data.w*(.66+.20*smoothstep(.3,.9,1.-r/R));
        if(ALPHA<.004)discard;
    }else if(kind<5.5){
        // A ring with two openings. z: half an opening. t: 1 when it runs.
        float R=size.x;
        float off=min(abs(a),3.14159-abs(a));
        float gate=r*sin(clamp(off-data.z,-1.5,1.5));
        float deep=min(.55+.25*tone.a,R*.6);
        e=min(min(R-r,r-(R-2.*deep)),gate);
        front=r-(R-2.*deep*(1.-t));
        line=step(R-r,r-(R-2.*deep)+.02);
        line=max(line,step(gate,.3));
    }else if(kind<6.5){
        // A way out: arrow heads on smooth water, and nothing else. z: how many lengths it runs per second.
        float x=q.x+size.x;
        float side=abs(q.y);
        calm=0.;
        foam=heads(x,side,2.2,1.15,rag*.35)*(1.-smoothstep(size.y*.80,size.y,side+rag*.3));
        foam*=smoothstep(0.,1.2,x)*(1.-smoothstep(size.x*2.-2.,size.x*2.,x))*1.15;
    }else if(kind>7.5){
        // A ripple that somebody makes: a song, a lure. Uneven, here and there only a glint.
        calm=0.;
        float off=abs(r-size.x+(n.g-.5)*.34+.05*sin(a*7.+clock*2.));
        foam=(1.-smoothstep(.01,.07+.10*m.a,off))*(.25+1.1*smoothstep(.32,.62,n.a+.3*(m.g-.5)));
        foam=max(foam,(1.-smoothstep(.0,.5,off))*.16);
    }else if(data.z>.5){
        // The water a fin throws up: a torn bow wave that trails off along both sides.
        calm=0.;
        float side=abs(q.y);
        float x=q.x+side*1.5-size.x*.55;
        float arm=1.-smoothstep(0.,size.y,side);
        float how=exp(-pow(x/(.13+.16*arm),2.))*(.45+.65*arm)+.55*exp(-pow((x+.34)/.20,2.))*arm*m.a*1.6;
        foam=lace(how*(.6+.7*m.a),cells,m.r,.12);
    }else{
        // One arrow head.
        float side=abs(q.y);
        float x=q.x+side*.9-size.x*.35;
        calm=0.;
        foam=(1.-smoothstep(.10,.17,abs(x)*.8/max(size.x,.1)))*(1.-smoothstep(size.y*.80,size.y*.95,side+rag*.15));
        foam+=.55*(1.-smoothstep(.05,.11,abs(x+size.x*.62)*.8/max(size.x,.1)))*(1.-smoothstep(size.y*.62,size.y*.75,side+rag*.15));
    }
    if(kind>3.5&&kind<4.5){
        // drawn above
    }else{
    float last=smoothstep(.72,1.,t);
    vec3 col;
    float alpha;
    if(calm<.5){
        // Light on the water, in its own tone, white at heart.
        float glow=clamp(foam,0.,1.);
        col=mix(tone.rgb,vec3(1.),smoothstep(.72,1.,glow)*.45*(.6+.8*m.a));
        alpha=glow*(.62+.38*smoothstep(.2,.7,m.a+.25));
        if(paper>.5)col=pow(tone.rgb,vec3(2.6))*vec3(.92,.58,.60);
    }else{
        float aa=fwidth(e);
        float in_=smoothstep(-.10,.22,e+rag*.25);
        float done=smoothstep(-.05,.10,front+rag*.5);
        // Dark water, darkest at the edge and where the front has been.
        // Small swells stand in it, as over something that presses from below.
        float swell=sin(e*5.2+clock*2.6+5.*(n.a-.5)+2.*(m.g-.5));
        float shade=in_*(.34+.16*(n.a-.3)+.16*done+.22*exp(-max(e,0.)*1.3));
        shade=max(shade,in_*core*(.56+.16*t));
        // The last moment: the edge glows into the dark.
        float burn=in_*last*exp(-max(e,0.)*2.2)*.55*line;
        vec3 dark=mix(vec3(.004,.020,.036),tone.rgb*vec3(.20,.10,.12),.25+.30*t);
        dark+=vec3(.014,.052,.066)*smoothstep(.1,1.,swell)*(.5+1.3*m.a)*(1.-core);
        // Foam: a torn hem outside the line, the front, the wavelets.
        // It lies thick in some places and is a few flecks in others, and it never lies still.
        float heap=smoothstep(.34,.66,texture(grain,world*.085+vec2(clock*.021,-clock*.017)).a);
        float out_=e+.10+.07*sin(clock*1.9+n.g*9.);
        float hem=exp(-pow(out_/(out_<0.?.11+.20*heap:.08),2.))*(.22+.42*heap+.34*m.a);
        // Water full of air: a pale breath round the foam, so the dark does not end like a cut.
        float air=exp(-pow(max(0.,-out_)/.30,2.))*exp(-pow(max(0.,out_)/.22,2.))*(.35+.45*heap)*.55;
        float run=exp(-pow((front-.06)/(kind<.5?.085:.15),2.))*in_*(.20+.34*heap+.5*m.a);
        float arrows=streak*in_*(.34+.34*done+.34*heap);
        float how=max(max(hem,run),arrows*(.72+.5*m.a));
        float white=lace(how,cells,m.r,fine?.12:.16);
        vec3 froth=at_sea(froth_tone(.92,night*.55));
        float w=(.034+.030*last)*line;
        // The line lies on the water: it gives a little with the swell, and glints in some places more than in others.
        float ride=e-.06+.11*(n.g-.5)+.035*sin(clock*2.3+dot(world,vec2(1.7,1.1)));
        float rim=line<.01?0.:1.-smoothstep(w,w+max(aa,.02),abs(ride));
        rim*=mix(1.,.45+.55*smoothstep(.36,.60,m.g+.25*n.r-.10),(.25+.75*(1.-line))*(1.-last));
        col=mix(dark,tone.rgb,burn);
        air*=1.-white;
        col=mix(col,froth*vec3(.42,.72,.78),air*(1.-in_*.6));
        col=mix(col,mix(froth,tone.rgb,.05),white*(.62+.38*smoothstep(.3,.75,how)));
        if(bite>.01){
            col=mix(col,mix(vec3(.93,.93,.80),tone.rgb,.18*last)*facet,bite);
            shade=max(shade,bite*(.62+.33*t));
        }
        alpha=max(max(max(shade,burn),white*(.58+.34*smoothstep(.25,.7,how))),air*.55);
        col=mix(col,tone.rgb,rim);
        alpha=max(alpha,rim*.97);
        if(paper>.5){
            // On the chart it is drawn: a pen line, and strokes that fill the shape as the blow comes.
            vec3 ink=pow(tone.rgb,vec3(2.6))*vec3(.92,.58,.60);
            ink=mix(ink,vec3(.26,.055,.045)*(.4+tone.r),.55*tone.r);   // red ink that has dried
            float pen=smoothstep(.07,.19,abs(fract((world.x+world.y)*1.15+rag*.25)-.5)*2.*(.5+.5*m.a));
            pen=(1.-pen)*in_*max(done,core);
            rim=max(rim,1.-smoothstep(.05,.09,abs(e-.06+rag*.10)));
            col=ink;
            alpha=max(max(rim*.95,pen*.85),max(in_*(.10+.10*done),bite*.5));
            alpha=max(alpha,streak*in_*.5*smoothstep(.3,.6,m.a+.2));
        }
        alpha*=ends;
    }
    ALBEDO=col;
    ALPHA=clamp(alpha,0.,.97)*data.w;
    if(ALPHA<.004)discard;
    }
}
