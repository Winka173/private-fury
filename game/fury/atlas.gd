extends Node
# The living sea chart. One 3D diorama in its own world, twelve seas long, that the reader
# drags through. It owns no rules: the UI keeps sea_index, preview_stop and every button key.
const Map=preload("res://fury/atlas_data.gd")
const Coral=preload("res://fury/coral.gd")
const Lang=preload("res://fury/lang.gd")
const L=Map.L
const REST=22.
const SLACK=8.
const PITCH=53.
const STEP=14
const GOLD=Color("ffcf6a")
const LEAF=Color("8fe06a")
const FADED=Color("7f97a8")
const STONE=[Color(1,1,1),Color(.95,1,.92),Color(.58,.64,.86),Color(.86,.96,1),Color(.62,.44,.42),Color(.62,.74,.70),Color(1,1,.95),Color(.62,.52,.95),Color(.56,.80,.86),Color(1,.90,.98),Color(1,.90,.72),Color(.98,.92,.74)]
const MANY=12
# The chart takes the colour of the tier it shows: for the sea and for its letters.
const TIER_LIGHT=[Color(1,1,1),Color(1,.66,.50),Color(.66,.52,.84)]
const TIER_MIST=[Color(0,0,0,0),Color(.86,.24,.06,.20),Color(.34,.08,.50,.24)]
const TIER_INK=[Color("8fdcf0"),Color("ffab7c"),Color("d3a6ff")]
const TIER_DARK=[Color(.01,.07,.11),Color(.15,.035,.02),Color(.075,.02,.15)]
const LAST=Coral.STAGES-1
var ui
var view=SubViewport.new()
var world=Node3D.new()
var cam=Camera3D.new()
var mats={}
var shaders={}
var seas={}
var lane=PackedVector2Array()
var lane_mat
var ocean
var ship
var ship_name=""
var stones=[]
var stones_key=""
var veil
var glow
var weather
var pillar
var bolt_node
var clock=0.
var at=REST
var speed=0.
var goal=INF
var zoom=1.
var berth=0.
var berth_to=0.
var berth_from=0.
var leg=1.
var leg_time=1.
var heading=.3
var way=0.
var front=0.
var flash=0.
var next_bolt=1.6
var seen_sea=-1
var seen_stop=-1
var grip=-1
var grip_at=Vector2.ZERO
var grip_last=Vector2.ZERO
var dragged=false
var scrub=false
var pull=0.
var awake=false
var manual=false
var idle=0.
var stale=true
var rng=RandomNumberGenerator.new()

# --- setting up ---------------------------------------------------------------
func _init():
    name="Atlas"
    rng.seed=11

func setup(host):
    ui=host
    host.add_child(self)
    view.own_world_3d=true
    view.transparent_bg=false
    view.msaa_3d=Viewport.MSAA_2X
    view.positional_shadow_atlas_size=0
    view.render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(view)
    view.add_child(world)
    var env=WorldEnvironment.new()
    env.environment=Environment.new()
    env.environment.background_mode=Environment.BG_COLOR
    world.add_child(env)
    cam.keep_aspect=Camera3D.KEEP_WIDTH
    cam.fov=30.
    cam.near=4.
    cam.far=170.
    world.add_child(cam)
    cam.current=true
    lay_lane()
    ocean=MeshInstance3D.new()
    ocean.mesh=PlaneMesh.new()
    ocean.mesh.size=Vector2(64,100)
    ocean.mesh.subdivide_width=71
    ocean.mesh.subdivide_depth=111
    ocean.custom_aabb=AABB(Vector3(-40,-8,-60),Vector3(80,16,120))
    var sea=skin("sea","sea")
    sea.set_shader_parameter("chart",load("res://art/atlas_map.png"))
    sea.set_shader_parameter("whirl",Map.WHIRL+Vector3(0,2.*L,0))
    sea.set_shader_parameter("chasm",Map.CHASM+Vector4(0,7.*L,0,0))
    ocean.material_override=sea
    world.add_child(ocean)
    ship=MeshInstance3D.new()
    ship.material_override=skin("ship","actor",{"gait":4})
    world.add_child(ship)
    for i in 4:
        var kind=["buoy","islet","fort","lair"][i]
        stones.append(flock("atlas_"+kind,skin("stone","actor",{"gait":5})))
    veil=flock("",skin("puff","puff",{"puff":load("res://art/atlas_puff.png")}))
    veil.material_override.render_priority=3
    glow=flock("",skin("glow","glow"))
    glow.material_override.render_priority=2
    weather=flock("",skin("weather","glow"))
    weather.material_override.render_priority=5
    fill_weather()
    pillar=MeshInstance3D.new()
    pillar.mesh=QuadMesh.new()
    pillar.material_override=skin("pillar","pillar")
    world.add_child(pillar)
    bolt_node=MeshInstance3D.new()
    bolt_node.mesh=ImmediateMesh.new()
    var arc=StandardMaterial3D.new()
    arc.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    arc.albedo_color=Color(.92,.95,1.)
    arc.cull_mode=BaseMaterial3D.CULL_DISABLED
    bolt_node.material_override=arc
    world.add_child(bolt_node)

func skin(id,shader,values={}):
    if mats.has(id):return mats[id]
    var m=ShaderMaterial.new()
    if not shaders.has(shader):shaders[shader]=load("res://atlas_"+shader+".gdshader")
    m.shader=shaders[shader]
    m.set_shader_parameter("tone",load("res://art/atlas_tone.png"))
    m.set_shader_parameter("grain",load("res://art/atlas_noise.png"))
    for k in values:m.set_shader_parameter(k,values[k])
    mats[id]=m
    return m

func every(key,value):
    for m in mats.values():m.set_shader_parameter(key,value)

func mesh_of(id):
    return ui.g.models.make_mesh(id)

# A MultiMesh in the shared world. Empty name means a unit quad.
func flock(id,mat,parent=null):
    var node=MultiMeshInstance3D.new()
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_colors=true
    mm.use_custom_data=true
    mm.mesh=mesh_of(id) if id else QuadMesh.new()
    node.multimesh=mm
    node.material_override=mat
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.custom_aabb=AABB(Vector3(-60,-20,-640),Vector3(120,60,700))
    (parent if parent else world).add_child(node)
    return node

func pour(node,list):
    # list of [Transform3D, custom, colour]
    var mm=node.multimesh
    if mm.instance_count<list.size():mm.instance_count=list.size()
    mm.visible_instance_count=list.size()
    for i in list.size():
        mm.set_instance_transform(i,list[i][0])
        mm.set_instance_custom_data(i,list[i][1])
        mm.set_instance_color(i,list[i][2] if list[i].size()>2 else Color.WHITE)

func place(x,d,y=0.,s=1.,yaw=0.):
    return Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*s),Vector3(x,y,-d))

func lay_lane():
    var p=[Vector2(-3.4,-2.5)]
    for row in Map.STOPS:p.append_array(row)
    p.append(p[-1]+Vector2(3,-2))
    for i in range(1,p.size()-2):
        if i==Map.ROUND:
            # The long way round the hole that ends the eighth sea.
            var q=[p[i-1],p[i]]+Map.BYPASS+[p[i+1],p[i+2]]
            for k in STEP:
                var u=k/float(STEP)*(q.size()-3)
                var j=int(u)+1
                lane.append(q[j].cubic_interpolate(q[j+1],q[j-1],q[j+2],u-int(u)))
            continue
        for k in STEP:lane.append(p[i].cubic_interpolate(p[i+1],p[i-1],p[i+2],k/float(STEP)))
    lane.append(p[-2])
    var st=PackedVector3Array()
    var uv=PackedVector2Array()
    var idx=PackedInt32Array()
    for i in lane.size():
        var dir=(lane[mini(i+1,lane.size()-1)]-lane[maxi(i-1,0)]).normalized()
        var side=Vector2(-dir.y,dir.x)*.62
        for q in [-1,1]:
            var v=lane[i]+side*q
            st.append(Vector3(v.x,.07,-v.y))
            uv.append(Vector2(measure(i),.5+.5*q))
        if i:idx.append_array([2*i-2,2*i-1,2*i,2*i,2*i-1,2*i+1])
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=st
    arrays[Mesh.ARRAY_TEX_UV]=uv
    arrays[Mesh.ARRAY_INDEX]=idx
    var node=MeshInstance3D.new()
    node.mesh=ArrayMesh.new()
    node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    lane_mat=skin("lane","lane")
    lane_mat.render_priority=1
    node.material_override=lane_mat
    world.add_child(node)

var lengths=PackedFloat32Array()
func measure(i):
    if lengths.is_empty():
        lengths.append(0.)
        for j in range(1,lane.size()):lengths.append(lengths[-1]+lane[j].distance_to(lane[j-1]))
    return lengths[i]

