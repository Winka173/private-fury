extends RefCounted
# The home port as a place where people work. Meshes: tools/haven.py. It grows with the seas already won:
#   always   quay, pier, slipway with a hull on it, foundry, tavern, fire beacon
#   1 sea    market            2 seas   stone lighthouse with a sweeping beam, planks on the hull
#   3 seas   row of houses, flags, lanterns along the pier       5 seas   masts on the hull
#   6 seas   twin forts, gate of honour, lanterns over the trophy square
# Every beaten boss also stands in gold on the square (studio.gd). Ships you own ride at anchor behind.
const Crew=preload("res://crew.gd")
const Hearths=preload("res://fury/hearths.gd")
const HULLS=preload("res://fury/fleet_data.gd")
const GROUND=.92
const LIGHT=Vector3(8.25,3.80,4.40)
var folk=[]
var fleet=[]
var skiffs=[]
var smoke
var beam
var spark
var level=0
var lit=false

func build(g):
    folk.clear()
    fleet.clear()
    skiffs.clear()
    var c=g.home_center
    var dock=g.get("dock")
    level=int(dock.coral.cleared/10) if dock and dock.coral else 0
    lit=level>=2
    stand(g,"haven_base")
    stand(g,"haven_ship"+str(1 if level<2 else (2 if level<5 else 3)))
    stand(g,"haven_tower" if lit else "haven_beacon")
    if level>=1:stand(g,"haven_1")
    if level>=3:stand(g,"haven_2")
    if level>=6:stand(g,"haven_3")
    # The rest of the archipelago, far enough to leave open sea between.
    for far in [["isle0_arch",-12.5,-7.5,.76],["isle0_palma",15.5,-8.5,1.],["isle0_lagoon",3.5,-16.,.8],["isle0_palmb",14.5,7.5,.7]]:
        g.prop(far[0],c+Vector2(far[1],far[2]),far[3])
    for z in [4.75,6.95,9.35]:
        for x in [-1.75,-.19]:
            g.prop("life_lamp",c+Vector2(x,z),.72,GROUND)
            g.tides.lamps.append([c+Vector2(x,z),1.98,false])
    for x in [2.55,4.35,6.1]:
        g.prop("life_lamp",c+Vector2(x,3.92),.72,GROUND)
        g.tides.lamps.append([c+Vector2(x,3.92),1.98,false])
    g.tides.lamps.append([c+Vector2(LIGHT.x,LIGHT.z),LIGHT.y if lit else 3.0,true])
    g.tides.lamps.append([c+Vector2(5.75,2.7),1.4,true])
    # name, dress, place, facing, work
    person(g,"smith",2,Vector2(5.41,3.02),-2.6,"hammer")
    person(g,"hand",13,Vector2(-.42,3.05),0.,"hammer")
    person(g,"hand",18,Vector2(1.72,2.35),PI,"hammer",1.55)
    person(g,"porter",0,Vector2(-1.2,4.6),0.,"walk").path=[Vector2(-1.2,3.2),Vector2(-1.2,9.1)]
    person(g,"woman",12,Vector2(2.,3.3),0.,"walk").path=[Vector2(1.9,3.35),Vector2(6.3,3.35)]
    person(g,"gunner",8,Vector2(-.6,8.),0.,"idle",0.)
    person(g,"captain",15,Vector2(6.55,2.98),1.9,"cheer")
    person(g,"hand",9,Vector2(5.2,3.02),2.2,"idle")
    person(g,"lookout",5,Vector2(8.30,5.42),1.1,"spy",.86-GROUND)
    if level>=1:
        person(g,"woman",3,Vector2(2.6,-.02),2.6,"idle")
        person(g,"porter",14,Vector2(3.6,.1),0.,"walk").path=[Vector2(1.9,.12),Vector2(4.4,.12)]
    if level>=3:person(g,"archer",1,Vector2(-1.5,2.8),.6,"idle")
    if level>=6:
        person(g,"gunner",16,Vector2(-1.75,.2),1.2,"spy",2.06)
        person(g,"gunner",16,Vector2(6.3,1.05),1.2,"spy",2.06)
    for j in 2:
        var ferry=g.prop("life_ferry",c,.66+.10*j)
        var rower=Crew.make(g,"hand",[6,17][j],0,j)
        ferry.add_child(rower)
        rower.position=Vector3(-.42,.16,0)
        skiffs.append({"node":ferry,"rower":rower,"foam":0.})
    # Open fires: the forge, and the basket on the rock until the lighthouse stands.
    var flames=[[5.60,1.16,2.66,.34],[5.80,1.14,2.69,.44],[6.00,1.16,2.71,.32]]
    if not lit:flames.append([8.25,2.84,4.40,.42])
    var hearth=Hearths.light(g,g,flames)
    g.props.append(hearth)
    hearth.position=g.to3(c,0.)
    moor(g,dock)
    effects(g)

