shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// Star pieces, rays and the Mother Star: the colour is all light. tools/foes_sky.py paints them in greys.
uniform vec3 tone=vec3(1.,.9,.6);
uniform float heat=0.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    float face=abs(dot(n,normalize(vec3(-.5,1.,.4))));
    vec3 col=mix(tone*(.62+.5*face),vec3(1.),smoothstep(.80,1.,COLOR.r)*(.30+.55*face));
    ALBEDO=mix(col,vec3(1.,.98,.9),heat)*(1.+.9*heat);
}