func stop(i):
    return Map.STOPS[int(i/10)][i%10]

func along(s):
    var f=clampf(s*STEP,0.,lane.size()-1.001)
    return lane[int(f)].lerp(lane[int(f)+1],f-int(f))

func fill_weather():
    var list=[]
    for i in 300:
        var kind=3+i%4 if i<200 else 3
        var t=Transform3D(Basis.IDENTITY,Vector3(rng.randf(),rng.randf(),rng.randf()))
        list.append([t,Color(kind,rng.randf(),1.,0.),[Color("a9c4ea"),Color.WHITE,Color("ff9a3c"),Color("b8f6e0")][kind-3]])
    pour(weather,list)

# --- the twelve seas -------------------------------------------------------------
func actor(home,id,mat,at_pos,s=1.,yaw=0.):
    var node=MeshInstance3D.new()
    node.mesh=mesh_of(id)
    node.material_override=mat
    node.position=Vector3(at_pos.x,at_pos.y,-at_pos.z)
    node.rotation.y=yaw
    node.scale=Vector3.ONE*s
    node.custom_aabb=AABB(Vector3(-9,-6,-9),Vector3(18,18,18))
    home.add_child(node)
    return node

func enter_sea(i):
    var home=Node3D.new()
    world.add_child(home)
    var land=MeshInstance3D.new()
    land.mesh=mesh_of("atlas_sea"+str(i))
    land.material_override=skin("land","land")
    land.position.z=-i*L
    home.add_child(land)
    if i==10:
        # The glass of the bottle stands round this sea. Only the higher settings bend what is behind it.
        var glass=MeshInstance3D.new()
        glass.mesh=mesh_of("atlas_jar")
        glass.material_override=skin("jar","jar")
        if ui.g.d.quality>=2 and not glass.material_override.has_meta("bend"):
            var bent=Shader.new()
            bent.code=load("res://atlas_jar.gdshader").code.replace("shader_type spatial;","shader_type spatial;\n#define BEND")
            glass.material_override.shader=bent
            glass.material_override.set_meta("bend",true)
        glass.position.z=-i*L
        home.add_child(glass)
    var o=i*L
    var cast={"node":home,"boats":[],"born":clock}
    if i in [0,1,6,9]:cast.gulls=flock("atlas_gull",skin("gull","actor",{"gait":6}),home)
    var routes=[[Vector2(-3,13),Vector2(2,8.4)],[Vector2(4,17),Vector2(-2,25)],[],[Vector2(3,14),Vector2(-3.4,8)],[],[],[Vector2(-2,13.4),Vector2(4,17.6)],[],[Vector2(-3,10),Vector2(3.6,13.4)],[Vector2(4.6,11),Vector2(-3.4,14.6)],[Vector2(-4.4,8.6),Vector2(3.,17.)],[Vector2(3.4,9.),Vector2(-3.6,20.)]][i]
    for j in int(routes.size()/2):
        cast.boats.append([actor(home,"life_ferry",skin("boat","actor",{"gait":4}),Vector3.ZERO,.62),routes[2*j]+Vector2(0,o),routes[2*j+1]+Vector2(0,o)])
    match i:
        0:
            cast.boss=actor(home,"scarlet",skin("rogue","actor",{"gait":4}),Vector3(2.6,0,o+41.4),.62,2.75)
            cast.fish=[actor(home,"blue_swim0",skin("dolphin","actor",{"gait":3,"vigor":.4}),Vector3.ZERO,.62),actor(home,"blue_swim0",skin("dolphin","actor"),Vector3.ZERO,.55)]
        1:
            cast.boss=actor(home,"titan0",skin("shark","actor",{"gait":3,"vigor":.5}),Vector3(2.6,0,o+41),.86)
            cast.fins=flock("atlas_fin",skin("fin","actor"),home)
            cast.whale=actor(home,"atlas_whale",skin("whale","actor",{"gait":3,"vigor":.25}),Vector3(-1.4,0,o+15.4),.8,.5)
        2:
            cast.boss=actor(home,"titan1",skin("kraken","actor",{"gait":3,"vigor":.35,"dye":Color(1.62,1.28,1.0,0)}),Vector3(Map.WHIRL.x,.5,o+Map.WHIRL.y),.80,-1.35)
            cast.arms=[]
            for j in 7:
                var a=-PI*.5+.75+j*(TAU-1.5)/6. # open toward the eye, so his face shows
                var q=Vector2(Map.WHIRL.x,o+Map.WHIRL.y)+Vector2(cos(a),sin(a)*.92)*4.7
                cast.arms.append(actor(home,"atlas_arm",skin("arm"+str(j%3),"actor",{"gait":1,"phase":j%3*2.1,"dye":Color(.84,.86,1.3,0)}),Vector3(q.x,-.9,q.y),.92+.16*sin(j*2.),a+PI if j%2 else a+2.5))
        3:
            cast.boss=actor(home,"titan2",skin("drake","actor",{"gait":3,"vigor":.35}),Vector3(1.8,0,o+41.4),.88,-.7)
            cast.coils=[]
            for j in 2:cast.coils.append(actor(home,"atlas_coil",skin("drakeback","actor",{"dye":Color(.34,.84,.86,0),"crest":Color(.93,.98,1.,.3)}),Vector3([-1.9,-5.4][j],0,o+[43.2,43.9][j]),[.80,.62][j],[.35,.1][j]))
        4:
            cast.boss=actor(home,"titan3",skin("phoenix","actor",{"gait":2,"fill_up":1.}),Vector3(0,8,o+36),.72)
        5:
            cast.boss=actor(home,"tier_ghost_5",skin("phantom","actor",{"gait":4,"ghost":1.}),Vector3(1.6,.1,o+41.6),.78,2.8)
        6:
            cast.boss=actor(home,"titan4",skin("seagod","actor",{"gait":3,"vigor":.35}),Vector3(-2.3,0,o+41.4),.92,-1.25)
            cast.crown=actor(cast.boss,"crown6",skin("crown","actor"),Vector3(0,.6,0),.8)
            cast.fish=[actor(home,"blue_swim0",skin("dolphin","actor",{"gait":3,"vigor":.4}),Vector3.ZERO,.6)]
        7:
            var c=Map.CHASM
            cast.boss=actor(home,"titan5",skin("leviathan","actor",{"gait":3,"vigor":.3}),Vector3(c.x+1.2,.6,o+c.y-.6),1.12,-1.05)
            cast.coils=[]
            for j in 3:cast.coils.append(actor(home,"atlas_coil",skin("levback","actor",{"dye":Color(.50,.30,.86,0),"crest":Color(1.,.70,.25,.3)}),Vector3(c.x+[-4.,-1.6,4.6][j],-.6,o+c.y+[.6,2.5,1.9][j]),[1.05,.9,.8][j],[.5,-.2,-.7][j]))
        8:
            cast.boss=actor(home,"titan7",skin("turtle","actor",{"gait":3,"vigor":.2}),Vector3(3.6,0,o+41.6),.74,-2.5)
            cast.queen=actor(home,"titan6",skin("queen","actor",{"gait":3,"vigor":.5,"dye":Color(1.45,1.05,.84,0)}),Vector3(-7.6,0,o+19.6),.62,-1.1)
            # A star falls somewhere in view every few seconds.
            cast.star=actor(home,"titan_star",load("res://titan.gd").skin("jelly"),Vector3.ZERO,.5)
        9:
            # The one who swallowed the star sits under the dark it left; the gate has its guard.
            cast.boss=actor(home,"titan9",skin("eater","actor",{"gait":3,"vigor":.25}),Vector3(.6,.0,o+40.9),.60,0.)
            cast.guard=actor(home,"titan8",skin("scorpion","actor",{"gait":3,"vigor":.35}),Vector3(9.6,0,o+20.6),.55,-.9)
            cast.owl=actor(home,"titan_owl",skin("owl","actor",{"gait":3,"vigor":.4}),Vector3(7.6,2.4,o+31.),.7,.5)
        10:
            # Out of the dark above the shelf come the hands; the ship from the next bottle waits half way.
            cast.boss=actor(home,"titan10",skin("collector","actor",{"gait":4,"vigor":.1}),Vector3(.2,0.,o+40.6),.72,-PI*.5)
            cast.guard=actor(home,"tier_model_5",skin("model","actor",{"gait":4}),Vector3(-9.,.05,o+19.6),.66,.5)
            cast.tin=actor(home,"tier_tin_1",skin("tin","actor",{"gait":4}),Vector3(7.,0.,o+22.),.42,1.)
            cast.key=actor(cast.tin,"jar_key",skin("key","actor"),Vector3(-2.1,1.3,0.),1.)
            cast.papers=[]
            for j in 3:cast.papers.append(actor(home,"tier_paper_1",skin("paper%d"%j,"actor",{"gait":4}),Vector3.ZERO,.36))
            cast.moth=actor(home,"jar_moth",skin("moth","actor"),Vector3.ZERO,.40)
        11:
            # The tools stand where the paper burnt. Half way the drawing in the margin lifts its head; the pen is never still.
            cast.boss=actor(home,"titan12",skin("drafter","actor",{"gait":4,"vigor":.1}),Vector3(.4,0.,o+40.6),.66,-PI*.5)
            cast.guard=actor(home,"titan11",skin("margin","actor",{"gait":4,"vigor":.2}),Vector3(-7.2,0.,o+19.4),.58,-1.0)
            cast.pen=actor(home,"chart_quill",skin("quill","actor"),Vector3.ZERO,.44)
            cast.kite=actor(home,"chart_kite",skin("kite","actor"),Vector3.ZERO,.62)
            cast.glider=actor(home,"tier_kite_1",skin("glider","actor",{"gait":4}),Vector3.ZERO,.40)
    seas[i]=cast
    stale=true

