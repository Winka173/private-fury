extends RefCounted
var cargo=[]
var motes=preload("res://motes.gd").new()
var haven=preload("res://haven.gd").new()
var harbour_lit=false
# Foam of the twelve seas and how far it takes over from plain white. Lava throws up embers, not milk; on the chart every wake is a stroke of ink.
const FOAM=[Vector3(1.,1.,1.),Vector3(.95,1.,.92),Vector3(.80,.89,1.),Vector3(1.,1.,1.),Vector3(1.08,.52,.20),Vector3(.70,.96,.84),Vector3(.94,1.,1.),Vector3(.88,.70,1.08),Vector3(.72,1.05,1.02),Vector3(1.06,.96,.94),Vector3(.94,1.06,1.),Vector3(.115,.170,.400)]
const STAIN=[0.,.25,.35,0.,1.,.65,.15,.80,.55,.35,.30,1.]
var toned=-1
func tone(zone):
    if zone==toned:return
    toned=zone
    RenderingServer.global_shader_parameter_set("sea_foam",FOAM[zone])
    RenderingServer.global_shader_parameter_set("sea_stain",STAIN[zone])
var drift=[]
var tide=0.
var wave=0.
func clear():
    cargo.clear()
    drift.clear()
    harbour_lit=false

func merchant(g,origin,axis,span):
    var node=g.models.make("ship0",.53,true)
    g.add_child(node)
    g.props.append(node)
    var mat=node.material_override
    mat.set_shader_parameter("vessel",true)
    mat.set_shader_parameter("dye",Color("dcac5a"))
    mat.set_shader_parameter("treasure",true)
    for x in [-1.3,.73]:
        var box=g.models.make("cargo",.39)
        node.add_child(box)
        box.position=Vector3(x,.93,.25)
    cargo.append({"node":node,"origin":origin,"axis":axis,"span":span,"angle":cargo.size()*2.7,"foam":0.})

func port(g):
    if g.d.estate==0:return
    var c=g.home_center
    # The archipelago covers the far shore. Keep the central pier accessible.
    var pier=g.prop("home",c+Vector2(10.8,-.65),.45)
    pier.rotation.y=-.24
    g.prop("house4",c+Vector2(10.8,-.45),.62,.41)
    for i in 4:g.prop("cargo",c+Vector2(10.35-i*.21,1.6+i*.43),.37,.46)
    merchant(g,c+Vector2(7.7,5.7),Vector2(1.,.18).normalized(),3.3)
    if g.d.estate>=2:
        var site=c+Vector2(8.8,-5.15)
        g.prop("isle0_palma",site,.62)
        g.prop("house5",site,.95,.48)
        g.tides.lamps.append([site,4.25,true])
    if g.d.estate>=3:
        g.prop("isle0_village",c+Vector2(2.,-9.6),.73)
        for i in 3:g.prop("life_lamp",c+Vector2(9.7+i*.87,.3),.52,.48)

# Planks fly where hulls collide. Force runs from 0 to about 1.6. Called by feel.crash.
const SHEAF=26
var chips
var sheaf=0
var chips_at=-9.
func splinter(g,p,normal,force):
    if not is_instance_valid(chips):
        chips=MultiMeshInstance3D.new()
        var heap=MultiMesh.new()
        heap.transform_format=MultiMesh.TRANSFORM_3D
        heap.use_custom_data=true
        var stick=BoxMesh.new()
        stick.size=Vector3.ONE
        heap.mesh=stick
        heap.instance_count=SHEAF*4
        for i in heap.instance_count:heap.set_instance_custom_data(i,Color(-99.,0.,0.,0.))
        chips.multimesh=heap
        chips.custom_aabb=AABB(Vector3(-9999,-10,-9999),Vector3(19998,40,19998))
        chips.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        chips.material_override=ShaderMaterial.new()
        chips.material_override.shader=preload("res://splinters.gdshader")
        g.add_child(chips)
    var many=int(SHEAF*[.45,.7,1.,1.][g.d.quality]*clampf(.35+.7*force,.3,1.))
    for i in SHEAF:
        var j=sheaf*SHEAF+i
        chips.multimesh.set_instance_transform(j,Transform3D(Basis(),g.to3(p)))
        chips.multimesh.set_instance_custom_data(j,Color(g.clock if i<many else -99.,fposmod(p.x*3.1+p.y*1.7+i*.37,7.),force,normal.angle()))
    sheaf=(sheaf+1)%4
    chips_at=g.clock

func populate(g):
    if g.r.intro:return
    for j in range(1,g.lands.size(),5):
        var island=g.islands[j]
        var mid=Vector2(island[0],island[1])
        var dir=Vector2.from_angle(.73+j*2.4)
        var p=mid+dir*(island[2]+.47)
        for turn in 9:
            if not g.islands.any(func(a):return a[3]=="lobe" and p.distance_to(Vector2(a[0],a[1]))<a[2]+.9):break
            dir=dir.rotated(.7)
            p=mid+dir*(island[2]+.47)
        var wreck=g.prop("wreck_scarlet_0",p,.62)
        wreck.rotation=Vector3(.44,-dir.angle()+.86,-.27)
        var mast=g.prop("wreck_scarlet_fore",p-dir*.51,.51)
        mast.rotation=Vector3(1.27,-dir.angle()-.84,-.1)
        drift.append([wreck,mast,p])
    # Find lanes that clear islands for the whole crossing.
    for k in 128:
        var span=8.6 if k<24 else (6.1 if k<64 else 3.8)
        var axis=Vector2.from_angle(k*2.4)
        var origin=axis*(17.+2.*(k%6))
        var along=axis.orthogonal()
        var safe=true
        for b in cargo:
            if b.origin.distance_to(origin)<b.span+span+4.:
                safe=false
                break
        if not safe:continue
        for land in g.islands:
            var off=Vector2(land[0],land[1])-origin
            if (off-along*clampf(off.dot(along),-span,span)).length()<land[2]+3.6:
                safe=false
                break
        if safe:merchant(g,origin,along,span)
        if cargo.size()==3:break

