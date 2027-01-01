shader_type spatial;
render_mode unshaded,cull_disabled;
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
uniform float own; // how much of the colour is light of its own
// A ray: size of the wing beat, where in it, how far the wings are raised, 1 = on. Other beasts have bones.
uniform vec4 flap=vec4(0.);
varying vec3 world;
varying flat float stuff;
varying flat float part;
void vertex(){
    float id=floor(COLOR.a*42.5+.5);
    stuff=floor(id*.25+.01);
    part=id-stuff*4.;
    if(flap.w>.5){
        float wing=abs(VERTEX.z)/3.1;
        float whip=max(0.,-1.-VERTEX.x);
        VERTEX.y+=wing*wing*(flap.x*1.5*sin(flap.y-wing*1.5+VERTEX.x*.45)+flap.z*1.7);
        VERTEX.z*=1.-.16*wing*abs(flap.z);
        VERTEX.z+=whip*whip*.085*sin(flap.y*.8-whip*1.1);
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
    float light=0.;
    if(stuff<1.5){
        float net=texture(grain,world.xz*.16+vec2(clock*.02,clock*.03)).r;
        col*=lit;
        col+=aura*(net*(1.-smoothstep(0.,1.5,world.y))*.22+rim*.20)+vec3(.8,.95,1.)*gloss*.16;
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
    vec3 dusk=col*vec3(.62,.66,.80)+vec3(.012,.022,.045)+aura*rim*.45;
    col=mix(col,mix(dusk,col*1.1,light),night);
    col+=vec3(.55,.75,.95)*bolt*(.25+.4*lam);
    col+=vec3(1.,.55,.32)*flash*(.30+.6*rim);
    col+=seam*edge*1.2;
    col=mix(col,vec3(.55,.90,1.),frost);
    col=mix(col,vec3(.02,.18,.24),.45*fadeout);
    ALBEDO=col;
}
