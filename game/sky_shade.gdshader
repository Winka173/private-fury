shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// The shade of a fallen ruler: his shape cut out of the night, lit along the edge in the colour of his star piece.
uniform vec3 tone=vec3(.6,.4,1.);
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
varying vec3 world;
varying vec3 own;
void vertex(){
    own=VERTEX;
    VERTEX.y+=.10*sin(clock*5.+VERTEX.x*1.7);
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    if(world.y<-.10)discard;
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
    if(PROJECTION_MATRIX[3][3]>.5)eye=normalize(INV_VIEW_MATRIX[2].xyz);
    float rim=pow(1.-abs(dot(n,eye)),1.6);
    vec4 rough=texture(grain,own.xz*.11+vec2(clock*.25,own.y*.1));
    // It frays away to the stern like smoke.
    if(rough.a*.7+rough.r*.3+.30+own.x*.085<.42)discard;
    vec3 col=mix(vec3(.055,.030,.13),tone*.55,rim*.55+.16*max(0.,n.y))+tone*pow(rim,3.)*.9;
    vec2 cell=world.xz*3.+own.y;
    float seed=fract(sin(dot(floor(cell),vec2(3.17,57.3)))*413.7);
    col+=vec3(1.,.95,.85)*step(.88,seed)*exp(-pow(length(fract(cell)-.5),2.)*60.);
    ALBEDO=col;
}
