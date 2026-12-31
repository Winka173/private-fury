shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
uniform float power;
void fragment(){
    float along=UV.x;
    ALBEDO=vec3(1.,.86,.52)*power*.42*pow(1.-along,1.5)*pow(1.-abs(UV.y),1.4);
}