func leave_sea(i):
    seas[i].node.queue_free()
    seas.erase(i)
    stale=true

# Clouds and lights for the seas in view, far ones first so they blend in order.
func dress():
    stale=false
    var clouds=[]
    var lights=[]
    var list=seas.keys()
    list.sort()
    list.reverse()
    for i in list:
        var o=i*L
        var r=RandomNumberGenerator.new()
        r.seed=77+i
        if o+L>front and i<MANY:
            var tint=[Color("ffffff"),Color("e2f2e4"),Color("8f9cc6"),Color("bcd9f0"),Color("b98a86"),Color("a9c4b6"),Color("fff3d6"),Color("8c74c8"),Color("6f94b8"),Color("ffe0d6"),Color("8a6a50"),Color("f2dcae")][i]
            for row in 11:
                var d=o+L+1.-row*4.3
                for k in 6:
                    # Gaps let the monster and the peaks below show through.
                    if r.randf()<.24 or row in [1,2] and k in [2,3] and r.randf()<.6:continue
                    var x=-15.+6.*k+r.randf_range(-1.6,1.6)+(3. if row%2 else 0.)
                    clouds.append([place(x,d+r.randf_range(-1.2,1.2),1.6+r.randf_range(0,1.6),r.randf_range(6.4,11.4)),Color(r.randi()%4,0.,r.randf(),.95),tint.lerp(Color.WHITE,.35*r.randf()).darkened(.12*r.randf())])
        for k in [5,4,7,3,5,8,3,5,3,8,0,2][i]:
            var side=-1. if k%2 else 1.
            var sky=[Color("ffffff"),Color("f6fff4"),Color("7986b2"),Color("ffffff"),Color("7a5a5c"),Color("93a89c"),Color("fff6e2"),Color("7a63b8"),Color("46688e"),Color("ffe4da"),Color("8a6a50"),Color("f2dcae")][i]
            clouds.append([place(side*r.randf_range(11,21),o+4+k*9.+r.randf_range(-3,3),5.+r.randf()*2.,r.randf_range(5,8.5)),Color(r.randi()%4,1.,r.randf(),.55 if i!=2 else .72),sky])
        match i:
            0:
                lights.append([place(-8.2,o+9.4,4.95,15.),Color(2,0.,.55,0),Color("ffe9a8")])
                lights.append([place(-8.2,o+9.4,4.95,15.),Color(2,.5,.55,0),Color("ffe9a8")])
                lights.append([place(-8.2,o+9.4,4.9,2.6),Color(0,.2,.7,0),Color("ffdf90")])
            2:
                for k in 12:
                    var a=k*TAU/12.
                    clouds.append([place(Map.WHIRL.x+cos(a)*10.8,o+Map.WHIRL.y+sin(a)*9.2,3.4+sin(k*2.),6.8),Color(k%4,1.,.05,.0),Color("6d7aa6")])
            4:
                for k in 15:clouds.append([place(8.4,o+38.4,6.2,2.7),Color(k%4,2.,k/15.,.82),Color("57434a").lerp(Color("c25a2e"),.30*(k%3==0 as int))])
                lights.append([place(8.6,o+38.2,6.6,9.),Color(0,.3,.75,0),Color("ff6a1e")])
                lights.append([place(8.6,o+38.2,6.3,3.6),Color(0,.7,.9,0),Color("ffc04a")])
                for q in [Vector2(10,8.4),Vector2(-11.2,19),Vector2(-9.6,40.6)]:lights.append([place(q.x,o+q.y,4.4,5.),Color(0,r.randf(),.5,0),Color("ff5a18")])
            5:
                for k in 26:clouds.append([place(r.randf_range(-19,19),o+2.+k*1.75,.5+r.randf()*.9,r.randf_range(5.5,9.)),Color(r.randi()%4,3.,r.randf(),.34),Color("bcd6c6")])
                for q in [Vector3(-6.3,1.7,7),Vector3(-7.8,1.6,26.2),Vector3(9.7,1.6,31),Vector3(6.4,2.,39.8)]:lights.append([place(q.x,o+q.z,q.y,3.2),Color(0,r.randf(),.75,0),Color("58ff9c")])
                for q in [Vector2(.6,41.2),Vector2(2.9,42.),Vector2(1.7,41.6)]:lights.append([place(q.x,o+q.y,2.3,3.4),Color(0,r.randf(),.7,0),Color("4dffa0")])
            6:
                for q in [Vector2(-10,12),Vector2(-3,24),Vector2(5.5,37),Vector2(8,8),Vector2(1,40),Vector2(-7.4,38)]:lights.append([place(q.x,o+q.y,-.2,2.1),Color(1,r.randf(),.42,0),Color("fff0b8")])
            7:
                for q in [Vector4(11.2,6,3.6,6),Vector4(-9.6,9.4,4.4,7),Vector4(.2,8.8,1.6,3.6),Vector4(10.4,18.2,4,6),Vector4(-11,23,3.6,6),Vector4(12.2,29.8,3.2,5)]:lights.append([place(q.x,o+q.y,q.z,q.w),Color(0,r.randf(),.42,0),[Color("a050ff"),Color("4ad0ff"),Color("ff50b8")][int(q.w)%3]])
                lights.append([place(Map.CHASM.x,o+Map.CHASM.y,-4.,11.),Color(0,.4,.16,0),Color("6a2cff")])
            8:
                # Stars in their craters, and plankton under the surface.
                for q in [Vector4(-9.8,11.6,1.6,5.4),Vector4(-1.3,12.5,.9,3.2),Vector4(10.4,18.9,2.9,4.6),Vector4(-8.8,16.2,.4,2.6),Vector4(-10.2,26.4,1.9,3.6),Vector4(-9.3,41.4,1.9,3.8),Vector4(10.2,41.,1.7,5.6)]:lights.append([place(q.x,o+q.y,q.z,q.w),Color(0,r.randf(),.50,0),Color("ffb83e")])
                for k in 15:lights.append([place(r.randf_range(-11.5,11.5),o+2.+k*3.,-.1,r.randf_range(4.,8.)),Color(0,r.randf(),.11,0),Color("22e6cf")])
            9:
                lights.append([place(.6,o+44.,6.6,24.),Color(2,0.,.40,0),Color("ffd48a")])
                lights.append([place(.6,o+44.,6.6,24.),Color(2,.5,.40,0),Color("ffb98a")])
                lights.append([place(10.8,o+16.8,1.9,4.6),Color(0,.3,.55,0),Color("ffc650")])
                for k in 9:lights.append([place(r.randf_range(-11.,11.),o+4.+k*3.4,r.randf_range(1.,4.5),r.randf_range(.8,1.7)),Color(0,r.randf(),.55,0),Color("fff0c8")])
            10:
                for q in [Vector4(-14.,11.4,3.4,13.),Vector4(14.2,15.4,3.8,14.),Vector4(-14.4,31.,3.6,13.)]:
                    lights.append([place(q.x,o+q.y,q.z,q.w),Color(0,r.randf(),.55,0),Color("ffb24a")])
                    lights.append([place(q.x,o+q.y,q.z,2.6),Color(0,r.randf(),.9,0),Color("ffe6a0")])
                for k in 10:lights.append([place(r.randf_range(-9.,9.),o+3.+k*4.,r.randf_range(1.,5.),r.randf_range(.5,1.1)),Color(0,r.randf(),.5,0),Color("ffe2a0")])
            11:
                # Embers along the burnt edge, and the candle that did it.
                for k in 16:lights.append([place(-13.+k*1.9,o+43.4+.9*sin(k*1.7),.5,r.randf_range(1.6,3.4)),Color(0,r.randf(),.6,0),Color("ff8a3a")])
                lights.append([place(15.2,o+6.4,3.4,12.),Color(0,.3,.55,0),Color("ffb24a")])
                lights.append([place(15.2,o+6.4,3.4,2.6),Color(0,.6,.9,0),Color("ffe6a0")])
    clouds.sort_custom(func(a,b):return a[0].origin.z<b[0].origin.z)
    pour(veil,clouds)
    pour(glow,lights)
    stones_key=""

