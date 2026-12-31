shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
void vertex(){
    vec3 x=MODEL_MATRIX[0].xyz;
    vec3 y=normalize(cross(INV_VIEW_MATRIX[2].xyz,x)+.0001*INV_VIEW_MATRIX[1].xyz);
    vec3 world=MODEL_MATRIX[3].xyz+x*VERTEX.x+y*length(MODEL_MATRIX[1].xyz)*VERTEX.y;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
}
void fragment(){
    float t=UV.x;
    float edge=abs(UV.y-.5);
    float core=(1.-smoothstep(.022,.027+.105*t,edge))*smoothstep(.0,.66,t);
    float glow=exp(-edge*edge*27.-pow(abs(t-.67)*3.,2.));
    vec3 hot=mix(vec3(1.,.29,.026),COLOR.rgb,.24);
    if(COLOR.b>COLOR.r)hot=COLOR.rgb;
    float ember=step(.8,COLOR.g)*step(.9,COLOR.r);
    ALBEDO=hot+vec3(.35,.26,.082)*core+ember*vec3(.09,.13,.035)*glow;
    ALPHA=COLOR.a*(.67*glow+core*1.17)*(1.-smoothstep(.72,.87,t));
}
