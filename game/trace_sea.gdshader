shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
void fragment(){
    vec2 q=(UV-.5)*2.;
    float shadow=1.-smoothstep(.05,.62,length(q-vec2(.24,.19)));
    float shine=exp(-dot(q*vec2(1.6,3.5),q*vec2(1.6,3.5)));
    ALBEDO=mix(vec3(.012,.05,.071),COLOR.rgb,shine*COLOR.a);
    ALPHA=max(.43*shadow,.61*shine*COLOR.a);
}