func stand(g,id):
    var node=g.prop(id,g.home_center)
    node.material_override=land(g)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return node

func land(g):
    if not g.models.daylight.has("isle"):g.models.make("isle0_palma").queue_free()
    return g.models.daylight.isle

func person(g,role,dress,at,face,work,lift=0.):
    var node=Crew.make(g,role,dress,0,folk.size())
    g.add_child(node)
    g.props.append(node)
    node.scale=Vector3.ONE*.92
    node.position=g.to3(g.home_center+at,GROUND+lift)
    node.rotation.y=-face
    var one={"node":node,"work":work,"at":at,"face":face,"path":[],"age":folk.size()*2.3,"rest":0.,"lift":lift}
    folk.append(one)
    return one

# Ships you own but do not sail today.
func moor(g,dock):
    if not dock or not dock.has_method("owned") or dock.tiers.size()<HULLS.NAME.size():return
    var berth=[Vector2(10.3,-1.6),Vector2(8.6,-5.4),Vector2(12.6,-3.9),Vector2(-6.8,3.4)]
    var mine=[]
    for i in HULLS.NAME.size():
        if i!=dock.hull and dock.owned(i):mine.append(i)
    mine.sort_custom(func(a,b):return dock.tiers[a]*100-a%7>dock.tiers[b]*100-b%7)
    for i in mine:
        if fleet.size()>=berth.size():return
        var node=g.models.make("tier_%s_%d"%[HULLS.NAME[i],clampi(dock.tiers[i],1,5)],.56,true)
        node.material_override.set_shader_parameter("vessel",true)
        var tint=Color(dock.COLORS[i])
        node.material_override.set_shader_parameter("livery",Vector4(tint.r,tint.g,tint.b,99.))
        if "craft" in g:g.craft.still(g,node,"tier_%s_%d"%[HULLS.NAME[i],clampi(dock.tiers[i],1,5)])
        g.add_child(node)
        g.props.append(node)
        fleet.append({"node":node,"at":g.home_center+berth[fleet.size()],"yaw":[-.5,.35,2.7,.9][fleet.size()]})

func effects(g):
    smoke=MultiMeshInstance3D.new()
    var puffs=MultiMesh.new()
    puffs.transform_format=MultiMesh.TRANSFORM_3D
    puffs.use_custom_data=true
    var card=QuadMesh.new()
    card.size=Vector2.ONE
    puffs.mesh=card
    puffs.instance_count=22
    # Fourteen from the foundry chimney, four from the tavern, four sparks of steam over the mould.
    for i in 22:
        var from=Vector3(6.72,3.98,1.56) if i<14 else (Vector3(6.86,3.90,.14) if i<18 else Vector3(5.93,1.10,3.35))
        puffs.set_instance_transform(i,Transform3D(Basis(),from))
        puffs.set_instance_custom_data(i,Color(i/14. if i<14 else (i%4)/4.,1. if i<14 else (.45 if i<18 else .22),float(i>=18),0.))
    smoke.multimesh=puffs
    smoke.custom_aabb=AABB(Vector3(3,0,-3),Vector3(10,11,8))
    smoke.material_override=ShaderMaterial.new()
    smoke.material_override.shader=preload("res://haven_smoke.gdshader")
    smoke.material_override.set_shader_parameter("puff",preload("res://art/atlas_noise.png"))
    smoke.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    put(g,smoke,Vector3.ZERO)
    beam=null
    if not lit:return
    beam=MeshInstance3D.new()
    var ray=SurfaceTool.new()
    ray.begin(Mesh.PRIMITIVE_TRIANGLES)
    for way in [0.,PI]:
        for flat in 2:
            var out=Vector3(cos(way),0,sin(way))
            var wide=(Vector3(-sin(way),0,cos(way)) if flat==0 else Vector3.UP)
            for v in [[.25,-.09,0.],[13.,-1.5,1.],[13.,1.5,1.],[.25,-.09,0.],[13.,1.5,1.],[.25,.09,0.]]:
                ray.set_uv(Vector2(v[2],signf(v[1])))
                ray.add_vertex(out*v[0]+wide*v[1]+Vector3.DOWN*v[2]*1.2)
    beam.mesh=ray.commit()
    beam.material_override=ShaderMaterial.new()
    beam.material_override.shader=preload("res://haven_beam.gdshader")
    beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    beam.extra_cull_margin=14.
    put(g,beam,LIGHT)