# Buoys, islets, forts and lairs carry the state of their stage in colour.
func set_stones(story):
    var key=str([story.cleared,story.selected,ui.preview_stop,seas.keys(),ui.grade])
    if key==stones_key:return
    stones_key=key
    var lists=[[],[],[],[]]
    for s in seas:
        for j in 10:
            var i=s*10+j
            var p=stop(i)
            var at_hand=standing(story,i)
            var col=Color(LEAF,.35) if at_hand==2 else (Color(GOLD,1. if ui.grade==0 else .5) if at_hand==1 else Color(FADED,.15))
            if Coral.is_boss(i) and at_hand==0:col=Color(.78,.30,.28,.2)
            lists[stone_kind(i)].append([place(p.x,p.y,0.,1.),col,STONE[s]])
    for k in 4:pour(stones[k],lists[k])

# A stage on the tier the chart shows: 2 won, 1 open, 0 shut.
func standing(story,i):
    if story.won_at(ui.grade,i):return 2
    return int(story.can_sail(ui.grade,i))

func stone_kind(i):
    var j=i%10
    return 3 if Coral.is_boss(i) else (2 if j in [4,8] else (1 if j in [2,6] else 0))

func face_at(i):
    var p=stop(i)
    var k=stone_kind(i)
    return Vector3(p.x,[1.18,1.2,1.5,1.65][k],-p.y+(.1 if k==2 else 0.))

# --- running ---------------------------------------------------------------------
func _process(dt):
    var open=ui.g and ui.g.mode=="home" and ui.sheet=="chart"
    if open!=awake:
        if open:wake()
        else:rest()
    if not open:
        idle+=dt
        # Nothing of the chart stays in memory once a voyage begins.
        if ui.g and ui.g.mode=="play" and idle>.5:
            ui.atlas=null
            queue_free()
        return
    if not manual:step(dt)

func wake():
    awake=true
    idle=0.
    grip=-1
    var story=ui.g.dock.coral
    berth=story.selected
    berth_to=berth
    leg=1.
    seen_stop=ui.preview_stop
    seen_sea=ui.sea_index
    var unlocked=mini(MANY,int(story.cleared/10)+1)*L+2.5
    # A newly won sea opens before the reader's eyes.
    # The UI remembers how far, because the chart itself is freed during voyages.
    front=clampf(ui.get_meta("chart_front",unlocked),unlocked-L,unlocked)
    at=stop(clampi(story.selected,0,LAST)).y-1.
    show_stop(story.selected)
    at=goal
    goal=INF
    speed=0.
    zoom=1.16
    fit_view()
    view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    step(0.)

func rest():
    awake=false
    idle=0.
    grip=-1
    view.render_target_update_mode=SubViewport.UPDATE_DISABLED
    for i in seas.keys():leave_sea(i)
    calm_root(false)

# The port behind the chart is hidden, so its 3D pass can stop.
func calm_root(on):
    if get_viewport().disable_3d!=on:get_viewport().disable_3d=on

func fit_view():
    var size=Vector2(get_window().size)
    if size.x<8:size=ui.bounds
    var k=.85 if OS.has_feature("mobile") else 1.
    var want=Vector2i(size*k)
    if view.size!=want:view.size=want

func step(dt):
    clock+=dt
    fit_view()
    var story=ui.g.dock.coral
    calm_root(ui.modulate.a>.99)
    # Requests that arrived through the ordinary keys
    if ui.preview_stop!=seen_stop:
        seen_stop=ui.preview_stop
        if seen_stop<=story.cleared:set_course(seen_stop)
        if ui.sea_index==seen_sea and grip==-1:show_stop(seen_stop)
    if ui.sea_index!=seen_sea:
        seen_sea=ui.sea_index
        show_stop(ui.preview_stop if int(ui.preview_stop/10)==seen_sea else seen_sea*10+5)
    glide(dt)
    zoom=lerpf(zoom,1.,1.-exp(-dt*3.6))
    var unlocked=mini(MANY,int(story.cleared/10)+1)*L+2.5
    if front<unlocked:
        front=minf(unlocked,front+dt*17.)
        if front>=unlocked:stale=true
    aim()
    var lo=clampi(int((at-18.)/L),0,MANY-1)
    var hi=clampi(int((at+reach())/L),0,MANY-1)
    for i in seas.keys():
        if i<lo or i>hi:leave_sea(i)
    for i in range(lo,hi+1):
        if not seas.has(i):enter_sea(i)
    if stale:dress()
    set_stones(story)
    sail(dt)
    for i in seas:play(i,seas[i])
    storm(dt)
    var tone=load_tone(at+14.)
    world.get_child(0).environment.background_color=tone
    ocean.position=Vector3(0,0,-(floorf(at/.9)*.9)-17.)
    var near=1.-smoothstep(.30,.52,absf((at+4.)/L-floorf((at+4.)/L)-.5))
    var z=clampi(int((at+4.)/L),0,MANY-1)
    var look=[Vector4(0,0,0,.25),Vector4(0,0,0,.5),Vector4(1,0,0,0),Vector4(0,1,0,0),Vector4(0,0,1,0),Vector4(0,0,0,.7),Vector4(0,0,0,.9),Vector4(0,0,0,1),Vector4(0,0,.35,.9),Vector4(0,0,0,.6),Vector4(0,0,0,.55),Vector4(0,0,0,.4)][z]*near
    mats.weather.set_shader_parameter("cast",look)
    every("clock",clock)
    every("focus",at)
    every("bolt",flash)
    mats.puff.set_shader_parameter("front",front)
    ui.set_meta("chart_front",front)
    lane_mat.set_shader_parameter("done",measure(mini(story.cleared,LAST)*STEP))
    var q=stop(clampi(ui.preview_stop,0,LAST))
    pillar.position=Vector3(q.x,0,-q.y)
    pillar.visible=seas.has(int(ui.preview_stop/10))
    mats.pillar.set_shader_parameter("tint",GOLD if standing(story,clampi(ui.preview_stop,0,LAST)) else Color("d6c8ab"))

func load_tone(d):
    var c=[Color("c8f0f6"),Color("b4dfc4"),Color("46527e"),Color("e4f6fc"),Color("8a3a28"),Color("7f9d90"),Color("ffe6b0"),Color("3a1c68"),Color("12304e"),Color("c79ac0"),Color("5a3c26"),Color("dcc08a")]
    var u=clampf(d/L-.5,0.,MANY-1.001)
    return c[int(u)].lerp(c[int(u)+1],smoothstep(.3,.7,u-int(u)))

# The bottom shelf covers a quarter of the screen, so the focus rides a little high.
func aim():
    var dist=11.7*zoom/tan(deg_to_rad(cam.fov*.5))
    var p=deg_to_rad(PITCH)
    var look=Vector3(0,0,-at+1.6)
    cam.position=look+Vector3(0,sin(p),cos(p))*dist
    cam.rotation=Vector3(-p,0,0)

# How far ahead the top edge of the screen looks. Past sixty units haze hides everything.
func reach():
    var up=atan(tan(deg_to_rad(cam.fov*.5))*view.size.y/maxf(1.,view.size.x))
    var p=deg_to_rad(PITCH)
    var tall=sin(p)*11.7*zoom/tan(deg_to_rad(cam.fov*.5))
    return minf(60.,tall/tan(maxf(.12,p-up))-tall/tan(p)-1.6)

func glide(dt):
    if grip!=-1:
        if dt>0.:speed=clampf(lerpf(speed,pull/dt,.45),-85.,85.)
        pull=0.
        return
    if goal!=INF:
        at=lerpf(at,goal,1.-exp(-dt*5.))
        if absf(at-goal)<.05:goal=INF
        speed=0.
        return
    at+=speed*dt
    speed*=exp(-dt*3.1)
    # Drift to a restful view of one sea once the fling has died down.
    if absf(speed)<9.:
        var home=clampi(int(at/L),0,MANY-1)*L+REST
        var to=clampf(at,home-SLACK,home+SLACK)
        at=lerpf(at,to,1.-exp(-dt*3.4))
    at=clampf(at,REST-SLACK-2.,(MANY-1)*L+REST+SLACK+2.)
    note_sea()

