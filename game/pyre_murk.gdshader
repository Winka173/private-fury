shader_type spatial;
render_mode unshaded,cull_back,shadows_disabled,depth_draw_never,blend_mix;
// A body seen through the water: pressed flat on the surface, blue with depth, still with its own facets and its swing.
uniform float clock;
uniform vec3 deep=vec3(.03,.13,.20);
uniform float seen=.75;
varying vec3 up;
varying float along;
void vertex(){
    along=VERTEX.x;
    VERTEX.z+=.16*sin(VERTEX.x*1.5-clock*3.4)*(.35+.25*abs(VERTEX.x));
    up=NORMAL;
    VERTEX.y=VERTEX.y*.06;
}
void fragment(){
    float tone=up.y>.55?1.7:(up.y>.0?1.15:.75);
    vec3 col=deep*tone+COLOR.rgb*COLOR.rgb*.16*tone;
    // Light from above still moves over its back.
    col*=.9+.2*step(.72,fract(along*.55-clock*.22+up.x*.3));
    ALBEDO=col;
    ALPHA=seen;
}
