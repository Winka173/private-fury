shader_type spatial;
render_mode unshaded,cull_disabled;
// Guns and unique weapons. Alpha*8: wood, iron, brass, enamel, own light, bone, ice, cloth. See tools/guns.py.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float night;
uniform float bolt;
uniform float flash;
varying vec3 at;
varying vec3 own;
varying float stuff;
void vertex(){
    own=VERTEX;
    stuff=floor(COLOR.a*255./32.+.5);
    if(stuff==7.)VERTEX+=vec3(.0,.012,.02)*sin(clock*3.4+VERTEX.x*11.+VERTEX.y*7.)*smoothstep(.05,.5,length(VERTEX.xz));
    if(stuff==4.)VERTEX+=vec3(.0,.006,.006)*sin(clock*11.+VERTEX.x*40.+VERTEX.y*30.);
    at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec3 sun=normalize(vec3(-.74,1.,.34));
    float lam=max(0.,dot(n,sun));
    float rim=pow(1.-max(0.,dot(n,eye)),2.6);
    float gloss=pow(max(0.,dot(n,normalize(sun+eye))),22.);
    vec4 g=texture(grain,own.xy*1.7+own.z*1.1);
    vec3 col=COLOR.rgb;
    vec3 lit=mix(vec3(.50,.54,.66),vec3(.74,.76,.84),n.y*.5+.5)+vec3(.56,.50,.38)*lam;
    float light=0.;
    if(stuff<.5)col*=lit*(.88+.20*sin(own.y*60.+own.x*9.+g.r*7.)*.5+.10);
    else if(stuff<1.5)col=col*lit*(.90+.25*g.r)+vec3(.55,.66,.80)*(gloss*.85+rim*.35);
    else if(stuff<2.5)col=col*lit*1.05+vec3(1.,.86,.52)*(gloss*1.0+rim*.38);
    else if(stuff<3.5)col=col*lit*1.08+(col+.25)*(gloss*.9+rim*.55);
    else if(stuff<4.5){light=1.;col*=1.10+.16*sin(clock*6.+own.x*9.+own.y*7.);}
    else if(stuff<5.5)col=col*lit*1.04;
    else if(stuff<6.5){light=.4;col=mix(col,col*vec3(.62,.86,.97),max(0.,dot(n,eye))*.5)*(lit*.6+.4)+vec3(.9,1.,1.)*(gloss+rim*.4);}
    else col*=lit;
    vec3 dusk=col*vec3(.40,.46,.66)+vec3(.016,.030,.062)+col*vec3(.30,.18,.06);
    col=mix(col,mix(dusk,col*1.08,light),night);
    col+=vec3(1.,.72,.30)*flash+vec3(.34,.49,.71)*bolt*.4;
    ALBEDO=col;
}
