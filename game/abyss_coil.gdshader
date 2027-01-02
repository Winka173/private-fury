shader_type spatial;
render_mode unshaded,cull_disabled;
// A turn of the Leviathan's back above the water, built by tools/kings_bits.py. Alpha: 255 hide, 120 fin, 60 belly, 20 a spot of light.
// The sea runs off it in sheets while it is up.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float night=0.;
uniform float amber=0.;
uniform float clock=0.;
varying vec3 world;
varying vec3 own;
varying vec3 tone;
void vertex(){
    own=VERTEX;
    tone=COLOR.rgb;
    float fin=step(.30,COLOR.a)*step(COLOR.a,.60);
    VERTEX.z+=fin*.10*sin(clock*4.+VERTEX.x*3.)*max(0.,VERTEX.y);
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    if(world.y<-.06)discard;
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    vec3 sun=normalize(vec3(-.74,1.,.34));
    float lam=max(0.,dot(n,sun));
    float rim=pow(1.-max(0.,dot(n,eye)),2.4);
    float gloss=pow(max(0.,dot(n,normalize(sun+eye))),22.);
    vec3 col=tone*(vec3(.62,.60,.74)+vec3(.62,.56,.50)*lam)+vec3(.52,.34,.86)*rim*.40+vec3(.85,.90,1.)*gloss*.35;
    float fin=step(.30,COLOR.a)*step(COLOR.a,.60);
    col+=fin*tone*.35;
    // Water that runs down the flanks and drips from the fins
    float run=texture(grain,vec2(own.x*.55+own.z*.3,own.y*.16+clock*.55)).a*.6+texture(grain,vec2(own.x*1.3,own.y*.30+clock*.9)).a*.4;
    float sheet=smoothstep(.56,.74,run)*(1.-.5*fin);
    col=mix(col,vec3(.70,.74,.98),sheet*.62);
    col=mix(vec3(.72,.66,.96),col,smoothstep(.02,.34,world.y+.14*(run-.5)));
    vec3 dusk=col*(1.-.34*night);
    ALBEDO=mix(dusk,tone*1.05,step(COLOR.a,.12));
}