func note_sea():
    var here=clampi(int(at/L),0,MANY-1)
    if here!=ui.sea_index:
        ui.sea_index=here
        seen_sea=here

func show_stop(i):
    var s=int(i/10)*L+REST
    var p=stop(clampi(i,0,LAST))
    # Keep the whole sea in view unless the stop hides under the shelf or the title.
    goal=clampf(at,s-5.,s+5.)
    if p.y-goal< -8.:goal=p.y+8.
    if i%10==9:goal=s+5.
    goal=clampf(goal,s-SLACK+.5,s+SLACK-.5)

func set_course(i):
    if is_equal_approx(berth_to,i):return
    berth_from=berth
    berth_to=float(i)
    leg=0.
    leg_time=clampf(.75+.26*absf(berth_to-berth_from),.9,3.2)

func side_of(i):
    # Moor on the side the lane does not use.
    var here=stop(i)
    var on=along(minf(i+.3,float(LAST))).x-here.x
    var before=along(maxf(i-.3,0.)).x-here.x
    var s=-1. if on+before>0. else 1.
    if absf(here.x+s*2.6)>9.2:s=-s
    return s

func sail(dt):
    var g=ui.g
    var port=g.dock
    var id=g.studio.hull_name(port.hull,port.tiers[port.hull])
    if id!=ship_name:
        ship_name=id
        ship.mesh=mesh_of(id)
        g.craft.still(g,ship,id)
        var b=ship.mesh.get_aabb()
        ship.scale=Vector3.ONE*4.2/maxf(6.,b.size.x)
        var cloth=ui.Trim.color_of(0,port.skin)
        mats.ship.set_shader_parameter("dye",Color(cloth,1. if port.skin else 0.))
    var was=ship.position
    if leg<1.:
        leg=minf(1.,leg+dt/leg_time)
        berth=lerpf(berth_from,berth_to,leg*leg*(3.-2.*leg))
    var i=int(roundf(berth_to))
    var out=smoothstep(0.,.16,leg)*(1.-smoothstep(.80,1.,leg)) if leg<1. else 0.
    var p=along(berth)
    var moor=clampi(int(roundf(berth_from if leg<.5 else berth_to)),0,LAST)
    var side=side_of(moor)
    var boss=1.35 if Coral.is_boss(moor) else 1.
    var off=Vector2(side*2.35*boss,-.85)*(1.-out)
    ship.position=Vector3(p.x+off.x,.02+.05*sin(clock*1.6),-(p.y+off.y))
    var want=.42 if side>0. else PI-.42
    if out>.02:
        var ahead=along(berth+.05*signf(berth_to-berth_from))-along(berth-.05*signf(berth_to-berth_from))
        if ahead.length()>.001:want=lerp_angle(want,atan2(ahead.y,ahead.x),smoothstep(0.,.5,out))
    heading=lerp_angle(heading,want,1.-exp(-dt*7.)) if dt>0. else want
    ship.rotation=Vector3(.05*sin(clock*1.3),heading,.04*sin(clock*1.7))
    way=lerpf(way,out,1.-exp(-dt*6.))
    mats.sea.set_shader_parameter("vessel",Vector4(ship.position.x,-ship.position.z,cos(heading),sin(heading)))
    mats.sea.set_shader_parameter("way",way)
    ship.visible=seas.has(clampi(int(-ship.position.z/L),0,MANY-1))
    # The view follows a long passage.
    if leg<1. and grip==-1 and goal==INF and int(berth/10)!=ui.sea_index and was!=ship.position:
        pass

# Everything that breathes in one sea.
func play(i,cast):
    var o=i*L
    var t=clock
    if cast.has("gulls"):
        var list=[]
        for k in 9:
            var a=t*(.26+.03*(k%3))+(k%3)*2.+int(k/3)*.40*(1. if k%2 else 1.15)
            var c=Vector2([-7.,6.,0.][k%3],o+[11.,20.,33.][k%3])
            var r=3.4+[0.,.95,-.8][int(k/3)]
            list.append([place(c.x+cos(a)*r,c.y+sin(a)*r*.8,5.2+.5*sin(t*.8+k),.80,a+PI*.5),Color(k*.13,0,0,0)])
        pour(cast.gulls,list)
    for b in cast.boats:
        var u=.5-.5*cos(t*.10+b[1].x)
        var dir=(b[2]-b[1])*signf(sin(t*.10+b[1].x)+.0001)
        var p=b[1].lerp(b[2],u)
        b[0].position=Vector3(p.x,.02+.03*sin(t*2.),-p.y)
        b[0].rotation.y=lerp_angle(b[0].rotation.y,atan2(dir.y,dir.x),.05) if cast.born<t-.1 else atan2(dir.y,dir.x)
    if cast.has("fish"):
        for k in cast.fish.size():
            var u=fract(t*.19+k*.16)
            var n=cast.fish[k]
            var c=[Vector2(8.6,24.4),Vector2(7.4,23.6)][k] if i==0 else Vector2(3.8,14.4)
            var j=(u-.5)*2.
            n.visible=u<.62
            var q=u/.62
            n.position=Vector3(c.x-3.6*q,-1.+2.6*sin(q*PI),-(o+c.y))
            n.rotation=Vector3(0,PI,-1.*cos(q*PI))
            j=j
    if cast.has("fins"):
        var list=[]
        for k in 5:
            var a=t*.62+k*TAU/5.
            list.append([place(2.6+cos(a)*3.9,o+40.9+sin(a)*2.9,.02+.08*sin(t*2.+k),1.15,a+PI*.5),Color.WHITE])
        for k in 3:
            var a=-t*.5+k*TAU/3.
            list.append([place(6.+cos(a)*1.7,o+22.6+4.4+sin(a)*1.4,.02,.8,a-PI*.5),Color.WHITE])
        pour(cast.fins,list)
    var boss=cast.get("boss")
    match i:
        0:
            boss.position.y=.04*sin(t*1.5)
            boss.rotation.z=.04*sin(t*1.2)
        1:
            # Breach: up, over, and gone again.
            var u=fract(t*.13+.30)
            var q=u/.46
            boss.visible=q<1.
            boss.position=Vector3(2.6-3.2+6.4*q,-2.6+5.2*sin(q*PI),-(o+41.))
            boss.rotation=Vector3(0,-.25,.95*cos(q*PI))
            cast.whale.position.y=-.32+.22*sin(t*.7)
            cast.whale.position.x=-2.6+.6*sin(t*.12)
        2:
            boss.position.y=-2.7+.35*sin(t*.8)
            boss.rotation.y=-1.25+.25*sin(t*.4)
        3:
            boss.position.y=.1+.35*sin(t*.9)
            boss.rotation=Vector3(0,-.75+.16*sin(t*.5),.48+.10*sin(t*.9+.6))
            for k in 2:cast.coils[k].position.y=-.35+.35*sin(t*.9-1.-k)
        4:
            var a=t*.42
            boss.position=Vector3(1.4+cos(a)*6.,7.6+.6*sin(t*.9),-(o+34.6+sin(a)*3.6))
            boss.rotation=Vector3(.30*cos(a)*0.+.22,a+PI*.5,0)
        5:
            boss.position=Vector3(1.8+.9*sin(t*.22),.12+.10*sin(t*1.1),-(o+41.8))
            boss.rotation=Vector3(.05*sin(t*.9),2.75+.08*sin(t*.22),.03*sin(t*1.2))
        6:
            boss.position.y=-.15+.22*sin(t*.8)
            boss.rotation.y=-1.3+.2*sin(t*.4)
        7:
            boss.position.y=.4+.5*sin(t*.7)
            boss.rotation=Vector3(0,-.95+.14*sin(t*.45),.62+.08*sin(t*.7+.5))
            for k in 3:cast.coils[k].position.y=-.9+.45*sin(t*.7-1.1*k)
        8:
            boss.position.y=-.12+.14*sin(t*.7)
            boss.rotation=Vector3(.03*sin(t*.9),-2.5+.16*sin(t*.3),.03*sin(t*.7))
            cast.queen.position.y=.25+.30*sin(t*1.1)
            cast.queen.rotation.y=-1.1+.25*sin(t*.35)
            cast.queen.scale=Vector3(1.-.05*sin(t*1.9),1.+.07*sin(t*1.9),1.-.05*sin(t*1.9))*.62
            var turn=floorf(t/3.2)
            var u=(t-turn*3.2)/1.15
            cast.star.visible=u<1.
            var foot=Vector3(fract(turn*.618)*18.-9.,0,-o-6.-fract(turn*.377)*34.)
            cast.star.position=foot+Vector3(7.,11.,-4.)*(1.-u)
            cast.star.basis=Basis(Quaternion(Vector3.UP,Vector3(7.,11.,-4.).normalized())).scaled(Vector3.ONE*.5)
        9:
            boss.position.y=.22*sin(t*.8)
            boss.rotation=Vector3(0,.12*sin(t*.35),.02*sin(t*.6))
            cast.guard.position.y=.06*sin(t*1.3)
            cast.guard.rotation.y=-.9+.22*sin(t*.4)
            cast.owl.position=Vector3(7.6+1.8*sin(t*.3),2.4+.3*sin(t*1.7),-o-31.-1.2*cos(t*.3))
            cast.owl.rotation.y=.5*cos(t*.3)+.4
        10:
            # The fingers come down to the water, think, and draw back.
            boss.position.y=.25+.35*sin(t*.55)+.10*sin(t*2.1)
            boss.rotation=Vector3(.02*sin(t*.5),-PI*.5+.05*sin(t*.4),0.)
            cast.guard.position.y=.05+.04*sin(t*1.1)
            var lap=t*.16
            cast.tin.position=Vector3(5.4+1.7*cos(lap),.03*sin(t*2.),-(o+22.6+2.1*sin(lap)))
            cast.tin.rotation.y=-atan2(-2.1*cos(lap),-1.7*sin(lap))*-1.
            cast.key.rotation.x=t*2.4
            for k in 3:
                var u=fract(t*.021+k/3.)
                cast.papers[k].position=Vector3(-3.4+1.4*sin(u*9.+k)+k*.8,.05*sin(t*1.7+k),-(o+4.+u*30.))
                cast.papers[k].rotation=Vector3(.10*sin(t*1.3+k),PI*.5-.45*cos(u*9.+k),0.)
                cast.papers[k].scale=Vector3.ONE*.36*smoothstep(0.,.05,u)*smoothstep(1.,.95,u)+Vector3.ONE*.001
            cast.moth.position=Vector3(-4.+3.*sin(t*.5),1.6+.4*sin(t*2.3),-(o+12.+3.*cos(t*.37)))
            cast.moth.rotation.y=t*.5
            cast.moth.scale=Vector3(1.,1.,.45+.55*absf(sin(t*7.)))*.40
        11:
            boss.position.y=.04*sin(t*1.1)
            boss.rotation=Vector3(.02*sin(t*.7),-PI*.5+.10*sin(t*.35),.015*sin(t*.9))
            # A drawing most of the time; now and then it remembers that it was meant to be a monster.
            var wake_=smoothstep(.35,.75,sin(t*.42))
            cast.guard.scale=Vector3(1.,lerpf(.06,1.,wake_),1.)*.58
            cast.guard.position.y=.03+.10*sin(t*1.3)*wake_
            cast.guard.rotation.y=-1.0+.10*sin(t*.5)
            var line=t*.21
            cast.pen.position=Vector3(3.2+2.6*sin(line)+.16*sin(t*9.),.05+.10*absf(sin(t*11.)),-(o+30.+1.9*sin(line*2.)))
            cast.pen.rotation=Vector3(-.20+.05*sin(t*9.),.4,-.34+.06*sin(t*7.))
            var lap=t*.13
            cast.glider.position=Vector3(2.4+4.4*cos(lap),.03*sin(t*2.),-(o+9.4+2.2*sin(lap)))
            cast.glider.rotation.y=atan2(2.2*cos(lap),-4.4*sin(lap))
            cast.kite.position=cast.glider.position+Vector3(.9*sin(lap),2.1+.18*sin(t*1.9),-.9)
            cast.kite.rotation=Vector3(.16*sin(t*2.3),cast.glider.rotation.y,.30)

