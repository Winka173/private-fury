shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,blend_add,shadows_disabled;
// Column of light over the chosen stage.
#include "res://atlas_air.gdshaderinc"
uniform vec4 tint=vec4(1.,.8,.4,1.);
void vertex(){
    vec3 o=MODEL_MATRIX[3].xyz;
    VERTEX=(VIEW_MATRIX*vec4(o+vec3(VERTEX.x*2.5,(VERTEX.y+.5)*8.,0.),1.)).xyz;
    MODELVIEW_MATRIX=mat4(1.);
}
void fragment(){
    float h=1.-UV.y;
    float x=abs(UV.x-.5)*2.;
    float a=(1.-smoothstep(.1,1.,x))*pow(1.-h,1.6)*smoothstep(0.,.05,h);
    a*=.75+.25*sin(h*14.-clock*3.);
    ALBEDO=tint.rgb*a*.42*(1.-haze_at(focus));
}