func animate(g,home,dt):
    motes.update(g,home)
    tone(0 if home else int(g.r.zone))
    if home:haven.animate(g,dt)
    if home!=harbour_lit:
        harbour_lit=home
        haven.lanterns(g,home)
    tide=sin(g.clock*.081)*.23
    if is_instance_valid(chips):
        chips.visible=g.clock-chips_at<2.6 and g.clock>=chips_at
        chips.material_override.set_shader_parameter("clock",g.clock)
        chips.material_override.set_shader_parameter("night",g.tides.night)
    wave=(.16+.84*g.wildlife.rain)*(.61+.39*sin(g.clock*.31))
    g.models.ocean.set_shader_parameter("sea_state",Vector2(tide,wave))
    for item in drift:
        item[0].position.y=-.31+tide*.36
        item[1].position.y=-.26+tide*.36+.045*sin(g.clock*1.7+item[2].x)
    for b in cargo:
        b.angle+=dt*(.16 if home else .082)
        var w=b.angle
        var p=b.origin+b.axis*sin(w)*b.span+b.axis.orthogonal()*cos(w)*1.23
        var body=b.node
        body.visible=home or p.distance_squared_to(g.player.p)<1050.
        if not body.visible:continue
        var v=b.axis*cos(w)*b.span-b.axis.orthogonal()*sin(w)*1.23
        body.position=g.to3(p,.08+.052*sin(g.clock*1.65+w))
        body.rotation=Vector3(.067*cos(w+g.clock*1.7),-v.angle(),.045*sin(g.clock*1.28+w))
        body.material_override.set_shader_parameter("clock",g.clock)
        body.material_override.set_shader_parameter("night",g.tides.night)
        if not home and g.clock>b.foam:
            b.foam=g.clock+.25
            g.surface.stamp(p-v.normalized()*1.47,v.normalized(),1.13,.78,2.,.36)

func transition(g,b):
    var age=g.r.time-b.get("phase_at",-30.)
    if age<0. or age>1.85:return
    var zone=b.get("zone",g.r.zone)
    var node=b.node
    var u=clampf(age/1.85,0.,1.)
    var swell=sin(PI*u)
    var lift=swell*swell*(.76+.13*b.stage)
    var spin=sin(u*TAU)*swell
    match zone:
        0:
            node.rotation.x+=.26*spin
            node.rotation.y+=.18*lift
        1:
            node.position.y+=lift*1.48
            node.rotation.z+=spin*.85
        2:
            node.position.y+=lift*.87
            node.rotation.x+=spin*.29
        3:
            node.position.y+=lift*.55
            node.rotation.y+=spin*.68
        4:
            node.position.y+=lift*1.89
            node.rotation.x+=sin(u*TAU*2.)*swell*.36
        5:
            node.position.y-=lift*.57
            node.rotation.y-=spin*.32
        6:
            node.rotation.y+=lift*1.04
            node.position.y+=.48*spin
        7:
            node.position.y+=spin*1.1
            node.rotation.z+=lift*.53
        8:
            node.position.y+=lift*.5
            node.rotation.x+=spin*.16
        9:
            node.position.y+=lift*1.5
    if b.get("roared",-1)!=b.stage:
        b.roared=b.stage
        g.powder.at(g,"boss%d"%zone,b.p,-2.)
    if age>=b.get("next_surf",0.) or b.get("surf_phase",-1)!=b.stage:
        b.surf_phase=b.stage
        b.next_surf=age+.18
        for side in [-1.,1.]:
            var dir=Vector2.from_angle(b.dir+side*(1.24+u*.68))
            g.surface.stamp(b.p+dir*(1.3+2.4*u),dir,3.2,1.63,2.,swell*.87)

# Local mesh belongs to the view. No render object enters the campaign save.
func loose_line(g,b):
    var age=g.r.time-b.tear_at
    if not b.has("cord"):
        var line=MeshInstance3D.new()
        line.mesh=ImmediateMesh.new()
        line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var mat=StandardMaterial3D.new()
        mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.cull_mode=BaseMaterial3D.CULL_DISABLED
        mat.albedo_color=Color("624127")
        line.material_override=mat
        b.node.add_child(line)
        b.cord=line
    if g.clock<b.get("cord_next",-.1):return
    b.cord_next=g.clock+(.085 if age>3. or g.d.quality<2 else .026)
    var mast=-.45 if b.model=="wood" else (.734 if b.model=="galley" else (-1.8 if b.tear.x< -1.02 else (1.57 if b.tear.x>.665 else -.24)))
    var top=Vector3(mast,clampf(b.tear.y+.29,1.87,3.65),.0)
    var side=1. if b.tear.z>=0. else -1.
    var swing=exp(-age*1.46)*cos(5.6*age)
    var wind=sin(g.clock*2.24+b.phase)*.12
    var mesh=b.cord.mesh
    mesh.clear_surfaces()
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    var point=top
    var edge=Vector3(.019,0.,.014)
    for j in 15:
        var u=j/14.
        if j:
            var a=swing*(.83+.27*u)+wind*u
            var tangent=Vector3(.09+wind*u+.46*sin(u*PI)*swing,-cos(a),side*sin(a))
            point+=tangent.normalized()*minf(2.13,top.y-.75)/14.
        mesh.surface_add_vertex(point-edge)
        mesh.surface_add_vertex(point+edge)
    mesh.surface_end()
