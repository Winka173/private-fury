shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://rime.gdshaderinc"
// The beasts of rigged.gd: flat faces in the light of the ships (paint.gdshader). Alpha = (stuff*4+part)*6, see
// tools/sculpt.py. UV holds the place at rest, so wounds stay where they are when the skin moves.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform vec3 seam=vec3(1.,.35,.12);
uniform vec3 aura=vec3(.36,.62,.80);
uniform vec3 broken=vec3(0.);
uniform float clock;
uniform float night;
uniform float bolt;
uniform float charge;
uniform float fadeout;
uniform float flash;
uniform float frost;
uniform float rage;
uniform float ink; // 1: still a drawing on the chart (fury/chart.gd presses it flat as well)
uniform float own; // how much of the colour is light of its own
// The small ones of fury/foes.gd have no bones. x size of the beat, y where in it, z a lift of its own, w who:
// 1 a ray, 2 an eel (the whole body runs in waves), 3 a shoal (every fish by itself), 4 a body with a tail, 5 the siren: 1 her playing arm, 2 what sways from the hip, 3 her fluke.
uniform vec4 flap=vec4(0.);
// Parts on a hinge: x and y of the hinge, how far part 1 swings up, how far part 2 swings down. Part 3 bobs.
uniform vec4 limb=vec4(0.);
varying vec3 world;
varying flat float stuff;
varying flat float part;
#ifdef COLLECTOR
varying vec3 place;
#endif
void vertex(){
#ifdef COLLECTOR
    place=VERTEX;
#endif
    float id=floor(COLOR.a*42.5+.5);
    stuff=floor(id*.25+.01);
    part=id-stuff*4.;
    if(flap.w>.5){
        float wing=abs(VERTEX.z)/3.1;
        float whip=max(0.,-1.-VERTEX.x);
        VERTEX.y+=wing*wing*(flap.x*1.5*sin(flap.y-wing*1.5+VERTEX.x*.45)+flap.z*1.7);
        VERTEX.z*=1.-.16*wing*abs(flap.z);
        VERTEX.z+=whip*whip*.085*sin(flap.y*.8-whip*1.1);
        // The lids of the owl: limb.xy is the way off the eye, limb.z how far.
        if(flap.w<1.5 && part>.5 && part<1.5)VERTEX.xy+=limb.xy*limb.z;
    }
    if(flap.w>4.5){
        vec2 hip=vec2(-.64,.84);
        if(part>.5&&part<1.5){
            vec2 arm=VERTEX.xz-limb.xy;
            VERTEX.xz=limb.xy+vec2(arm.x*cos(limb.z)-arm.y*sin(limb.z),arm.x*sin(limb.z)+arm.y*cos(limb.z));
        }
        if(part>.5&&part<2.5){
            float tall=VERTEX.y-hip.y;
            if(stuff>.5&&stuff<1.5){
                // Hair runs in slow waves and rises while she sings.
                float d=max(0.,2.35-VERTEX.y);
                VERTEX.z+=.13*d*sin(flap.y*1.1-d*2.6)+VERTEX.z*.30*d*flap.z;
                VERTEX.x-=.05*d*(1.+sin(flap.y*.9-d*2.1))+.34*d*flap.z;
                VERTEX.y+=.26*d*d*flap.z;
            }
            // One breath: the chest fills, then she leans over the strings.
            float chest=exp(-pow((VERTEX.y-1.45)*3.2,2.));
            VERTEX.x+=.030*chest*sin(flap.y*.9);
            float lean=-.085*sin(flap.y*.45)+.20*flap.z;
            VERTEX.xy=hip+vec2((VERTEX.x-hip.x)*cos(lean)-tall*sin(lean),(VERTEX.x-hip.x)*sin(lean)+tall*cos(lean));
            VERTEX.z+=tall*.10*sin(flap.y*.45+1.);
        }else{
            // The tail lifts from the lip of the shell, the fluke follows.
            float free=max(0.,VERTEX.x-1.55)*step(.5,1.-step(2.35,abs(VERTEX.z)*2.));
            if(part>2.5||stuff<.5&&VERTEX.y>.45&&COLOR.g>COLOR.r)VERTEX.y+=free*(.16*sin(flap.y*.7)+.12*flap.z)+(part>2.5?.34*max(0.,VERTEX.x-2.5)*sin(flap.y*.7-.9):0.);
        }
    }else if(flap.w>1.5){
        if(part>.5&&part<2.5){
            float turn=part<1.5?limb.z:-limb.w;
            vec2 arm=VERTEX.xy-limb.xy;
            VERTEX.xy=limb.xy+vec2(arm.x*cos(turn)-arm.y*sin(turn),arm.x*sin(turn)+arm.y*cos(turn));
        }else if(part>2.5)VERTEX.y+=.16*sin(flap.y*.9)+flap.z;
        if(flap.w<2.5){
            float free=smoothstep(5.6,2.6,VERTEX.x);
            VERTEX.y+=flap.z*sin(VERTEX.x*1.42+flap.y)*(.35+.65*free);
            VERTEX.z+=flap.x*free*sin(VERTEX.x*1.05+flap.y*.8);
        }else if(flap.w<3.5){
            vec2 cell=floor(VERTEX.xz/1.5+.5);
            vec2 mid=cell*1.5;
            float beat=flap.y+dot(cell,vec2(1.9,2.7));
            float tilt=flap.z*.75*cos(beat);
            vec2 body=vec2(VERTEX.x-mid.x,VERTEX.y-.3);
            VERTEX.xy=vec2(mid.x,.3)+vec2(body.x*cos(tilt)-body.y*sin(tilt),body.x*sin(tilt)+body.y*cos(tilt));
            VERTEX.y+=flap.z*(1.1+1.1*sin(beat))-.16*(1.-flap.z)*(1.+sin(beat));
            VERTEX.y+=abs(VERTEX.z-mid.y)*.18*sin(flap.y*3.+cell.y);
            VERTEX.z+=(flap.x*(1.-flap.z))*.3*max(0.,-body.x)*sin(flap.y*2.5+cell.x*2.);
        }else if(part<.5){
            float tail=max(0.,-.6-VERTEX.x);
            VERTEX.z+=flap.x*tail*(.35+.12*tail)*sin(flap.y-tail*.9);
            VERTEX.y+=flap.z*tail*.12;
        }
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    if(world.y<-.10)discard;
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
    if(PROJECTION_MATRIX[3][3]>.5)eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec4 rough=texture(grain,UV*vec2(3.1,4.3));
    float hurt=part<.5?0.:(part<1.5?broken.x:(part<2.5?broken.y:broken.z));
    float edge=0.;
    if(hurt>.001 && stuff>.5){
        // Fin, horn, cloth and metal break off. Hide stays and shows the wound.
        float left=rough.r*.6+rough.a*.4+.35-hurt*1.4;
        if(left<0.)discard;
        edge=1.-smoothstep(0.,.07,left);
    }
    vec3 sun=normalize(vec3(-.74,1.,.34));
    float lam=max(0.,dot(n,sun));
    float rim=pow(1.-max(0.,dot(n,eye)),2.6);
    float gloss=pow(max(0.,dot(n,normalize(sun+eye))),26.);
    vec3 col=COLOR.rgb;
    vec3 lit=mix(vec3(.70,.71,.79),vec3(.86,.855,.87),n.y*.5+.5)+vec3(.46,.415,.330)*lam+vec3(.15,.15,.16)*max(0.,dot(n,eye)); // the last term: he faces the viewer, so the front never goes dull
#ifdef COLLECTOR
    // An old man's hands over the sea: the candle of the study from the right, the cold window from the left, and never white.
    float key=max(0.,dot(n,normalize(vec3(.60,.74,.42))));
    float window=max(0.,dot(n,normalize(vec3(-.72,.62,.12))));
    lit=vec3(.36,.32,.36)+vec3(.54,.45,.33)*key+vec3(.13,.18,.24)*window;
    float facing=max(0.,dot(n,eye));
    vec4 fine=texture(grain,place.xz*.55+place.yy*vec2(.31,.17));
    if(stuff<.5){
        col=pow(col,vec3(1.35))*vec3(.96,.86,.80);
        col*=.90+.16*fine.g;
        // Veins under the skin, spots of age, blood where light goes through the edge of a finger
        float vein=1.-smoothstep(.0,.055,abs(texture(grain,place.xz*.13+place.yy*.05).r-.5));
        col=mix(col,col*vec3(.74,.80,.94),vein*.40);
        col*=1.-.22*smoothstep(.70,.80,texture(grain,place.zx*.42+.3).a);
        lit+=vec3(.20,.045,.02)*smoothstep(.0,.28,key)*(1.-smoothstep(.28,.62,key));
    }else if(stuff<1.5){
        if(dot(col,vec3(.33))>.58){
            // Lace: a net of knots, open between them
            vec2 net=vec2(atan(place.z,place.y)*9.,place.x*9.);
            float knot=sin(net.x)*sin(net.y);
            col=mix(col,col*vec3(.80,.76,.74),smoothstep(.45,.75,abs(knot)));
            col=pow(col,vec3(1.1))*vec3(1.02,.99,.94);
            lit+=.20;
        }else{
            // Velvet: dark when it faces you, a bloom of light along the turn of every fold
            col=pow(col,vec3(1.12))*(.72+.14*fine.a)+vec3(.50,.24,.58)*pow(1.-facing,1.6)*(.24+.42*key+.20*window);
        }
    }else if(stuff>5.5)col=pow(col,vec3(1.3))*vec3(.98,.92,.84);
    else if(stuff<2.5)col=col*vec3(.90,.76,.68);
#endif
    float light=0.;
    if(stuff<1.5){
        float net=texture(grain,world.xz*.16+vec2(clock*.02,clock*.03)).r;
        col*=lit;
#ifdef COLLECTOR
        col+=aura*rim*.07;
#else
        col+=aura*(net*(1.-smoothstep(0.,1.5,world.y))*.22+rim*.20)+vec3(.8,.95,1.)*gloss*.16;
#endif
        float crack=smoothstep(.06,.0,abs(rough.g-.5))*hurt;
        col=mix(col,col*.5,hurt*.7*smoothstep(.35,.65,rough.a));
        col+=seam*crack*(.9+.4*sin(clock*5.));
    }else if(stuff<2.5)col=col*lit+vec3(1.,.95,.82)*gloss*.35;
    else if(stuff<4.5){
        light=1.;
        col*=1.04+.35*charge;
        col=mix(col,vec3(1.,.30,.12)*max(.55,dot(col,vec3(.4))),rage*(stuff<3.5?.45:.2));
    }else if(stuff<5.5){
        col=col*lit+seam*charge*.16;
        light=charge*.4;
    }else col=col*(lit*.96)+col*vec3(1.1,.95,.7)*(gloss*1.0+.22*rim);
    if(stuff>5.5 && stuff<6.5 && own>0.){
        // Fire runs outward through every feather.
        float run=.5+.32*sin(UV.x*26.+abs(UV.y-.75)*12.+clock*4.2)+.36*(texture(grain,UV*1.5+vec2(clock*.16,0.)).a-.5);
        col=mix(col*vec3(.94,.86,.82),col*vec3(1.16,1.14,1.02)+vec3(.05,.02,0.),smoothstep(.25,.85,run))+vec3(1.,.45,.10)*.30*charge*smoothstep(.45,.70,run);
    }
    light=max(light,own);
    // Where the sea closes round it
    col=mix(col,mix(vec3(.93,1.,1.),vec3(.05,.33,.42)*(.5+aura),smoothstep(.02,.24,world.y+.10*(rough.b-.5))),(1.-smoothstep(.05,.36,world.y))*.62);
    if(ink>.001){
        float lum=dot(COLOR.rgb,vec3(.35,.50,.15))*(.72+.5*lam);
        float hatch=step(.55,fract((UV.x*1.7-UV.y)*9.))*smoothstep(.50,.30,lum);
        float pen=clamp(max(max(hatch,smoothstep(.22,.14,lum)),smoothstep(.07,.20,fwidth(lum))),0.,1.);
        // Coloured by hand: a thin wash of vermilion and ochre, full strength only in the eyes.
        float wash=clamp((COLOR.r-COLOR.b)*1.25-.18,0.,1.)*.62;
        if(stuff>2.5&&stuff<4.5)wash=.9;
        vec3 sheet=mix(vec3(.93,.83,.62),COLOR.rgb,wash)*(.80+.22*lam);
        col=mix(col,mix(sheet,vec3(.115,.170,.400),pen*.9),ink);
    }
    vec3 dusk=col*vec3(.62,.66,.80)+vec3(.012,.022,.045)+aura*rim*.45;
    col=mix(col,mix(dusk,col*1.1,light),night);
    col+=vec3(.55,.75,.95)*bolt*(.25+.4*lam);
    col+=vec3(1.,.55,.32)*flash*(.30+.6*rim);
    col+=seam*edge*1.2;
    col=rime(col,n,eye,vec3(UV*vec2(11.,15.),part),world.y,frost,clock)*mix(1.,mix(1.,.55,night),step(.002,frost));
    col=mix(col,vec3(.02,.18,.24),.45*fadeout);
    ALBEDO=col;
}
