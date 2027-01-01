shader_type spatial;
render_mode unshaded,cull_disabled;
// A flag on its staff. The hoist stays put, the fly runs free. Pictures: tools/trim.py.
uniform sampler2D sheet:source_color,filter_linear_mipmap,repeat_disable;
uniform vec2 cell;
uniform float clock;
uniform float night;
varying vec3 at;
varying float fold;
void vertex(){
    float u=UV.x;
    float loose=smoothstep(0.,.45,u);
    float run=u*7.6-clock*6.2+UV.y*.9;
    VERTEX.z+=loose*(.145*sin(run)+.04*sin(run*2.1+1.3));
    VERTEX.x-=.10*u*u;
    VERTEX.y-=u*u*(.13+.05*sin(clock*2.3))+loose*.035*sin(run+1.1);
    fold=loose*cos(run);
    at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec2 uv=clamp(UV,vec2(.006,.01),vec2(.994,.99));
    vec4 ink=texture(sheet,(cell+uv)*vec2(.25,.5));
    if(ink.a<.5)discard;
    // One flat tone a fold, like the faceted canvas of the sails.
    vec3 n=normalize(cross(dFdx(at),dFdy(at)));
    if(dot(n,INV_VIEW_MATRIX[2].xyz)<0.)n=-n;
    float lam=max(0.,dot(n,normalize(vec3(-.74,1.,.34))));
    vec3 col=ink.rgb*(.80+.34*lam+.13*fold);
    col=mix(col,col*vec3(.46,.52,.72)+col*vec3(.26,.16,.05)+vec3(.012,.022,.05),night);
    ALBEDO=col;
}
