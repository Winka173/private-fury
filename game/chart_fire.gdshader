shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
// The chart burns from its edges. One flat sheet with a round hole: outside is ash, its rim is alight. fury/chart.gd feeds it.
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform vec2 middle;
uniform float radius=30.;
uniform float clock;
uniform float show=0.;
varying vec2 at;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 q=at-middle;
    float a=atan(q.y,q.x);
    vec4 n=texture(grain,at*.085);
    vec4 m=texture(grain,at*.24+vec2(0.,clock*.05));
    float d=length(q)-radius+1.9*(n.g-.5)+.9*(m.a-.5)+.18*sin(a*9.+clock*1.3);
    // In front of the fire the paper browns.
    float brown=smoothstep(-2.6,-.1,d);
    vec3 col=mix(vec3(.40,.22,.10),vec3(.10,.050,.035),smoothstep(-.9,.1,d));
    float ash=smoothstep(.15,.9,d);
    float crack=smoothstep(.055,.0,abs(m.g-.5))*smoothstep(4.6,.6,d);
    col=mix(col,vec3(.062,.046,.050)+.05*n.a,ash);
    float flick=.72+.28*sin(clock*7.+a*23.+n.g*9.);
    col+=vec3(1.,.40,.08)*(exp(-abs(d-.12)*5.5)*1.35*flick+crack*.9*(.5+.5*sin(clock*2.+n.r*20.)));
    col=mix(col,vec3(1.,.90,.52),exp(-abs(d-.10)*17.)*flick);
    ALBEDO=col;
    ALPHA=max(brown*.72,smoothstep(-.35,.05,d)*.97)*show;
}
