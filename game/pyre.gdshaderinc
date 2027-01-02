// One body of a blast, worked out from the moment it was born: nothing is moved from the script.
// MODEL_MATRIX is a store: [0] speed, [1] size at birth, size at the end, pull; [2] drag, birth, stretch; [3] place.
// INSTANCE_CUSTOM: life, seed, kind, gain.
uniform float clock;
uniform float night;
uniform vec2 wind;
varying vec3 paint;
varying vec4 state; // share of life, kind, gain, seed
varying vec3 face;
varying float tall;

vec3 lin(vec3 c){return pow(c,vec3(2.2));}
mat3 turn(vec3 axis,float a){
    float c=cos(a),s=sin(a),o=1.-c;
    return mat3(vec3(o*axis.x*axis.x+c,o*axis.x*axis.y+axis.z*s,o*axis.z*axis.x-axis.y*s),
        vec3(o*axis.x*axis.y-axis.z*s,o*axis.y*axis.y+c,o*axis.y*axis.z+axis.x*s),
        vec3(o*axis.z*axis.x+axis.y*s,o*axis.y*axis.z-axis.x*s,o*axis.z*axis.z+c));
}
// false: not alive
bool live(mat4 m,vec4 custom,out vec3 at,out vec3 speed,out float t,out float u){
    t=clock-m[2].y;
    u=t/max(custom.x,.001);
    float drag=max(m[2].x,.01);
    float ease=exp(-drag*max(t,0.));
    speed=m[0].xyz*ease+vec3(0.,m[1].z*t,0.);
    at=m[3].xyz+m[0].xyz*(1.-ease)/drag+vec3(0.,.5*m[1].z*t*t,0.);
    return t>=0. && u<1.;
}
