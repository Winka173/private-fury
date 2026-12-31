shader_type spatial;
render_mode unshaded,cull_disabled;
// A shape in the haze: darker at the crown, lost in mist near the water.
uniform vec4 tone:source_color=vec4(.05,.1,.15,1.);
varying float high;
varying vec3 at;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;high=at.y;}
void fragment(){
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    ALBEDO=tone.rgb*(1.+.38*clamp(n.x*.7+n.y*.5,-.5,1.));
    ALPHA=.90*smoothstep(-.6,2.6,high);
}
