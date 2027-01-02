shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,depth_test_disabled,cull_disabled,shadows_disabled;
// The wall of the bottle, seen from inside. Not a thing in the sea: it lies over the picture, curves down at both sides and
// shows, large and out of focus, the room the bottle stands in. fury/bottle.gd feeds it.
uniform sampler2D study:filter_linear_mipmap,repeat_enable,source_color;
// His eye is painted, tools/collector_eye.py. The shader moves the lid, the lashes and the gaze and puts the glass before it.
uniform sampler2D eye_skin:filter_linear_mipmap,repeat_disable;
uniform sampler2D eye_ball:filter_linear_mipmap,repeat_disable;
uniform sampler2D eye_iris:filter_linear_mipmap,repeat_disable;
uniform sampler2D eye_lash:filter_linear_mipmap,repeat_disable;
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
float lid_up(float x){return .70*(1.-pow(min(1.,abs(x)/1.42),2.2))+.06*x;}
float lid_low(float x){return -.50*(1.-pow(min(1.,abs(x)/1.42),2.4))+.06*x;}
// One blow on the glass: cracks run out from the place, fork, thin out and end; a few short ones join them like a web.
// x: how much of a crack, y: which side of it the light falls on, z: a number for the splinter between two cracks.
vec3 blow(vec2 p,float grow){
    float r=length(p);
    float a=atan(p.y,p.x)/6.28318+.5;
    vec3 o=vec3(0.);
    float web=0.;
    const float N=13.;
    float cell=floor(a*N);
    for(int k=-1;k<2;k++){
        float id=mod(cell+float(k)+N,N);
        vec2 d=dice2(vec2(id,4.));
        float reach=(.45+1.25*d.y)*grow;
        // The line wanders in straight bits, as glass does.
        float bit=r*7.+d.x*5.;
        float walk=mix(dice(vec2(id,floor(bit))),dice(vec2(id,floor(bit)+1.)),fract(bit))-.5;
        float at_=(cell+float(k)+.22+.56*d.x+walk*.30*min(1.,r*3.))/N;
        float gap=(a-at_)*6.28318*r;
        float thick=.0095*pow(max(0.,1.-r/max(.01,reach)),.8)+.0012;
        float on=step(r,reach);
        float line=on*(1.-smoothstep(thick*.55,thick,abs(gap)));
        if(line>o.x)o=vec3(line,sign(gap),o.z);
        // A fork, from half way out
        float from=.16+.25*d.y;
        float turn=(d.x>.5?1.:-1.)*(r-from)*.55;
        float fork=step(from,r)*step(r,from+reach*.42);
        float thin=.0055*(1.-clamp((r-from)/max(.01,reach*.42),0.,1.))+.001;
        line=fork*on*(1.-smoothstep(thin*.5,thin,abs(gap-turn)));
        if(line>o.x)o=vec3(line,sign(gap-turn),o.z);
    }
    // Chords between neighbours, closer together near the blow
    float step_=log2(max(.02,r)*16.)*1.5;
    float ring=floor(step_);
    float have=step(.42,dice(vec2(cell,ring+9.)))*step(r,.62*grow);
    float mid=exp2((ring+.35+.3*dice(vec2(ring,cell)))/1.5)/16.;
    float bow=mid*(1.+.10*cos((fract(a*N)-.5)*3.1416));
    web=have*(1.-smoothstep(.0012,.0034,abs(r-bow)));
    if(web*.8>o.x)o=vec3(web*.8,sign(r-bow),0.);
    o.z=dice(vec2(cell,ring+step(bow,r)));
    return o;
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
        // Thick glass bends him a little, and more towards the rim.
        vec2 thick=e*(1.+.035*dot(e,e)*.3)+.012*vec2(sin(e.y*5.+clock*.3),cos(e.x*4.+clock*.23));
        e=thick;
        float top=lid_up(e.x);
        float low_=lid_low(e.x);
        float edge=mix(low_+.03,top,open);
        float fold=top+.24;
        // The lid is drawn out of its fold: between fold and edge the painting is stretched.
        float y=e.y;
        if(e.y>edge&&e.y<fold)y=mix(top,fold,(e.y-edge)/(fold-edge));
        else if(e.y<=edge&&e.y>=low_)y=low_;
        vec2 on_=vec2((e.x+2.1)/4.2,(1.75-y)/3.2);
        vec3 skin=textureLod(eye_skin,1.-abs(1.-abs(on_)),.6).rgb*flicker;
        skin*=1.-.30*(1.-open)*smoothstep(.10,.0,abs(e.y-edge));
        // The white, rolled under the lid; the iris lies deeper than the clear front of the eye.
        vec3 ball=textureLod(eye_ball,vec2((e.x+1.5)/3.,(.78-e.y)/1.4),.8).rgb;
        vec2 i=(e-look*vec2(.42,-.22))/.60;
        float r=length(i);
        vec2 sunk=i*(1.+.10*(1.-min(1.,r)))-look*vec2(.05,-.03);
        vec4 iris=textureLod(eye_iris,vec2(.5+.5*sunk.x,.5-.5*sunk.y),.5);
        ball=mix(ball,ball*vec3(.55,.50,.52),smoothstep(1.28,.95,r)*.55);
        ball=mix(ball,iris.rgb*(1.15+.25*flicker),iris.a);
        // Wet: the candle and the window stand in it, a soft bow of light under the lid, the lid throws its shade.
        vec2 c1=(i-vec2(.34,.36));
        ball+=vec3(1.,.84,.56)*(smoothstep(.17,.08,length(c1*vec2(1.7,.95)))*1.1+.28*exp(-dot(c1,c1)*9.))*flicker;
        vec2 w1=abs(i-vec2(-.40,.30)+.10*i.yx);
        float pane_=smoothstep(.17,.13,max(w1.x*1.25,w1.y))*smoothstep(.006,.022,min(w1.x,w1.y));
        ball+=vec3(.60,.78,.92)*.60*pane_;
        ball+=vec3(.50,.55,.58)*.30*smoothstep(.05,.0,abs(length(i+vec2(.0,-.06))-.90))*smoothstep(.1,.9,-i.y);
        ball*=1.-.62*smoothstep(.34,.0,edge-e.y)-.22*smoothstep(.10,.0,e.y-low_);
        ball+=vec3(1.,.90,.80)*.45*smoothstep(.030,.008,abs(e.y-low_-.030))*smoothstep(1.3,.6,abs(e.x));
        float seen=smoothstep(low_-.012,low_+.012,e.y)*smoothstep(edge+.012,edge-.012,e.y)*step(abs(e.x),1.43);
        vec3 face=mix(skin,ball,seen);
        // Lashes stand out from the edge of the lid and turn down with it; their shade falls on the eye.
        float tall=mix(.46,-.34,smoothstep(.15,.95,lid));
        tall=abs(tall)<.06?.06*sign(tall+.001):tall;
        float up_=(e.y-edge+.015)/tall;
        if(abs(e.x)<1.55&&up_>0.&&up_<1.){
            vec4 hair=textureLod(eye_lash,vec2((e.x+1.6)/3.2,1.-up_),.3);
            face=mix(face,hair.rgb*(.75+.5*clamp(.5+.4*e.x,0.,1.))*flicker,hair.a);
        }
        // The rim of his glass
        // A monocle: a turned rim of brass with a milled edge, its shade on the cheek, a light that lies on the lens.
        vec2 m=e*vec2(.80,.92);
        float far=length(m);
        float ring=far-1.28;
        float turn=atan(m.y,m.x);
        face*=1.-.45*smoothstep(.26,.0,abs(ring-.10+.05*m.y))*step(0.,ring);
        float glare=smoothstep(.34,.0,abs(dot(m,normalize(vec2(.75,-.66)))-.30))*smoothstep(1.25,.8,far);
        face+=vec3(.72,.86,.92)*(.055*glare+.16*smoothstep(.10,.0,abs(far-1.14))*smoothstep(.2,1.,sin(turn*1.-2.2)))*step(ring,0.);
        float round_=clamp(ring/.105,-1.,1.);
        vec3 n_=normalize(vec3(cos(turn)*round_,sin(turn)*round_,sqrt(max(.02,1.-round_*round_))));
        float key=max(0.,dot(n_,normalize(vec3(.72,.42,.55))));
        float win=max(0.,dot(n_,normalize(vec3(-.55,.70,.45))));
        vec3 brass=vec3(.30,.16,.05)+vec3(1.,.66,.25)*key*.75+vec3(.30,.34,.32)*win*.5+vec3(1.,.90,.62)*pow(key,24.)*.9;
        brass*=1.-.22*step(.55,abs(round_))*step(.5,fract(turn*23.));
        face=mix(face,brass*flicker,smoothstep(.108,.100,abs(ring)));
        float in_=smoothstep(2.05,1.45,length(e*vec2(.72,.80)))*eye;
        col=mix(col,face*(1.-.25*night),in_*.96);
        a=max(a,in_*smoothstep(-.05,.08,h)*.97);
    }
    // Where water and glass meet: a bright lip, and the sea seen through the thick of it.
    a=max(a,smoothstep(.05,.0,abs(h))*.55);
    col=mix(col,vec3(.62,.96,.88)*(1.-.45*night),smoothstep(.055,.012,abs(h)));
    col=mix(col,vec3(1.),smoothstep(.010,.003,abs(h-.018))*.8);
    // Long lights that lie on the glass
    float broken=smoothstep(.28,.62,fract(side*.62+.13+.02*sin(clock*.4)))*smoothstep(1.,.86,fract(side*.62+.13+.02*sin(clock*.4)));
    float lights=smoothstep(.014,.006,abs(h-.105))*broken+.6*smoothstep(.007,.003,abs(h-.135))*smoothstep(.45,.75,fract(side*.9+.4))*smoothstep(1.,.85,fract(side*.9+.4));
    col+=vec3(1.,.97,.88)*lights*mix(.75,.38,eye);
    a=max(a,lights*.7);
    // The sides of the bottle
    float edge=smoothstep(.90,1.0,abs(at.x));
    float strip=edge*.30*smoothstep(1.,.2,h+1.)+smoothstep(.012,.005,abs(abs(at.x)-.955))*smoothstep(-.9,-.5,at.y)*smoothstep(.5,.1,at.y)*.50;
    col=mix(mix(vec3(.66,.95,.88)*(1.-.4*night),vec3(1.),.4),col,step(strip,a));
    a=max(a,strip);
    // Cracks run out from where he was hit, and from two more places before it goes.
    if(crack>0.){
        float grow=min(1.,crack*1.15);
        vec3 k=blow(q-vec2(.05,.34),grow*1.15);
        if(crack>.55){
            vec3 two=blow((q-vec2(-.34,-.25)).yx,smoothstep(.55,1.1,crack)*.85);
            if(two.x>k.x)k=two;
        }
        if(crack>1.){
            vec3 two=blow((q-vec2(.36,-.62))*vec2(-1.,1.),smoothstep(1.,1.5,crack)*.9);
            if(two.x>k.x)k=two;
        }
        // One lip of a crack is bright, the other dark; here and there it takes the light of the window.
        float glint=pow(max(0.,sin(q.x*23.+q.y*31.+clock*.9+roll*9.)),14.);
        vec3 tone=mix(vec3(.10,.22,.24),vec3(.84,.97,.95),step(0.,k.y))+vec3(1.,.96,.86)*glint*.8;
        float line=k.x*mix(.55,.95,step(0.,k.y));
        float splinter=(.05+.16*max(0.,crack-1.))*k.z*smoothstep(.9,.2,length(q-vec2(.05,.34)))*grow;
        col=mix(col,mix(tone,vec3(.86,1.,.97),step(k.x,.01)),max(line,splinter*.8));
        a=max(a,max(line,splinter));
        // The mark of the blow itself: crushed glass
        float hit=smoothstep(.040,.008,length(q-vec2(.05,.34))+.016*dice(floor(q*190.)));
        col=mix(col,vec3(.93,1.,.98),hit*.85);
        a=max(a,hit*.85);
    }
    col=mix(col,vec3(1.,.97,.88),flash);
    a=max(a,flash*.95)*(1.-gone*(1.-flash));
    ALBEDO=col;
    ALPHA=clamp(a,0.,1.);
}
