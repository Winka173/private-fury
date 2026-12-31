// Foam, spray and wakes take the colour of the sea they are thrown up from.
// Both values are set by sea_detail.gd whenever the sea changes.
global uniform vec3 sea_foam;
global uniform float sea_stain;
vec3 at_sea(vec3 c){
    return mix(c,dot(c,vec3(.25,.60,.15))*1.06*sea_foam,sea_stain);
}
