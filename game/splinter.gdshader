shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// A piece of the broken bottle: almost nothing of the sheet, a bright broken edge, and a flash when it turns to the light.
uniform float clock;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 eye=normalize(INV_VIEW_MATRIX[2].xyz);
    if(dot(n,eye)<0.)n=-n;
    float flash=pow(max(0.,dot(n,normalize(normalize(vec3(.62,.70,.35))+eye))),30.);
    float cool=pow(max(0.,dot(n,normalize(normalize(vec3(-.6,.8,.1))+eye))),12.);
    float rim=pow(1.-max(0.,dot(n,eye)),2.);
    ALBEDO=COLOR.rgb*(.80+.30*n.y)+vec3(1.,.90,.66)*flash*1.3+vec3(.55,.80,.90)*cool*.35;
    ALPHA=clamp(COLOR.a*(.55+.45*rim)+flash*.85+cool*.25*COLOR.a,0.,1.);
}