func fract(x):return x-floorf(x)

func storm(dt):
    flash=maxf(0.,flash-dt*3.2)
    bolt_node.visible=flash>.35 and fract(flash*7.)>.25
    if not seas.has(2):return
    next_bolt-=dt
    if next_bolt>0.:return
    next_bolt=rng.randf_range(1.8,4.6)
    flash=1.
    var foot=Vector3([-10.6,10.6,9.4,-11.,6.8,-6.2][rng.randi()%6],0,-2.*L-rng.randf_range(10,42))
    var m=bolt_node.mesh
    m.clear_surfaces()
    m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    strike(m,foot+Vector3(rng.randf_range(-2,2),13,-2),foot,.17,7)
    m.surface_end()

func strike(m,a,b,w,n):
    var p=a
    for i in n:
        var q=a.lerp(b,(i+1.)/n)
        if i<n-1:q+=Vector3(rng.randf_range(-.9,.9),0,0)
        var s=Vector3(w*(1.-.6*i/n),0,0)
        for v in [p-s,p+s,q+s,p-s,q+s,q-s]:m.surface_add_vertex(v)
        if i==2 and w>.1:strike(m,q,q+Vector3(2.4*(1. if rng.randf()>.5 else -1.),-4,0),.07,4)
        p=q

# --- touch ------------------------------------------------------------------------
# Returns true when the chart keeps the event for itself.
func touch(idx,p,pressed):
    if pressed:
        if grip!=-1:return true
        if p.y>shelf_top()-20.:return false
        grip=idx
        grip_at=p
        grip_last=p
        dragged=false
        # Only while it can be seen: a stray thumb at the edge must not cross the sea.
        scrub=ui.g.clock-rail_seen<1.4 and rail().grow_individual(22,16,30,16).has_point(p)
        speed=0.
        pull=0.
        goal=INF
        if scrub:slide(p)
        return scrub
    if idx!=grip:return grip!=-1
    grip=-1
    if scrub:
        scrub=false
        show_stop(ui.sea_index*10+5)
        return true
    return dragged

func drag(idx,p):
    if idx!=grip:return
    if scrub:
        slide(p)
        return
    if not dragged:
        if p.distance_to(grip_at)<14.:return
        dragged=true
        ui.held_id=-1
        grip_last=p
        return
    var move=(p.y-grip_last.y)*.0405
    grip_last=p
    at=clampf(at+move,REST-SLACK-3.,(MANY-1)*L+REST+SLACK+3.)
    pull+=move
    note_sea()

func slide(p):
    var r=rail()
    var u=1.-clampf((p.y-r.position.y)/r.size.y,0.,1.)
    at=REST+u*(MANY-1)*L
    rail_seen=ui.g.clock
    note_sea()

func rail():
    return Rect2(ui.bounds.x-36,ui.roof+maxf(292.,ui.bounds.y*.19),4,ui.bounds.y*.36)

func shelf_top():
    return ui.bounds.y-ui.sill-382.

# --- ink over the picture -----------------------------------------------------------
func seat(v):
    # From the chart's world to interface coordinates.
    return cam.unproject_position(v)*ui.bounds/Vector2(view.size)

func paint(story):
    var b=ui.bounds
    ui.buttons.clear()
    if not awake:
        _process(0.)
    ui.draw_rect(Rect2(-4,-80,b.x+8,b.y+200),load_tone(at+20.).darkened(.25))
    ui.draw_texture_rect(view.get_texture(),Rect2(Vector2.ZERO,b),false,TIER_LIGHT[ui.grade])
    if ui.grade:ui.draw_rect(Rect2(Vector2.ZERO,b),TIER_MIST[ui.grade])
    ui.afloat=true
    for i in stops_in_view():numeral(i,story)
    ui.afloat=false
    part_targets()
    title(story)
    tier_row(story)
    compass(story)
    if ui.star_page:star_shelf(story)
    else:shelf(story)

func stops_in_view():
    var list=[]
    for s in seas:
        for j in 10:
            var i=s*10+j
            var p=seat(face_at(i))
            if p.y>ui.roof+300. and p.y<shelf_top()+4. and p.x>8. and p.x<ui.bounds.x-8.:list.append(i)
    # Near stops last, so their taps win over those behind.
    list.sort()
    list.reverse()
    return list

