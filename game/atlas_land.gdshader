shader_type spatial;
render_mode unshaded,cull_disabled;
// Scenery with its light already baked in. Alpha tells living parts apart.
#include "res://atlas_air.gdshaderinc"
varying vec3 wp;
varying vec4 air;
varying vec3 foam;
void vertex(){
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float w=COLOR.a*255.;
    if(w>.5 && w<81.){
        float s=w/80.;
        VERTEX.xz+=s*vec2(.20*sin(clock*1.7+wp.x*.8+wp.z*.6)+.08*sin(clock*3.9+wp.z*2.),.12*cos(clock*1.4+wp.x));
        VERTEX.y+=s*.05*sin(clock*2.6+wp.x*2.);
    }
    air=vec4(tone_at(-wp.z,3.),haze_at(-wp.z));
    foam=tone_at(-wp.z,2.);
}
void fragment(){
    float w=COLOR.a*255.;
    vec3 col=COLOR.rgb;
    if(w>190.){
        col*=1.05+.22*sin(clock*2.1+wp.x*1.7+wp.z*1.3);
        col+=col*col*.35;
    }else if(w>150.){
        float f=textureLod(grain,vec2(wp.x*.22+wp.z*.12,wp.y*.20+wp.z*.10+clock*.05),0.).a;
        col=mix(vec3(.80,.13,.03),vec3(1.,.80,.28),smoothstep(.34,.70,f));
    }else if(w>100.){
        float f=textureLod(grain,vec2((wp.x-wp.z*.6)*.36,wp.y*.13+clock*.30),0.).a;
        float g=textureLod(grain,vec2((wp.x-wp.z*.5)*.7,wp.y*.10+clock*.42),0.).g;
        float h=textureLod(grain,vec2((wp.x-wp.z*.55)*.95,wp.y*.07+clock*.36),0.).b;
        col=col*mix(vec3(.50,.68,.86),vec3(1.08),smoothstep(.25,.80,f*.55+g*.35+h*.28));
        // Down the abyss the light goes out
        if(wp.y<0.)col*=exp(wp.y*vec3(.85,.95,.62));
    }else{
        col*=1.-.17*cloud_shade(vec2(wp.x,-wp.z));
        col=mix(col,col*.72+foam*.12,1.-smoothstep(.02,.16,wp.y));
        col+=vec3(.16,.20,.30)*bolt*(1.-smoothstep(20.,34.,abs(-wp.z-118.)));
    }
    ALBEDO=show(mix(col,air.rgb,air.a*(w>150.?.6:1.)));
}
