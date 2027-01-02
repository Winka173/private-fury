extends RefCounted
# The Collector's burning glass: a thick lens that enlarges what lies under it, a brass rim with a handle, and the cone of light it throws.
# bottle.gd moves the hand that holds it; everything here hangs on that hand. The mark on the water stays where it was (bottle.gd, marks).
const GLASS="
shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,shadows_disabled;
uniform sampler2D behind:hint_screen_texture,filter_linear,repeat_disable;
uniform float hot=0.;
uniform float shown=1.;
uniform vec2 spot;
uniform float reach=1.75;
uniform float filled=0.;
uniform float clock;
varying vec2 q;
varying vec2 mid;
varying vec3 at;
varying vec3 home;
void vertex(){
    q=VERTEX.xz;
    at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    home=MODEL_MATRIX[3].xyz;
    vec4 c=PROJECTION_MATRIX*VIEW_MATRIX*vec4(home,1.);
    mid=c.xy/c.w*.5+.5;
}
void fragment(){
    float r=length(q);
    if(r>1.)discard;
    // Enlarged in the middle, squeezed towards the rim, where the colours part a little.
    float pull=.56+.40*r*r*r*r;
    vec2 off=SCREEN_UV-mid;
    vec3 col;
#ifdef PLAIN
    col=vec3(.55,.80,.74);
#else
    float split=.035*r*r*r;
    col.r=textureLod(behind,mid+off*(pull-split),0.).r;
    col.g=textureLod(behind,mid+off*pull,0.).g;
    col.b=textureLod(behind,mid+off*(pull+split),0.).b;
#endif
    // The mark on the water is drawn after the sea was copied, so the glass draws it once more, enlarged like the rest.
    vec3 down=normalize((INV_VIEW_MATRIX*vec4(0.,0.,-1.,0.)).xyz);
    vec3 foot=at+down*((.1-at.y)/down.y);
    vec3 under=home+down*((.1-home.y)/down.y);
    float d=distance(under.xz+(foot.xz-under.xz)*pull,spot)/reach;
    float line=smoothstep(.84,.88,d)*(1.-smoothstep(.98,1.02,d));
    col=mix(col,vec3(1.,.29,.18),max(line*.95,(1.-smoothstep(filled*.9,filled*.9+.04,d))*.24));
    // Candle light gathers in it
    col=col*(1.30+.25*hot)+vec3(.07,.06,.025);
    col+=vec3(1.,.66,.22)*hot*(.36+.06*sin(clock*13.))*(1.-.8*r);
    // Thick glass: dark just inside the rim, then a bright lip
    col*=1.-.42*smoothstep(.70,.95,r);
    col+=vec3(.80,1.,.94)*.55*smoothstep(.90,.95,r)*(1.-smoothstep(.96,1.,r));
    // Window light lies on it: a long bow and a small one across from it
    float bow=smoothstep(.035,.0,abs(length(q-vec2(.10,-.08))-.80))*smoothstep(.15,.75,dot(normalize(q),normalize(vec2(-.8,.55))));
    float spark=smoothstep(.10,.06,length((q-vec2(.50,-.46))*vec2(1.,1.5)));
    col+=vec3(1.,.98,.90)*(.75*bow+.45*spark);
    ALBEDO=col;
    float a=.985;
#ifdef PLAIN
    a=.16+.30*smoothstep(.6,1.,r)+.16*hot+.7*max(bow,.6*spark)+.5*line;
#endif
    ALPHA=clamp(a,0.,1.)*shown;
}"
const CONE="
shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
uniform float hot=0.;
uniform float clock;
varying vec2 uv;
void vertex(){uv=UV;}
void fragment(){
    // uv.y: 0 at the glass, 1 on the water. Bands turn slowly inside the light.
    float band=.72+.28*sin(uv.x*25.13+clock*1.6)*sin(uv.x*12.57-clock*.9);
    vec3 n=normalize(NORMAL);
    float side=1.-abs(n.z);
    float body=.24+.50*hot;
    ALBEDO=vec3(1.,.66,.26)*band*body*mix(.55,1.,uv.y*hot+.25)*smoothstep(0.,.12,uv.y)*(1.-.55*side*side);
}"
const R_GLASS=2.02
var glass
var rim
var light
var coat
var beam

# A turned piece: rows of [x, radius] round the x axis, or round y for the rim. Light is baked into flat facets.
func facet(mesh,a,b,c,tone,heart):
    var n=(c-a).cross(b-a).normalized()
    if n.dot((a+b+c)/3.-heart)<0.:n=-n
    var lit=clampf(n.dot(Vector3(-.45,.80,-.38))*.5+.5,0.,1.)
    var col=tone.darkened(.55).lerp(tone.lightened(.45),lit*lit*(3.-2.*lit))
    for p in [a,b,c]:
        mesh.set_color(col)
        mesh.add_vertex(p)

