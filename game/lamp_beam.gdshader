shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
// The beam of the lamp on the rock, and the light it drags over the water. UV.x along, UV.y across. COLOR.r 1 for the part that lies on the sea.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock;
uniform float power=1.;
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    float along=UV.x;
    float side=abs(UV.y);
    float core=pow(1.-side,1.3);
    float dust=.75+.5*texture(grain,world*.11+clock*vec2(.02,-.03)).a;
    float a=core*pow(1.-along,1.25)*dust;
    if(COLOR.r>.5)a=core*smoothstep(.06,.22,along)*(1.-smoothstep(.55,1.,along))*(.35+1.2*texture(grain,world*.19+clock*.012).r+.5*texture(grain,world*.3).g);
    ALBEDO=vec3(1.,.86,.52)*a*power*(COLOR.r>.5?.34:.55);
}
