shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never;

// A hairline glint with a darker lower edge against sunlit water.
void vertex(){
    vec3 span=MODEL_MATRIX[0].xyz;
    vec3 across=normalize(cross(INV_VIEW_MATRIX[2].xyz,span));
    float pixel=2./(VIEWPORT_SIZE.y*PROJECTION_MATRIX[1][1]);
    float width=clamp(.064,2.4*pixel,3.6*pixel);
    vec3 world=MODEL_MATRIX[3].xyz+span*VERTEX.x+across*width*VERTEX.y;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(world,1.);
}
void fragment(){
    float t=UV.x;
    float y=UV.y-.5;
    float light=1.-smoothstep(.045,.28,abs(y+.10));
    float edge=1.-smoothstep(.13,.44,abs(y-.075));
    ALBEDO=mix(vec3(.025,.09,.12),vec3(1.,.93,.72)*COLOR.rgb,light);
    ALPHA=max(.51*edge,.83*light)*smoothstep(.0,.89,t);
}