func numeral(i,story):
    var p=seat(face_at(i))
    var boss=Coral.is_boss(i)
    var r=seat(face_at(i)+Vector3(1.18 if boss else .86,0,0)).x-p.x
    var chosen=i==ui.preview_stop
    var state=standing(story,i)
    var done=state==2
    # On the higher tiers all ten stages of a sea open together, so none of them is "the next".
    var now=ui.grade==0 and state==1
    var fog=smoothstep(0.,1.,(stop(i).y-front)/3.)
    var beat=.5+.5*sin(ui.g.clock*4.)
    # The one that is looked at: a helm turns behind it.
    if chosen:
        ui.turn_to(p,0. if ui.calm() else ui.g.clock*.35)
        ui.stamp("wheel",Vector2.ZERO,r*(4.1 if boss else 4.3),Color.WHITE if state else Color(.66,.72,.80))
        ui.turn_to(Vector2.ZERO)
        var tip=p-Vector2(0,r*1.95+(16. if boss else 6.)+7.*beat)
        ui.draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(-13,-17),tip+Vector2(0,-11),tip+Vector2(13,-17)]),GOLD if state else Color("dfe9f2"))
    elif now:
        var u=fract(ui.g.clock*.7)
        ui.draw_arc(p,r*(1.3+.5*u),0,TAU,40,Color(GOLD,.8*(1.-u)),3.,true)
    # A brass porthole when it can be sailed, iron when not. Rulers have the mouth of a gun. Won: green wax. A ruler still up: red wax.
    var metal=Color(1,1,1).lerp(Color(.62,.72,.82),.5*fog) if state else Color(.50,.57,.66)
    if boss:ui.stamp("muzzle",p,r*2.95,metal)
    else:ui.stamp("hole",p,r*2.5,metal)
    if done:ui.stamp("seal",p,r*(1.72 if boss else 1.98),Color("58b83c"))
    elif boss:ui.stamp("seal",p,r*1.72,Color("cf3a22") if state else Color("7a3530"))
    var ink=Color("fff6dd") if state else Color("b9c8d3")
    var sz=maxi(18,roundi(r*(.98 if not boss else .92)))
    ui.bold(str(i+1),p-Vector2(0,1),r*1.75,sz,GOLD if now and not boss else ink,Color("143a0c") if done else Color(.02,.07,.10,.9))
    if done:
        # The stars of this tier, under the number.
        var s=clampf(r*.36,8.5,14.)
        var bits=story.star_bits(ui.grade,i)
        var low=p+Vector2(0,r*1.22)
        ui.strip_of("tar_s",Rect2(low-Vector2(s*4.2,s*1.45),Vector2(s*8.4,s*2.9)))
        for k in 3:ui.star(low+Vector2((k-1)*s*2.15,0),s,bits>>k&1==1)
    if state==0 and (chosen or boss):ui.paint_art("lock",p+Vector2(r*.92,r*.82),clampf(r*.95,24.,38.))
    var pad=maxf(46.,r*1.25)
    # A large stage close under the tabs gives way to them.
    var top=maxf(p.y-pad,ui.roof+256.)
    if p.y<shelf_top()+4.:ui.buttons.append([Rect2(p.x-pad,top,pad*2.,p.y+pad-top),"stop"+str(i)])

# Neighbours far up the chart crowd together. Each keeps its own half of the water between.
func part_targets():
    var list=ui.buttons
    for i in list.size():
        for j in i:
            var a=list[i][0]
            var c=list[j][0]
            var cut=a.intersection(c)
            if not cut.has_area():continue
            var axis=0 if cut.size.x<cut.size.y else 1
            var low=a if a.get_center()[axis]<c.get_center()[axis] else c
            var half=cut.size[axis]*.5
            var small=low
            small.size[axis]-=half
            var big=c if low==a else a
            big.position[axis]+=half
            big.size[axis]-=half
            list[i][0]=small if low==a else big
            list[j][0]=big if low==a else small

func title(story):
    var b=ui.bounds
    var s=ui.sea_index
    ui.shade_on(ui,Rect2(-4,-80,b.x+8,390+ui.roof),Color(TIER_DARK[ui.grade],.86),false)
    ui.shade_on(ui,Rect2(-4,-80,b.x+8,340+ui.roof),Color(TIER_DARK[ui.grade],.66),false)
    # Which sea it is and its name. How to open it is said only while it is shut.
    ui.text_at("Hải vực %d / %d"%[s+1,MANY],Vector2(b.x*.5,ui.roof+48),20,GOLD)
    var wide=minf(b.x-250.,ui.serif.get_string_size(ui.loc(Coral.BOOK.SEAS[s]),HORIZONTAL_ALIGNMENT_LEFT,-1,46).x)
    ui.cloth(Rect2(b.x*.5-wide*.5-26.,ui.roof+60,wide+52.,64))
    ui.bold(Coral.BOOK.SEAS[s],Vector2(b.x*.5,ui.roof+91),b.x-250.,46,Color("fff1cf"),Color(.02,.07,.10,.85))
    if s*10>story.cleared:
        ui.text_at("Đánh bại %s để mở vùng này"%Coral.BOOK.BOSSES[s-1],Vector2(b.x*.5,ui.roof+136),20,Color("fff1cf"))
    for i in [-1,1]:
        if s+i<0 or s+i>=MANY:continue
        var p=Vector2(b.x*.5+i*(b.x*.5-50.),ui.roof+88)
        var box=Rect2(p-Vector2(44,44),Vector2(88,88))
        var down=2. if ui.press_of(box) else 0.
        ui.draw_polyline(PackedVector2Array([p+Vector2(-8*i+down,-17),p+Vector2(9*i+down,0),p+Vector2(-8*i+down,17)]),Color("ffe3a8"),5.,true)
        ui.buttons.append([box,"shop_prevsea" if i<0 else "shop_nextsea"])

# Three tiers of the same sea, and the chest its stars fill.
func tier_row(story):
    var left=ui.col_l()
    var s=ui.sea_index
    var y=ui.roof+166.
    var w=(ui.col_r()-left-164.)/3.
    # The tiers arrive with the first sea that is won.
    var tiers=story.cleared>=10 or ui.grade>0
    if tiers:ui.board(Rect2(left,y,w*3.,88),1.)
    for k in (3 if tiers else 0):
        var box=Rect2(left+w*k,y,w,88)
        var on=k==ui.grade
        var mid=box.get_center()
        var ink=TIER_INK[k]
        var open=story.grade_open(k,s)
        if on:
            ui.slip_for(box.grow_individual(3,0,3,0),Coral.GRADES[k])
        elif ui.press_of(box):ui.board(box.grow(-5),(.10)*6.)
        ui.bold(Coral.GRADES[k],mid-Vector2(0,15 if on or not open else 0),w-34,22,[ui.QUILL,Color("8a3a0c"),Color("5a1f86")][k] if on else Color(ink,.85))
        if open and on:
            ui.star(mid+Vector2(-27,18),9.,true)
            ui.text_at("%d/30"%story.sea_stars(k,s),mid+Vector2(-12,18),18,ui.QUILL,-1,0)
        elif not open:ui.paint_art("lock",mid+Vector2(0,18),30,Color(1,1,1,1. if on else .7))
        ui.buttons.append([box,"shop_bar"+str(k)])
    var chest=Rect2(ui.col_r()-154,y,154,88)
    var waiting=story.chests_waiting(ui.grade,s)
    ui.board(chest,1.)
    if ui.press_of(chest) or ui.star_page:ui.board(chest.grow(-5),(.12)*6.)
    var seat_at=Vector2(chest.position.x+46,chest.get_center().y)
    if waiting:
        ui.draw_texture_rect(ui.tex("glow"),Rect2(seat_at-Vector2.ONE*58,Vector2.ONE*116),false,Color(1.,.78,.35,.55+.25*sin(ui.g.clock*4.)))
    ui.paint_art("chest0",seat_at,62.)
    var taken=range(3).filter(func(k):return story.chest_taken(ui.grade,s,k)).size()
    ui.bold("%d/3"%taken,Vector2(chest.position.x+110,chest.get_center().y),60,24,Color("fff1cf"))
    if waiting:ui.new_dot(Vector2(chest.end.x-12,chest.position.y+12))
    ui.buttons.append([chest,"shop_stars"])

# A slim line of the whole voyage. Slide a thumb along it to travel.
# At rest it is gone: the arrows and the chart itself lead on.
var rail_seen=-9.
var rail_at=INF
func compass(story):
    var now=ui.g.clock
    if absf(at-rail_at)>.02 or rail_seen>now:rail_seen=now
    rail_at=at
    var gone=smoothstep(.9,1.4,now-rail_seen)
    if gone>=1.:return
    ui.draw_set_transform(Vector2(44.*gone,0))
    rail_face(story)
    ui.draw_set_transform(Vector2.ZERO)
func rail_face(story):
    var r=rail()
    var x=r.get_center().x
    # A groove with a brass nail for every sea.
    ui.draw_line(Vector2(x,r.position.y-6.),Vector2(x,r.end.y+6.),Color(.06,.035,.02,.88),13.,true)
    ui.draw_line(Vector2(x+3.5,r.position.y-4.),Vector2(x+3.5,r.end.y+4.),Color(.50,.33,.18,.8),1.5,true)
    var reach=story.cleared/10. if ui.grade==0 else 0.
    ui.draw_line(Vector2(x,r.end.y),Vector2(x,r.end.y-r.size.y*minf(1.,reach/(MANY-1.))),GOLD,4.,true)
    for s in MANY:
        var p=Vector2(x,r.end.y-r.size.y*s/(MANY-1.))
        var open=s*10<=story.cleared if ui.grade==0 else story.grade_open(ui.grade,s)
        ui.stamp("nail" if s!=ui.sea_index else "knob",p,21. if s!=ui.sea_index else 34.,Color.WHITE if open else Color(.52,.60,.70))
    var here=clampf((at-REST)/((MANY-1)*L),0.,1.)
    var m=Vector2(x,r.end.y-r.size.y*here)
    ui.draw_colored_polygon(PackedVector2Array([m+Vector2(-15,0),m+Vector2(-27,-9),m+Vector2(-27,9)]),Color("fff1cf"))

