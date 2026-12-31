shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// The hull laid flat along the sun. The stencil keeps overlapping sails from darkening twice.
stencil_mode read,write,compare_not_equal,1;
uniform float night=0.;
uniform float storm=0.;
uniform float clock=0.;
void vertex(){
    vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float h=max(p.y,0.);
    p.xz+=vec2(.74,-.34)*h;
    // Water bends the edge of a long shadow a little.
    p.x+=.05*sin(p.z*2.3+clock*1.7)*min(h,1.);
    p.y=.021;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
    ALBEDO=vec3(.010,.055,.120);
    ALPHA=.40*(1.-.62*storm)*(1.-.55*night);
}
