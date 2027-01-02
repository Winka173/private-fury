shader_type spatial;
render_mode unshaded,cull_back;
// Sculpted islands. Sun, sky and bounce are baked into the picture by tools/isle_bake.py.
uniform sampler2D picture:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform sampler2D sources:filter_nearest,repeat_disable;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
uniform float storm=0.;
uniform float bolt=0.;
uniform vec3 player_clear=vec3(0.);
uniform int biome=0;
const vec3 FOAM[12]={vec3(1.),vec3(.95,1.,.93),vec3(.80,.89,1.),vec3(1.),vec3(1.,.62,.30),vec3(.82,.93,.87),vec3(.95,1.,1.),vec3(.85,.74,1.),vec3(.55,1.,.92),vec3(1.,.93,.88),vec3(.92,1.,.96),vec3(.17,.24,.50)};
varying vec3 wp;
float glow(vec4 source){
    return source.w*pow(max(0.,1.-length(vec3(wp.xz-source.xy,wp.y-.74))/max(.001,source.z*1.72)),2.);
}
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 base=texture(picture,UV).rgb;
    vec3 col=base;
    // Wet foot of the island, and a thread of foam that climbs with each wave.
    float level=.040+.022*sin(clock*1.3+wp.x*1.7+wp.z);
    col=mix(col,col*vec3(.52,.62,.66),1.-smoothstep(level,level+.10,wp.y));
    col=mix(col,FOAM[clamp(biome,0,11)],(1.-smoothstep(level-.03,level,wp.y))*.8);
    // Cloud shadows drift over the land as they do over the sea.
    col*=1.-.15*smoothstep(.56,.74,texture(grain,wp.xz*.017+vec2(clock*.0042,clock*.0016)).g);
    if(player_clear.z>.01 && wp.y>.5){
        vec2 projected=wp.xz-player_clear.xy-vec2(0.,.9*wp.y);
        float dist=length(projected*vec2(.87,1.));
        float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.00583))));
        if(dither<.84*(1.-smoothstep(1.36,3.12,dist/player_clear.z)))discard;
    }
    col=mix(col,col*vec3(.70,.74,.86),storm);
    col*=mix(vec3(1.),vec3(1.14,.82,.62),amber);
    vec3 dusk=col*vec3(.27,.36,.58)+vec3(.012,.026,.060);
    // Warm painted windows and lanterns keep burning after dark.
    float lit=smoothstep(.55,.85,base.r)*smoothstep(.10,.32,base.r-base.b)*smoothstep(.35,.6,base.g);
    dusk=mix(dusk,base*vec3(1.25,1.,.62),lit*.8);
    col=mix(col,dusk,night);
    col+=vec3(.34,.49,.71)*bolt*.35;
    col+=base*vec3(1.,.50,.18)*.9*(glow(texelFetch(sources,ivec2(0,0),0))+glow(texelFetch(sources,ivec2(1,0),0))+glow(texelFetch(sources,ivec2(2,0),0)));
    ALBEDO=col;
}
