shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,depth_test_disabled,cull_disabled,shadows_disabled;
// The wall of the bottle, seen from inside. Not a thing in the sea: it lies over the picture, curves down at both sides and
// shows, large and out of focus, the room the bottle stands in. fury/bottle.gd feeds it.
uniform sampler2D study:filter_linear_mipmap,repeat_enable,source_color;
uniform float clock;
uniform float aspect=.5625;
uniform float roll=0.;
uniform float night=0.;
uniform float eye=0.;    // 1: somebody looks in
uniform float big=0.;    // his own fight: the eye stands larger and lower
uniform float lid=0.;
uniform vec2 look;
uniform vec2 drift;
uniform float crack=0.;  // 0 whole, 1 all over, 2 about to go
uniform float gone=0.;
uniform float flash=0.;
varying vec2 at;
void vertex(){
    at=VERTEX.xy;
    // The Compatibility renderer draws upside down and says so in its projection.
    POSITION=vec4(VERTEX.x,VERTEX.y*sign(PROJECTION_MATRIX[1][1]),0.,1.);
}
float dice(vec2 c){return fract(sin(dot(c,vec2(127.1,311.7)))*43758.5453);}
vec2 dice2(vec2 c){return fract(sin(vec2(dot(c,vec2(127.1,311.7)),dot(c,vec2(269.5,183.3))))*43758.5453);}
// Distance to the nearest edge between two splinters.
float seams(vec2 p){
    vec2 cell=floor(p);
    vec2 f=p-cell;
    float a=9.;
    float b=9.;
    for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){
        vec2 o=vec2(float(x),float(y));
        float d=length(o+dice2(cell+o)*.9-f);
        if(d<a){b=a;a=d;}else if(d<b)b=d;
    }
    return b-a;
}
void fragment(){
    // y runs up, one unit is half the height of the screen.
    vec2 p=vec2(at.x*aspect,at.y);
    float c=cos(roll);
    float s=sin(roll);
    vec2 q=vec2(p.x*c-p.y*s,p.x*s+p.y*c);
    float side=q.x/aspect;
    // Where the sea ends and the glass begins: an arc that comes lower at the sides, and lower still when he leans in.
    float low=.75-.31*eye-.05*big*eye-.21*side*side;
    float h=q.y-low;
    float wall=smoothstep(-.012,.17,h);
    float flicker=.90+.06*sin(clock*7.3)+.04*sin(clock*11.9+1.);
    // The room, curved by the glass.
    vec2 uv=vec2(.5+side*.27/(1.+.35*h)+drift.x,.94-h*1.15+drift.y*.25-.10*side*side);
    vec3 room=texture(study,uv).rgb;
    room*=flicker*(1.25-.35*night);
    vec3 col=room*vec3(.92,1.02,.98);
    float a=wall*.95;
    // --- the eye
    if(eye>.001){
        vec2 mid=vec2(.10*sin(clock*.23)*aspect,low+.19+.03*big+.30*(1.-eye));
        vec2 e=(q-mid)/mix(.150,.170,big);
        float open=1.-lid;
        float almond=(.72-.34*e.x*e.x)*open;
        float brow=-.56+.26*e.x*e.x;
        // Skin in broad planes, warm on the side of the candle
        float plane=floor((atan(e.y,e.x)+3.1416)*2.2+length(e)*1.1);
        vec3 skin=mix(vec3(.46,.27,.18),vec3(.93,.64,.43),clamp(.52+.30*e.x+.18*e.y+.16*(dice(vec2(plane,3.))-.5),0.,1.))*flicker;
        // Wrinkles under the eye, a heavy lid above it
        skin*=1.-.22*smoothstep(.05,.0,abs(e.y+.84-.20*e.x*e.x))*step(abs(e.x),1.25)-.14*smoothstep(.05,0.,abs(e.y+1.05-.26*e.x*e.x))*step(abs(e.x),1.1);
        skin*=1.-.30*smoothstep(.07,.0,abs(e.y-almond-.15))*step(abs(e.x),1.25);
        // Silver brow in separate tufts
        float tuft=fract(e.x*4.2+.3*e.y);
        float hair=smoothstep(.16,.10,abs(e.y-1.16+.20*e.x*e.x)-.10*(1.-tuft))*step(abs(e.x),1.55);
        skin=mix(skin,mix(vec3(.60,.62,.68),vec3(.95,.95,.97),tuft)*flicker,hair);
        // White, iris in facets, pupil, the candle in it
        vec3 ball=mix(vec3(.98,.95,.90),vec3(.62,.58,.60),smoothstep(.35,1.25,length(e-vec2(0.,-.08))));
        vec2 i=e-look*vec2(.42,-.22);
        float r=length(i);
        float sector=floor(atan(i.y,i.x)*3.5);
        vec3 iris=mix(vec3(.30,.62,.78),vec3(.66,.90,.95),dice(vec2(sector,floor(r*6.))));
        iris=mix(iris,vec3(.95,.72,.34),smoothstep(.34,.24,r)*.85);
        iris*=1.-.55*smoothstep(.46,.55,r);
        ball=mix(ball,iris,smoothstep(.56,.535,r));
        ball=mix(ball,vec3(.03,.03,.06),smoothstep(.235,.215,r));
        ball+=vec3(1.,.86,.55)*smoothstep(.10,.05,length((i-vec2(.17,.20))*vec2(1.5,.8)))*flicker;
        ball+=vec3(.7,.8,.9)*.5*smoothstep(.06,.03,length(i+vec2(.20,.16)));
        ball*=1.-.45*smoothstep(.22,.0,almond-e.y);
        float seen=step(-.66*open+.30*e.x*e.x*open,e.y)*step(e.y,almond);
        vec3 face=mix(skin,ball,seen);
        // The rim of his glass
        float ring=abs(length(e*vec2(.80,.92))-1.28);
        face=mix(face,mix(vec3(.62,.40,.14),vec3(1.,.86,.50),smoothstep(.06,.0,abs(ring-.02)))*flicker,smoothstep(.115,.10,ring));
        float in_=smoothstep(2.05,1.45,length(e*vec2(.72,.80)))*eye;
        col=mix(col,face*(1.-.25*night),in_*.96);
        a=max(a,in_*smoothstep(-.05,.08,h)*.97);
    }
    // Where water and glass meet: a bright lip, and the sea seen through the thick of it.
    a=max(a,smoothstep(.05,.0,abs(h))*.55);
    col=mix(col,vec3(.62,.96,.88)*(1.-.45*night),smoothstep(.055,.012,abs(h)));
    col=mix(col,vec3(1.),smoothstep(.010,.003,abs(h-.018))*.8);
    // Long lights that lie on the glass
    float broken=smoothstep(.30,.42,fract(side*.62+.13+.02*sin(clock*.4)));
    float lights=smoothstep(.014,.006,abs(h-.105))*broken+.6*smoothstep(.007,.003,abs(h-.135))*smoothstep(.5,.6,fract(side*.9+.4));
    col+=vec3(1.,.97,.88)*lights*.75;
    a=max(a,lights*.7);
    // The sides of the bottle
    float edge=smoothstep(.90,1.0,abs(at.x));
    float strip=edge*.30*smoothstep(1.,.2,h+1.)+smoothstep(.012,.005,abs(abs(at.x)-.955))*smoothstep(-.9,-.5,at.y)*smoothstep(.5,.1,at.y)*.50;
    col=mix(mix(vec3(.66,.95,.88)*(1.-.4*night),vec3(1.),.4),col,step(strip,a));
    a=max(a,strip);
    // Cracks run out from where he was hit.
    if(crack>0.){
        vec2 w=q*3.1+1.7;
        float d=min(seams(w),seams(w*2.3+4.)*.55+.02);
        float r=length(q-vec2(.05,.34));
        float grow=smoothstep(crack*1.35+.10,crack*1.35-.25,r+.22*dice(floor(w*1.3)));
        float line=smoothstep(.030+.02*max(0.,crack-1.),.0,d)*grow;
        float face=grow*(.05+.13*max(0.,crack-1.))*dice(floor(w*2.)+3.);
        col=mix(col,vec3(.93,1.,.98),max(line,face*.7));
        a=max(a,max(line*.85,face));
    }
    col=mix(col,vec3(1.,.97,.88),flash);
    a=max(a,flash*.95)*(1.-gone*(1.-flash));
    ALBEDO=col;
    ALPHA=clamp(a,0.,1.);
}
