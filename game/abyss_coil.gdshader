shader_type spatial;
render_mode unshaded,cull_disabled;
// A turn of the Leviathan's back above the water: the coil mesh in the colours of the beast.
uniform float night=0.;
uniform float amber=0.;
varying vec3 world;
varying vec3 own;
void vertex(){own=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    if(world.y<-.06)discard;
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    float lam=max(0.,dot(n,normalize(vec3(-.74,1.,.34))));
    float rim=pow(1.-max(0.,dot(n,eye)),2.4);
    // The crest is painted magenta in the mesh.
    bool crest=COLOR.r>.14 && COLOR.b>.14 && COLOR.g<.04*(COLOR.r+COLOR.b);
    // Gold bands run across the back, as they do on the body.
    float along=atan(own.y+.5,own.x);
    float band=step(.80,fract(along*3.2));
    vec3 col=crest?vec3(.86,.80,.96):mix(vec3(.34,.20,.66),vec3(.62,.46,.20),band*.8);
    col*=vec3(.60,.60,.74)+vec3(.62,.56,.50)*lam;
    col+=vec3(.52,.34,.86)*rim*.45;
    col=mix(vec3(.55,.45,.85),col,smoothstep(.0,.28,world.y));
    ALBEDO=col*(1.-.34*night);
}
