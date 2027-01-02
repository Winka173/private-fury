shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_always,shadows_disabled;
// Ice of every kind: plates, bergs, spires, shards, the crust round a frozen hull. Meshes: fury/frost.gd.
// COLOR r: snow, g: height in the ice 0..1, b: bright edge, a: 1 solid; below it the part under water (g 1) or the shadow on the water (g 0).
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float storm=0.;
uniform float bolt=0.;
varying vec3 wp;
varying vec3 lp;
void vertex(){
    lp=VERTEX;
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    if(COLOR.a<.99){
        // What lies under the water, and the shade beside it.
        float wave=texture(grain,wp.xz*.21+vec2(clock*.02,-clock*.015)).a-.5;
        float net=texture(grain,wp.zx*.17+vec2(-clock*.010,clock*.008)).r;
        vec3 belly=vec3(.16,.66,.76)+vec3(.35,.34,.26)*smoothstep(.5,.9,COLOR.a)+.16*net;
        vec3 under=mix(vec3(.01,.07,.14),belly,COLOR.g);
        float a=clamp(COLOR.a*1.25+wave*.7*COLOR.a*(1.-COLOR.a)*3.,0.,1.)*mix(.55,.82,COLOR.g);
        under=mix(under,under*vec3(.26,.38,.60)+vec3(.0,.02,.05),night);
        ALBEDO=under*(1.-.35*storm);
        ALPHA=a;
    }else{
        vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
        vec3 eye=INV_VIEW_MATRIX[2].xyz;
        if(dot(n,eye)<0.)n=-n;
        vec3 sun=normalize(vec3(-.74,1.,.34));
        float lam=max(0.,dot(n,sun));
        float facing=max(0.,dot(n,eye));
        float rim=pow(1.-facing,2.6);
        // Two layers of flaws that shift against each other when the piece turns: there is depth behind the face.
        vec3 deep_at=lp-transpose(mat3(MODEL_MATRIX))*eye*.35;
        float vein=abs(texture(grain,deep_at.xz*.33+deep_at.y*.41).a-.5);
        float cloud=texture(grain,deep_at.xy*.45+deep_at.z*.37+.3).g;
        vec3 col=mix(vec3(.05,.43,.60),vec3(.50,.86,.95),smoothstep(-.05,.95,COLOR.g+.22*(cloud-.5)));
        col*=.66+.50*lam;
        col+=vec3(.55,.85,.90)*(1.-smoothstep(.006,.030,vein))*.38;
        col=mix(col,vec3(.72,.96,1.),.40*rim);
        // Light that has gone through the ice comes out on the far side.
        col+=vec3(.10,.42,.46)*(1.-lam)*(.25+.45*COLOR.g);
        col=mix(col,vec3(.93,1.,1.),COLOR.b*(.62+.38*lam));
        // Snow lies where it can.
        float drift=texture(grain,wp.xz*.0+lp.xz*.9+.17).a*.6+texture(grain,lp.xz*2.3).g*.4;
        float snow=smoothstep(.42,.56,COLOR.r*.72+.55*(drift-.38))*smoothstep(.35,.62,n.y);
        vec3 white=mix(vec3(.66,.80,.94),vec3(1.,1.,1.),clamp(lam*.95+.30*(drift-.5),0.,1.));
        col=mix(col,white,snow);
        // The water licks the foot: dark and wet, with a thread of foam.
        float tide=.055+.025*sin(clock*1.5+wp.x*2.+wp.z*1.7);
        col=mix(col,col*vec3(.45,.74,.80),1.-smoothstep(tide,tide+.08,wp.y));
        col=mix(col,vec3(.95,1.,1.),(1.-smoothstep(tide-.01,tide+.025,wp.y))*.75);
        float gloss=pow(max(0.,dot(n,normalize(sun+eye))),40.);
        col+=vec3(1.)*gloss*.75*(1.-snow);
        // Single grains flash as the light turns.
        vec3 cell=floor(lp*19.);
        float id=fract(sin(dot(cell,vec3(12.99,78.23,37.7)))*4375.85);
        col+=vec3(.8,.95,1.)*step(.986,id)*pow(.5+.5*sin(clock*2.1+id*9000.),9.)*.8;
        col=mix(col,col*vec3(.66,.72,.86),storm);
        col*=mix(vec3(1.),vec3(1.10,.86,.74),amber);
        vec3 dusk=col*vec3(.27,.40,.62)+vec3(.01,.04,.08)+vec3(.10,.26,.34)*(rim*.7+COLOR.b*.35);
        col=mix(col,dusk,night);
        col+=vec3(.34,.49,.71)*bolt*(.3+.5*lam);
        ALBEDO=col;
        ALPHA=1.;
    }
}