func shelf_frame():
    var b=ui.bounds
    var y=shelf_top()
    ui.compass_frame(Rect2(0,y,b.x,b.y-y+90.))
    if ui.grade:ui.shade_on(ui,Rect2(0,y+4,b.x,190),Color(TIER_DARK[ui.grade].lightened(.06),.85),false)

func shelf(story):
    var y=shelf_top()
    var i=ui.preview_stop
    var grade=ui.grade
    var info=Coral.ROUTES[i]
    var left=ui.col_l()
    var right=ui.col_r()
    var at_hand=standing(story,i)
    shelf_frame()
    # The stone on the chart shows whether it is open or won. Here: its name, how strong the foe is, what it pays.
    ui.bold("%02d"%(i+1),Vector2(left,y+28),90,50 if i<99 else 38,GOLD if grade==0 else TIER_INK[grade],Color(0,0,0,0),-1)
    ui.bold(info[0],Vector2(left+92,y+26),right-left-250.,35,Color("fff6e2"),Color(0,0,0,0),-1)
    ui.text_at("Địch cấp %d"%(i+1+Coral.GRADE_LEVEL[grade]),Vector2(right,y+27),20,Color("fff6e2") if grade==0 else TIER_INK[grade],1,0)
    if grade==2:
        for k in 2:ui.fit(Coral.NIGHT_RULE[k],Vector2(left+92,y+60+k*25),right-left-92.,19,TIER_INK[2],-1)
    var row=y+(140. if grade==2 else 108.)
    var two=left+300.
    var won=at_hand==2
    ui.paint_art("gun"+str(Coral.focus(i)),Vector2(left+34,row),64)
    ui.paint_art("gem" if grade else ("chest1" if won else "chest0"),Vector2(two+22,row),50 if grade else 54)
    fact("Bản vẽ",ui.Kit.GUN[Coral.focus(i)],left+78,row,200.)
    var gift=story.gift(i).split("  ·  ") if grade==0 else PackedStringArray(["+%d kim cương"%Coral.grade_gems(grade,i)])
    var pay=GOLD if not won else Color("b3a283")
    if gift.size()>1:
        ui.fit(gift[0],Vector2(two+58,row-13),right-two-58.,20,pay,-1)
        ui.fit(gift[1],Vector2(two+58,row+13),right-two-58.,20,pay,-1)
    else:fact("Đã nhận" if won else "Thắng lần đầu",gift[0],two+58,row,right-two-58.,pay)
    # Three stars, each with what it asks.
    var bits=story.star_bits(grade,i)
    var mid=row+(68. if grade==2 else 76.)
    for k in 3:
        var got=bits>>k&1==1
        var x=left+(right-left)*[0.,.25,.65][k]
        ui.star(Vector2(x+24,mid),14.,got)
        ui.fit(Coral.STAR[k],Vector2(x+45,mid),(right-left)*[.25,.40,.35][k]-52.,19,Color("fff1cf") if got else Color("b3a283"),-1)
    var h=92.
    var by=y+242.
    ui.chevron(Rect2(left,by,92,h))
    var main=Rect2(left+104,by,right-left-104,h)
    if at_hand and grade==0:
        ui.bold("Chọn ải %02d"%(i+1),ui.solid_button(main,"gold","route"),main.size.x-40,32,Color("4a2505"))
    elif at_hand:
        var c=ui.solid_button(main,"gold","shop_depart")
        ui.bold("Ra khơi",c-Vector2(0,14),main.size.x-40,32,Color("4a2505"))
        ui.fit(["","Tinh anh  ·  Ải %02d","Ác mộng  ·  Ải %02d"][grade]%(i+1),c+Vector2(0,23),main.size.x-40,20,Color("532a06"))
    else:
        ui.board(main,(.05)*6.)
        ui.paint_art("lock",Vector2(main.position.x+44,main.get_center().y),46)
        if grade==0:ui.fit("Cần qua ải %02d"%i,main.get_center()+Vector2(20,0),main.size.x-110,24,Color("e6dcc4"))
        else:
            ui.fit(Coral.GRADE_LOCK[grade],main.get_center()+Vector2(28,0),main.size.x-180,21,Color("e6dcc4"))
            ui.text_at("%d/10"%story.sea_wins(grade-1,int(i/10)),Vector2(main.end.x-18,main.get_center().y),20,GOLD,1,0)

# The three chests of this sea on this tier, in the place of the stage card.
func star_shelf(story):
    var y=shelf_top()
    var left=ui.col_l()
    var right=ui.col_r()
    var s=ui.sea_index
    var have=story.sea_stars(ui.grade,s)
    shelf_frame()
    ui.bold("Rương sao",Vector2(left,y+24),300,35,Color("fff6e2"),Color(0,0,0,0),-1)
    ui.fit(Coral.GRADES[ui.grade],Vector2(left,y+62),300,20,TIER_INK[ui.grade],-1)
    ui.star(Vector2(right-110,y+30),17.,true)
    ui.bold("%d/30"%have,Vector2(right,y+31),88,30,GOLD,Color(0,0,0,0),1)
    # One line of thirty stars with a chest at every ten.
    var a=left+10.
    var span=right-left-70.
    var bar=Rect2(a,y+112,span,12)
    ui.groove(bar,have/30.,GOLD)
    for k in 3:
        var p=Vector2(a+span*(k+1)/3.,y+118)
        var prize=Coral.CHEST[ui.grade][k]
        var taken=story.chest_taken(ui.grade,s,k)
        var ready=story.chest_ready(ui.grade,s,k)
        if ready:ui.draw_texture_rect(ui.tex("glow"),Rect2(p-Vector2.ONE*64,Vector2.ONE*128),false,Color(1.,.78,.35,.6+.25*sin(ui.g.clock*4.)))
        ui.stamp("hole",p,78,Color.WHITE if ready or taken else Color(.62,.66,.70))
        ui.paint_art("chest1" if taken else "chest0",p,48,Color(1,1,1,1. if ready else .75))
        var row=y+176
        ui.paint_art("gem" if prize[0] else "coin",Vector2(p.x-26,row),30)
        ui.bold("+%d"%prize[1],Vector2(p.x-7,row),70,22,Color("b3a283") if taken else Color("fff6e2"),Color(0,0,0,0),-1)
        if taken:ui.text_at("Đã nhận",Vector2(p.x,row+30),18,LEAF,0,0)
        else:
            ui.star(Vector2(p.x-16,row+29),8.5,true)
            ui.text_at(str(10*(k+1)),Vector2(p.x-2,row+30),18,GOLD,-1,0)
    var by=y+242.
    ui.chevron(Rect2(left,by,92,92),"shop_stars")
    var main=Rect2(left+104,by,right-left-104,92)
    if story.chests_waiting(ui.grade,s):
        ui.bold("Mở rương",ui.solid_button(main,"gold","shop_unlock"),main.size.x-40,32,Color("4a2505"))
    else:
        ui.board(main,(.05)*6.)
        var left_over=range(3).filter(func(k):return not story.chest_taken(ui.grade,s,k))
        ui.fit("Đã mở hết rương của vùng này" if left_over.is_empty() else "Sao cho rương kế tiếp: %d/%d"%[have,10*(left_over[0]+1)],main.get_center(),main.size.x-40,22,Color("e6dcc4"))

func fact(label,value,x,y,w,col=Color("fff6e2")):
    # Two lines rather than small print
    if ui.font.get_string_size(ui.loc(value),HORIZONTAL_ALIGNMENT_LEFT,-1,20).x>w+16.:
        var cut=Lang.pieces(ui.loc(value))
        var words=cut[0]
        var half=ceili(words.size()*.5)
        ui.fit(cut[1].join(words.slice(0,half)),Vector2(x,y-13),w,20,col,-1)
        ui.fit(cut[1].join(words.slice(half)),Vector2(x,y+13),w,20,col,-1)
        return
    ui.text_at(label,Vector2(x,y-13),18,Color("b3a283"),-1,0)
    ui.fit(value,Vector2(x,y+13),w,20,col,-1)