# Light pools for isle.gdshader. Battle sets the count back to none.
func lanterns(g,home):
    var mat=g.models.daylight.get("isle")
    if not mat:return
    var spots=PackedVector4Array()
    if home:
        for lamp in g.tides.lamps:
            if spots.size()<16:spots.append(Vector4(lamp[0].x,lamp[0].y,lamp[1]-.25,2.6 if lamp[2] else 1.35))
        var c=g.home_center
        for extra in [Vector4(3.3,.35,2.4,2.0),Vector4(7.5,1.6,1.8,1.8),Vector4(-.6,2.,2.4,1.6)]:
            if spots.size()<16:spots.append(Vector4(c.x+extra.x,c.y+extra.y,extra.z,extra.w))
    mat.set_shader_parameter("lamp_count",spots.size())
    if spots:mat.set_shader_parameter("lamps",spots)

func put(g,node,at):
    g.add_child(node)
    g.props.append(node)
    node.position=g.to3(g.home_center,0.)+at

func animate(g,dt):
    if folk.is_empty() or not is_instance_valid(folk[0].node):return
    var salute=g.clock-(g.studio.cheer if g.get("studio") else -9.)
    for one in folk:
        var node=one.node
        var work=one.work
        if one.path:
            one.rest-=dt
            work="idle"
            if one.rest<=0.:
                var goal=one.path[0]
                var step=goal-one.at
                work="carry" if goal.y>one.at.y+.1 else "walk"
                if step.length()<.05:
                    one.path.reverse()
                    one.rest=1.4+fposmod(one.age*.37,1.7)
                else:
                    one.at+=step.limit_length(dt*.62)
                    one.face=rotate_toward(one.face,step.angle(),dt*7.)
                one.age+=dt
            node.position=g.to3(g.home_center+one.at,GROUND+one.lift)
        # The whole town waves when the guns salute.
        if salute>=0. and salute<2.4:work="cheer"
        node.rotation.y=-one.face
        Crew.act(g,node,work,dt)
    var t=g.tides.pier_time
    for j in skiffs.size():
        var boat=skiffs[j]
        var a=t*(.080+.018*j)+j*2.8
        var pos=Vector2(3.42+sin(a)*9.,15.1+cos(a)*.94) if j==0 else Vector2(11.4+cos(a)*1.06,3.+sin(a)*5.2)
        var v=Vector2(9.*cos(a),-.94*sin(a)) if j==0 else Vector2(-1.06*sin(a),5.2*cos(a))
        boat.node.position=g.to3(g.home_center+pos,.055+.034*sin(g.clock*2.+a))
        boat.node.rotation=Vector3(.05*sin(g.clock*1.7+a),-v.angle(),.04*cos(g.clock*1.23+a))
        # It does not row about under the words of a page: the planks there let the water through.
        boat.node.visible=not ("deck_top" in g.ui) or g.ui.deck_top<=0. or g.project(g.home_center+pos).y<g.ui.deck_top+24.
        Crew.act(g,boat.rower,"cheer" if salute>=0. and salute<2.4 else "row",dt)
        if g.clock>boat.foam:
            boat.foam=g.clock+.3
            g.surface.stamp(g.home_center+pos-v.normalized()*.8,v.normalized(),.9,.6,2.,.3)
    for one in fleet:
        var s=g.clock*.9+one.yaw*3.
        one.node.position=g.to3(one.at,.03+.03*sin(s))
        one.node.rotation=Vector3(.030*sin(s*.8),one.yaw+.03*sin(s*.3),.018*cos(s))
        var mat=one.node.material_override
        mat.set_shader_parameter("clock",g.clock)
        mat.set_shader_parameter("night",g.tides.night)
        mat.set_shader_parameter("amber",g.tides.amber)
        mat.set_shader_parameter("wind",g.wildlife.wind)
    smoke.material_override.set_shader_parameter("clock",g.clock)
    smoke.material_override.set_shader_parameter("night",g.tides.night)
    smoke.material_override.set_shader_parameter("drift",Vector2.from_angle(g.wildlife.wind)*.8)
    if beam:
        beam.rotation.y=g.clock*.55
        beam.visible=g.tides.night>.05
        beam.material_override.set_shader_parameter("power",g.tides.night)
