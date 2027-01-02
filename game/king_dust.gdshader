shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,shadows_disabled;
// A round puff without an edge: thick where you look through its middle. Its scale says how old it is.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform vec3 tint=vec3(1.);
uniform float fine=.16;
uniform float thick=.85;
varying vec3 at;
varying vec3 world;
void vertex(){at=VERTEX;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    vec3 n=normalize(mat3(MODEL_MATRIX)*at);
    float deep=max(0.,dot(n,eye));
    float cloud=texture(grain,world.xz*fine+world.yy*fine*.3).a;
    float big=length(MODEL_MATRIX[0].xyz);
    ALBEDO=COLOR.rgb*tint*(.62+.42*max(0.,dot(n,normalize(vec3(-.74,1.,.34)))));
    ALPHA=pow(deep,1.6)*smoothstep(.30,.62,cloud+.25*deep)*thick*(1.-smoothstep(.55,1.6,big));
}
