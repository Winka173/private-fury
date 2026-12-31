shader_type spatial;
render_mode unshaded,cull_disabled;
// Flesh, hair, metal and water of the sea god. Alpha names the stuff, see tools/seagod.py.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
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
void vertex(){
    own=VERTEX;
    stuff=COLOR.a*255.;
    vec3 p=VERTEX;
    if(stuff>30. && stuff<50.){
        float loose=smoothstep(3.6,1.2,p.y)+.35;
        p.x+=loose*.10*sin(clock*1.9+p.y*2.6+p.z*1.4);
        p.z+=loose*.12*sin(clock*1.5+p.y*2.1);
    }else if(stuff>190.){
        p.x+=.13*sin(clock*2.3+p.z*1.7+p.y);
        p.y+=.10*sin(clock*2.9+p.z*2.3)*smoothstep(-.5,2.,p.y);
    }else if(stuff<30.){
        // Breath in the chest only
        float chest=exp(-2.*(p.y-2.1)*(p.y-2.1));
        p.x+=chest*.05*sin(clock*1.7)*step(.2,p.x);
    }
    VERTEX=p;
    world=(MODEL_MATRIX*vec4(p,1.)).xyz;
}
void fragment(){
    if(world.y<-.06)discard;
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec3 sun=normalize(vec3(-.74,1.,.34));
    float lam=max(0.,dot(n,sun));
    float rim=pow(1.-max(0.,dot(n,eye)),2.4);
    float gloss=pow(max(0.,dot(n,normalize(sun+eye))),28.);
    vec3 col=COLOR.rgb;
    vec3 lit=mix(vec3(.46,.55,.70),vec3(.62,.68,.78),n.y*.5+.5)+vec3(.62,.56,.44)*lam;
    float light=0.;
    if(stuff>190.){
        // Water climbs the wall in long threads and breaks white along the lip.
        float f=texture(grain,vec2(own.z*.52+own.x*.2,own.y*.13-clock*.20)).a;
        float g=texture(grain,vec2(own.z*.9,own.y*.22-clock*.34)).g;
        col=mix(col,vec3(.75,.98,1.),smoothstep(.55,.72,f*.6+g*.4)*(.20+.55*smoothstep(1.2,3.6,own.y)));
        col*=.50+.52*lam+.35*rim+.25*gloss;
    }else if(stuff>150. || (stuff>90. && stuff<110.)){
        light=1.;
        col*=1.05+.25*sin(clock*3.+own.y*3.)+.7*charge+.3*rage;
        if(stuff<110.)col=mix(col,vec3(1.,.42,.20),rage);
    }else if(stuff>110.){
        col=col*(lit*.86)+col*vec3(1.1,.95,.7)*(gloss*.9+.30*rim)+vec3(.10,.17,.20)*rim;
    }else if(stuff>30.){
        col*=lit*1.02;
        col+=vec3(.05,.12,.13)*rim;
    }else{
        // Wet skin with faint scales and the net of light from the sea below
        float scale=texture(grain,own.zy*vec2(.55,.75)+own.x*.21).r;
        float net=texture(grain,world.xz*.16+vec2(clock*.02,clock*.03)).r;
        col*=lit*(.94+.16*scale);
        col+=vec3(.12,.34,.32)*net*(1.-smoothstep(0.,2.6,world.y))*.8;
        col+=vec3(.26,.52,.56)*rim*.55+vec3(.75,.95,1.)*gloss*.35;
    }
    col=mix(col,mix(vec3(.93,1.,1.),vec3(.05,.33,.42),smoothstep(.02,.30,world.y)),(1.-smoothstep(.10,.62,world.y))*(stuff>190.?.35:.72));
    vec3 dusk=col*vec3(.42,.50,.72)+vec3(.015,.035,.075)+vec3(.10,.24,.30)*rim;
    col=mix(col,mix(dusk,col*1.1,light),night);
    col+=vec3(.55,.75,.95)*bolt*(.25+.4*lam);
    col+=vec3(1.,.45,.20)*flash*.55;
    col=mix(col,vec3(.55,.90,1.),frost);
    col=mix(col,vec3(.02,.21,.26),.45*fadeout);
    ALBEDO=col;
}