func build():
    var disc=SurfaceTool.new()
    disc.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 40:
        for p in [Vector3.ZERO,Vector3(cos(TAU*i/40.),0.,sin(TAU*i/40.)),Vector3(cos(TAU*(i+1)/40.),0.,sin(TAU*(i+1)/40.))]:disc.add_vertex(p)
    glass=disc.commit()
    var brass=SurfaceTool.new()
    brass.begin(Mesh.PRIMITIVE_TRIANGLES)
    var row=[Vector2(1.98,.02),Vector2(2.08,.24),Vector2(2.34,.28),Vector2(2.52,.06),Vector2(2.46,-.20),Vector2(2.02,-.16)]
    for i in 28:
        var u=Vector3(cos(TAU*i/28.),0.,sin(TAU*i/28.))
        var v=Vector3(cos(TAU*(i+1)/28.),0.,sin(TAU*(i+1)/28.))
        for k in row.size():
            var a=row[k]
            var b=row[(k+1)%row.size()]
            var tone=Color("e0a02c").lerp(Color("c98420"),float(i%2)*.5)
            facet(brass,u*a.x+Vector3.UP*a.y,u*b.x+Vector3.UP*b.y,v*b.x+Vector3.UP*b.y,tone,u*2.26)
            facet(brass,u*a.x+Vector3.UP*a.y,v*b.x+Vector3.UP*b.y,v*a.x+Vector3.UP*a.y,tone,u*2.26)
    # Collar and handle run to the hand.
    var turned=[[-2.36,.30,0],[-2.62,.44,0],[-2.84,.30,0],[-3.05,.30,0],[-3.20,.46,0],[-3.34,.40,1],[-3.9,.50,1],[-4.8,.52,1],[-5.5,.40,1]]
    for k in turned.size()-1:
        for i in 8:
            var p=func(j,t):return Vector3(t[0],.06+.085*(-t[0]-2.3)+t[1]*cos(TAU*j/8.),t[1]*sin(TAU*j/8.))
            var tone=Color("e0a02c") if turned[k+1][2]==0 else Color("7d3f22").lerp(Color("5f2e18"),float(i%2)*.6)
            facet(brass,p.call(i,turned[k]),p.call(i,turned[k+1]),p.call(i+1,turned[k+1]),tone,Vector3(turned[k][0],.06+.085*(-turned[k][0]-2.3),0.))
            facet(brass,p.call(i,turned[k]),p.call(i+1,turned[k+1]),p.call(i+1,turned[k]),tone,Vector3(turned[k][0],.06+.085*(-turned[k][0]-2.3),0.))
    rim=brass.commit()
    var cone=SurfaceTool.new()
    cone.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 32:
        var u=Vector3(cos(TAU*i/32.),0.,sin(TAU*i/32.))
        var v=Vector3(cos(TAU*(i+1)/32.),0.,sin(TAU*(i+1)/32.))
        # One unit high; the foot is drawn in by the scale of its own ring.
        for q in [[u,0.],[u,1.],[v,1.],[u,0.],[v,1.],[v,0.]]:
            cone.set_uv(Vector2((i+float(q[0]==v))/32.,q[1]))
            cone.set_normal(q[0])
            cone.add_vertex(q[0]*(1. if q[1]==0. else .42)+Vector3.DOWN*q[1])
    light=cone.commit()

func part(holder,id,mesh,mat,priority):
    var node=holder.get_node_or_null(id)
    if node:return node
    node=MeshInstance3D.new()
    node.name=id
    node.mesh=mesh
    node.material_override=mat
    mat.render_priority=priority
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    holder.add_child(node)
    return node

func painted(code):
    var mat=ShaderMaterial.new()
    mat.shader=Shader.new()
    mat.shader.code=code
    return mat

# holder: the hand. b: the beam of bottle.gd. hot: 0 searching, 1 burning. shown: on its way in or out.
func draw(g,holder,b,hot,shown):
    if glass==null:
        build()
        # The sea is copied once more for a lens that bends it: not on the two lowest settings.
        coat=painted(GLASS if g.d.quality>=2 else GLASS.replace("shader_type spatial;","shader_type spatial;\n#define PLAIN").replace("uniform sampler2D behind:hint_screen_texture,filter_linear,repeat_disable;",""))
        beam=painted(CONE)
        var metal=painted("shader_type spatial;\nrender_mode unshaded,cull_disabled,depth_draw_always,shadows_disabled;\nuniform float night=0.;\nvoid fragment(){ALBEDO=pow(COLOR.rgb,vec3(2.2))*(1.-.35*night);ALPHA=1.;}")
        set_meta("metal",metal)
    var disc=part(holder,"Glass",glass,coat,32) # after the hands (30): a hand under the glass may not cut the picture in two
    disc.scale=Vector3.ONE*R_GLASS
    var metal=get_meta("metal")
    part(holder,"Rim",rim,metal,33)
    metal.set_shader_parameter("night",g.tides.night)
    var cone=part(holder,"Cone",light,beam,27)
    # From the glass down to the mark, whatever the hand does.
    var high=holder.global_position.y
    cone.global_transform=Transform3D(Basis(Vector3(1.9,0.,0.),Vector3(holder.global_position.x-b.p.x,high,holder.global_position.z-b.p.y),Vector3(0.,0.,1.9)),holder.global_position)
    cone.visible=shown>.5
    beam.set_shader_parameter("hot",hot)
    beam.set_shader_parameter("clock",g.clock)
    for pair in [["hot",hot],["shown",shown],["spot",b.p],["reach",b.radius],["filled",clampf(inverse_lerp(b.born,b.go,g.r.time),0.,1.)],["clock",g.clock]]:coat.set_shader_parameter(pair[0],pair[1])
