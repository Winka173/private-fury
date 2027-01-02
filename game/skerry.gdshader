shader_type spatial;
render_mode unshaded,cull_disabled;
// A rock in the open sea. Light is laid on its faces when it is cut (fury/surf.gd); here it gets its wet foot and the hour of the day.
uniform float clock;
uniform float night;
uniform float amber=0.;
// A loose stone in flight: its own tone and grain, the light worked out face by face.
uniform vec3 tone=vec3(1.);
uniform bool loose=false;
varying vec3 wp;
varying vec3 home;
void vertex(){home=VERTEX;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 col=COLOR.rgb;
    float level=.10+.05*sin(clock*1.5+wp.x*2.+wp.z);
    if(loose){
        vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
        if(dot(n,INV_VIEW_MATRIX[2].xyz)<0.)n=-n;
        vec3 q=home*19.;
        float fleck=fract(sin(dot(floor(q),vec3(12.9,78.2,37.7)))*43758.5);
        float band=smoothstep(.012,.022,abs(home.x*.6+home.z*.35+.03*sin(home.z*17.)-.06));
        col=tone*(.50+.75*max(0.,dot(n,normalize(vec3(.52,.78,-.20)))))*(.88+.20*fleck);
        col=mix(vec3(.78,.80,.80),col,band);
    }else col*=mix(vec3(.46,.58,.62),vec3(1.),smoothstep(level,level+.16,wp.y));
    col*=mix(vec3(1.),vec3(1.12,.82,.64),amber);
    col=mix(col,col*vec3(.27,.36,.58)+vec3(.012,.026,.060),night);
    ALBEDO=col;
}
