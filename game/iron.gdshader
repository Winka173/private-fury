shader_type spatial;
render_mode unshaded;
// The forged face stays dark in full sun. Only the back hemisphere is hot.
void fragment(){
    vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
    vec3 travel=normalize(MODEL_MATRIX[0].xyz);
    float tail=smoothstep(-.13,.84,-dot(n,travel));
    float bevel=pow(1.-max(dot(NORMAL,VIEW),0.),2.6);
    float spec=pow(max(dot(NORMAL,normalize(vec3(-.46,.61,.68))),0.),15.);
    vec3 metal=mix(vec3(.033,.031,.04),vec3(.24,.228,.218),max(n.y,0.));
    vec3 ember=COLOR.b>COLOR.r?COLOR.rgb:mix(vec3(1.,.38,.046),vec3(1.,.071,.012),1.-COLOR.g);
    ALBEDO=metal*(1.-bevel)+(.07+.75*tail)*bevel*vec3(.52,.34,.16)+spec*vec3(1.,.92,.68)
        +ember*tail*(.98+1.27*bevel)*COLOR.a;
}
