shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "res://sea_tone.gdshaderinc"
uniform float clock;
uniform float darkness;
uniform int species;
uniform sampler2D sea:filter_linear_mipmap,repeat_enable;
varying vec3 xyz;
varying flat float deep; // of the small fish: each swims at its own depth
void vertex(){
    float phase=clock*4.3+MODEL_MATRIX[3].x*.97;
    if(species>=3){
        float glide=smoothstep(-.48,.47,sin(clock*1.24+MODEL_MATRIX[3].z*.21));
        float flap=sin(phase*1.94-abs(VERTEX.z)*.87);
        VERTEX.y+=(.09+flap*.58*glide)*abs(VERTEX.z);
        VERTEX.z*=1.-.13*glide*abs(flap);
        if(species==4)VERTEX.y=0.;
    }else if(species>=0){
        float tail=smoothstep(.02,1.32,-VERTEX.x);
        phase=clock*3.38+MODEL_MATRIX[3].z*.36;
        if(species==2)VERTEX.z+=tail*.236*sin(phase*2.2+VERTEX.x*2.48);
        else VERTEX.y+=tail*.23*sin(phase+VERTEX.x*2.);
    }
    deep=species==2?fract(length(MODEL_MATRIX[0].xyz)*171.):0.;
    xyz=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
    vec3 col=COLOR.rgb*(.63+.5*abs(dot(n,vec3(-.48,.65,.59))));
    if(species==0||species==1){
        // Wet skin: a line of sky along the back and a bright run where the water drains off.
        vec3 up=normalize(cross(dFdx(xyz),dFdy(xyz)));
        vec3 eye=normalize(CAMERA_POSITION_WORLD-xyz);
        if(PROJECTION_MATRIX[3][3]>.5)eye=normalize(INV_VIEW_MATRIX[2].xyz);
        up*=sign(dot(up,eye));
        float wet=pow(max(0.,dot(up,normalize(normalize(vec3(-.74,1.,.34))+eye))),18.);
        float drain=smoothstep(.62,.9,texture(sea,xyz.xz*.9+vec2(clock*.21,clock*.05)).r);
        col+=vec3(.55,.70,.74)*(wet*.55+.10*drain*max(0.,up.y))+vec3(.10,.16,.19)*pow(1.-max(0.,dot(up,eye)),2.);
    }
    vec3 a=texture(sea,xyz.xz*.115+vec2(clock*.021,clock*.009)).rgb;
    float submerged=1.-smoothstep(.065,.21,xyz.y+a.x*.075);
    col=mix(col,col*vec3(.46,.87,.88)+vec3(.018,.19,.2)+.14*a.b,submerged);
    ALBEDO=col*mix(vec3(1.),vec3(.22,.35,.61),darkness);
    // Nothing blue swims in lava: there they are cinder with a glowing back. Elsewhere they lean to the water.
    if(species<3)ALBEDO=mix(ALBEDO,mix(vec3(.10,.045,.04),sea_foam,smoothstep(.10,.55,dot(ALBEDO,vec3(.33)))*(sea_stain>.95?1.:.75)),sea_stain*(sea_stain>.95?.92:.45));
    ALPHA=mix(1.,species<0?.56:.57,submerged);
    if(species>=0 && species<3)ALPHA*=smoothstep(-.12,.015,MODEL_MATRIX[3].y);
    if(species==2){
        // Deeper ones are dim, blue and faint; light from the waves runs over those near the top.
        float ripple=smoothstep(.45,.85,a.r);
        ALBEDO=mix(ALBEDO*(.80+.55*ripple),ALBEDO*vec3(.20,.42,.50)+vec3(.004,.06,.08),.35+.60*deep);
        ALPHA*=mix(.95,.42,deep);
    }
    if(species==4){ALBEDO=vec3(.015,.063,.094);ALPHA=.34;}
    if(species==2)ALBEDO+=vec3(.13,.17,.069)*pow(max(0.,sin(clock*1.75+xyz.x*1.7+xyz.z*2.1)),7.);
}

