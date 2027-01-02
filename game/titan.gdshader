shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://rime.gdshaderinc"
// Hide, fin, horn, ice, fire and metal of the sea beasts. Alpha = (stuff*4+part)*6, see tools/sculpt.py.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform bool lite=false;        // guard shark: one mesh, sways by itself
uniform vec3 seam=vec3(1.,.35,.12);  // light that shows in wounds
uniform vec3 aura=vec3(.26,.52,.56); // rim colour
uniform vec3 broken=vec3(0.);
uniform float clock;
uniform float night;
uniform float bolt;
uniform float charge;
uniform float fadeout;
uniform float flash;
uniform float frost;
uniform float rage;
varying vec3 world;
varying vec3 own;
varying float stuff;
varying float part;
void vertex(){
    vec3 p=VERTEX;
    own=p;
    float id=floor(COLOR.a*42.5+.5);
    stuff=floor(id*.25+.01);
    part=id-stuff*4.;
    if(stuff==1.)p+=vec3(0.,.07,.06)*sin(clock*3.1+p.x*2.3+vec3(0.,p.z*2.1,p.y*3.))*smoothstep(.2,1.4,length(p.yz));
    if(lite){
        p.z+=smoothstep(1.4,-4.,p.x)*.62*sin(clock*5.2+p.x*.9);
    }
    VERTEX=p;
    world=(MODEL_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
    if(PROJECTION_MATRIX[3][3]>.5)eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec4 rough=texture(grain,own.zy*vec2(.42,.55)+own.x*vec2(.31,.17));
    float hurt=part<.5?0.:(part<1.5?broken.x:(part<2.5?broken.y:broken.z));
    float crumble=rough.r*.6+rough.a*.4;
    float edge=0.;
    if(hurt>.001 && stuff>.5){
        // Horn, ice, fin and feather break off. Hide stays and shows the wound.
        float left=crumble+.35-hurt*1.4;
        if(left<0.)discard;
        edge=1.-smoothstep(0.,.10,left);
    }
    vec3 sun=normalize(vec3(-.74,1.,.34));
    float lam=max(0.,dot(n,sun));
    float rim=pow(1.-max(0.,dot(n,eye)),2.4);
    float gloss=pow(max(0.,dot(n,normalize(sun+eye))),28.);
    vec3 col=COLOR.rgb;
    vec3 lit=mix(vec3(.44,.52,.68),vec3(.62,.68,.78),n.y*.5+.5)+vec3(.64,.57,.44)*lam;
    float light=0.;
    if(stuff<.5){
        col*=lit*(.90+.24*rough.r);
        float net=texture(grain,world.xz*.16+vec2(clock*.02,clock*.03)).r;
        col+=aura*net*(1.-smoothstep(0.,1.8,world.y))*.40;
        col+=aura*rim*.60+vec3(.75,.95,1.)*gloss*.38;
        float crack=smoothstep(.07,.0,abs(rough.g-.5))*hurt;
        col=mix(col,col*.42,hurt*.75*smoothstep(.35,.65,rough.a));
        col+=seam*crack*(1.1+.4*sin(clock*5.+own.x*3.));
    }else if(stuff<1.5){
        col*=lit*.92;
        col+=col*.55*pow(max(0.,dot(-eye,sun)*.5+.5),2.)+aura*rim*.35;
    }else if(stuff<2.5){
        col=col*lit+vec3(1.,.95,.82)*(gloss*.55+rim*.18);
    }else if(stuff<3.5){
        light=1.;
        col*=1.02+.45*charge;
        col=mix(col,vec3(1.,.30,.12)*max(.55,dot(col,vec3(.4))),rage*.55);
    }else if(stuff<4.5){
        light=1.;
        float beat=.5+.5*sin(clock*(3.+4.*charge)+own.x*2.);
        vec3 heart=mix(col*.80,mix(col,vec3(1.,.96,.80),.75),smoothstep(.42,.70,rough.r*.7+.3*beat));
        col=heart*(1.+.5*charge+.2*rage)+aura*rim*.4;
        // A broken core is a dead ember behind its ribs
        col=mix(col,vec3(.16,.05,.10)+seam*.5*smoothstep(.06,.0,abs(rough.g-.5)),hurt);
    }else if(stuff<5.5){
        col=col*lit*.86+seam*charge*.55;
        light=charge*.6;
    }else if(stuff<6.5){
        // Fire runs outward through every feather.
        light=.78;
        float run=.5+.32*sin(own.x*2.6+abs(own.z)*1.1+clock*4.2)+.36*(texture(grain,vec2(own.x*.13+clock*.16,own.z*.17)).a-.5);
        vec3 hot=mix(col*vec3(.98,.80,.74),col*vec3(1.22,1.22,1.05)+vec3(.09,.04,0.),smoothstep(.25,.85,run));
        col=hot*(.74+.26*lam+.18*n.y)+vec3(1.,.45,.10)*(.16*rim+.40*charge*smoothstep(.45,.70,run));
    }else if(stuff<7.5){
        // Ice: bright edge, deep inside, a sharp glint
        float deep=max(0.,dot(n,eye));
        col=mix(col*1.05+vec3(.06,.10,.12),col*vec3(.46,.76,.92),deep*.62)*(lit*.62+.38);
        col+=vec3(.85,.97,1.)*(gloss*1.1+rim*.50)+vec3(.25,.75,1.)*charge*.30;
        light=.30;
    }else{
        col=col*(lit*.88)+col*vec3(1.1,.95,.7)*(gloss*1.1+.30*rim);
    }
    // Where the sea closes round it
    if(world.y<-.10)discard;
    col=mix(col,mix(vec3(.93,1.,1.),vec3(.05,.33,.42)*(.5+aura),smoothstep(.02,.26,world.y+.10*(rough.b-.5))),(1.-smoothstep(.06,.46,world.y))*.66);
    vec3 dusk=col*vec3(.60,.68,.92)+vec3(.02,.04,.08)+aura*rim*.85;
    col=mix(col,mix(dusk,col*1.1,light),night);
    col+=vec3(.55,.75,.95)*bolt*(.25+.4*lam);
    col+=vec3(1.,.55,.32)*flash*(.35+.8*rim);
    col+=seam*edge*1.5;
    col=rime(col,n,eye,own,world.y,frost,clock)*mix(1.,mix(1.,.55,night),step(.002,frost));
    col=mix(col,vec3(.02,.18,.24),.45*fadeout);
    ALBEDO=col;
}
