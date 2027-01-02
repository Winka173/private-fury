extends RefCounted
# Small life on and between the battle islands. Render-only: no combat clock, no combat random stream.
#   people walk, carry, fish, keep watch. When guns speak close by they run indoors or duck, and gulls lift off
#   chimneys smoke, lamps light the ground at night
#   buoys with a lamp and flotsam ride the open water and give way to hulls
# Places come from art/shores.json (tools/isles.py). Low keeps the land, the lamps and the buoys.
const Crew=preload("res://crew.gd")
const Shores=preload("res://shores.gd")
const Hearths=preload("res://fury/hearths.gd")
const FLOCK=9
const CELL=11.
const REACH_=3
const KIT=["isle_buoy","isle_flotsam"]
var towns=[]
var lamps=[]
var flock
var roost=-1
var flown=-99.
var heard=-99.
var riders=[]
var sheets=[]
var spot=Vector2i(9999,9999)

func clear():
    towns.clear()
    lamps.clear()
    riders.clear()
    sheets.clear()
    flock=null
    roost=-1
    flown=-99.
    spot=Vector2i(9999,9999)

func build(g):
    clear()
    if g.r.intro or not g.has_method("open_waters"):return
    heard=g.wildlife.blast_time
    for i in g.lands.size():
        var land=Shores.sheet(g,i)
        var town={"at":i,"folk":[],"smoke":null,"fires":null,"perch":land.perch}
        towns.append(town)
        for q in land.lamps:
            lamps.append({"at":i,"off":Vector2(q[0],q[1]),"h":q[2],"reach":q[3]})
        if land.has("light"):
            var beam=[Vector2.ZERO,land.light[2]*g.r.scale,true]
            lamps.append({"at":i,"off":Vector2(land.light[0],land.light[1]),"h":land.light[2],"reach":2.6,"entry":beam})
            g.tides.lamps.append(beam)
        if land.has("turtle"):
            town.turtle=g.models.make("isle0_turtle")
            g.lands[i].add_child(town.turtle)
            town.turtle.position=Vector3(land.turtle[0],land.turtle[1],land.turtle[2])
        town.fires=Hearths.light(g,g.lands[i],land.get("fires",[]))
        if g.d.quality<1:continue
        for one in land.folk:town.folk.append(person(g,i,one,town.folk.size()))
        if land.smoke:town.smoke=chimneys(g,i,land.smoke)
    if g.d.quality>0:gulls(g)
    drifters(g)

func person(g,i,one,k):
    var node=Crew.make(g,one.role,int(one.dress),0,k+i*3)
    g.lands[i].add_child(node)
    node.scale=Vector3.ONE*.95
    var path=[]
    for p in one.path:path.append(Vector3(p[0],p[2],p[1]))
    var at=(k*2+i)%path.size()
    node.position=path[at]
    return {"node":node,"path":path,"at":float(at),"way":1.,"rest":fposmod(k*1.7+i,3.),"work":one.work,"face":one.face,"yaw":one.face,"in":false}

func chimneys(g,i,list):
    var node=MultiMeshInstance3D.new()
    var puffs=MultiMesh.new()
    puffs.transform_format=MultiMesh.TRANSFORM_3D
    puffs.use_custom_data=true
    puffs.mesh=QuadMesh.new()
    puffs.instance_count=list.size()*6
    for j in puffs.instance_count:
        var q=list[j/6]
        puffs.set_instance_transform(j,Transform3D(Basis(),Vector3(q[0],q[1],q[2])))
        puffs.set_instance_custom_data(j,Color((j%6)/6.+.13*(j/6),q[3]*.8,0.,float(q.size()>4)))
    node.multimesh=puffs
    node.custom_aabb=AABB(Vector3(-7,0,-7),Vector3(14,9,14))
    if not g.models.daylight.has("hearth"):
        var mat=ShaderMaterial.new()
        mat.shader=preload("res://haven_smoke.gdshader")
        mat.set_shader_parameter("puff",preload("res://art/atlas_noise.png"))
        g.models.daylight.hearth=mat
    node.material_override=g.models.daylight.hearth
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    g.lands[i].add_child(node)
    return node

# One flock for the island nearest to the ship. The shader flies it.
func gulls(g):
    flock=MultiMeshInstance3D.new()
    var birds=MultiMesh.new()
    birds.transform_format=MultiMesh.TRANSFORM_3D
    birds.use_custom_data=true
    var body=SurfaceTool.new()
    body.begin(Mesh.PRIMITIVE_TRIANGLES)
    # x is forward. UV.x marks how far out on the wing a corner is.
    var hull=[Vector3(.03,.055,.055),Vector3(.03,.125,0.),Vector3(.03,.055,-.055),Vector3(.03,-.01,0.)]
    for j in 4:
        for tip in [Vector3(.20,.095,0.),Vector3(-.21,.055,0.)]:
            for corner in [tip,hull[j],hull[(j+1)%4]]:
                body.set_uv(Vector2(1.4 if corner.x>.19 else 0.,0.))
                body.add_vertex(corner)
    for s in [-1.,1.]:
        for v in [[.08,.05,.02,0.],[-.07,.05,.02,0.],[.03,.05,.20,.5],[-.07,.05,.02,0.],[-.05,.05,.20,.5],[.03,.05,.20,.5],[.03,.05,.20,.5],[-.05,.05,.20,.5],[-.09,.05,.40,1.]]:
            body.set_uv(Vector2(v[3],1.))
            body.add_vertex(Vector3(v[0],v[1],v[2]*s))
    birds.mesh=body.commit()
    birds.instance_count=FLOCK
    flock.multimesh=birds
    flock.custom_aabb=AABB(Vector3(-16,0,-16),Vector3(32,14,32))
    flock.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    flock.material_override=ShaderMaterial.new()
    flock.material_override.shader=preload("res://roost.gdshader")
    flock.visible=false
    g.add_child(flock)
    g.props.append(flock)

func drifters(g):
    for id in KIT:
        var node=MultiMeshInstance3D.new()
        var many=MultiMesh.new()
        many.transform_format=MultiMesh.TRANSFORM_3D
        many.mesh=g.rime.shape("plate",1) if id=="isle_flotsam" and g.r.zone==3 else g.models.make_mesh(id)
        many.instance_count=(REACH_*2+1)*(REACH_*2+1)
        many.visible_instance_count=0
        node.multimesh=many
        node.custom_aabb=AABB(Vector3(-9999,-5,-9999),Vector3(19998,20,19998))
        if not g.models.daylight.has("afloat"):
            g.models.daylight.afloat=g.models.daylight.isle.duplicate()
            g.models.daylight.afloat.set_shader_parameter("whole",true)
            g.models.daylight.afloat.set_shader_parameter("sources",g.models.sources)
        node.material_override=g.rime.skin(g) if id=="isle_flotsam" and g.r.zone==3 else g.models.daylight.afloat
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        g.add_child(node)
        g.props.append(node)
        sheets.append(node)

# The same square of sea always holds the same thing, so nothing pops in when the ship turns back.
func scatter(g):
    var here=Vector2i((g.player.p/CELL).round())
    if here==spot:return
    spot=here
    var kept={}
    for one in riders:kept[one.cell]=one
    riders.clear()
    for x in range(-REACH_,REACH_+1):
        for y in range(-REACH_,REACH_+1):
            var cell=here+Vector2i(x,y)
            var dice=absi(hash([cell.x,cell.y,g.r.zone,17]))
            if dice%100>=46:continue
            if kept.has(cell):
                riders.append(kept[cell])
                continue
            var p=(Vector2(cell)+Vector2((dice/100)%100-50,(dice/10000)%100-50)*.007)*CELL
            riders.append({"cell":cell,"kind":0 if dice%100<17 else 1,"base":p,"push":Vector2.ZERO,"spin":float(dice%628)*.01})

func afloat(g,dt):
    scatter(g)
    var count=[0,0]
    var hulls=[g.player]+g.enemies
    for one in riders:
        var p=one.base+one.push
        if p.distance_squared_to(g.player.p)<900.:
            for ship in hulls:
                var gap=p-ship.p
                if gap.length_squared()>9.:continue
                # Distance to the keel, not to the middle.
                var keel=Vector2.from_angle(ship.dir)
                gap=p-ship.p-keel*clampf(gap.dot(keel),-1.9*ship.size,1.9*ship.size)
                var room=.55+.95*ship.size-gap.length()
                if room>0.:one.push+=gap.normalized()*room*minf(1.,dt*9.)+ship.v*dt*.25
        one.push*=1.-dt*.06
        p=one.base+one.push
        var dry=false
        for land in g.islands:
            if absf(land[0]-p.x)<land[2]+1. and absf(land[1]-p.y)<land[2]+1. and p.distance_to(Vector2(land[0],land[1]))<land[2]+.9:dry=true
        # Nothing floats across the landing of a harbour either.
        for i in g.lands.size():
            if g.islands[i][3] in ["port","village","lagoon"] and p.distance_to(Vector2(g.islands[i][0],g.islands[i][1]+g.islands[i][2]+1.55))<1.8:dry=true
        if dry:continue
        var t=g.clock*1.7+one.spin*3.
        var basis=Basis.from_euler(Vector3(.10*sin(t),one.spin+.12*sin(t*.31),.12*cos(t*.83)))
        # No two plates of the ice sea are the same size.
        if g.r.zone==3 and one.kind==1:basis=basis.scaled_local(Vector3.ONE*(.55+.75*fposmod(one.spin*7.3,1.)))
        sheets[one.kind].multimesh.set_instance_transform(count[one.kind],Transform3D(basis,g.to3(p,.05*sin(t*.9))))
        count[one.kind]+=1
    for j in 2:sheets[j].multimesh.visible_instance_count=count[j]

func update(g,dt):
    if g.models.daylight.has("isle"):g.models.daylight.isle.set_shader_parameter("panes",g.mode=="home")
    if towns.is_empty() or g.mode=="home":return
    var focus=Vector2(g.cam.position.x,g.cam.position.z-g.cam.position.y/tan(deg_to_rad(g.PITCH)))
    var tall=g.cam.size/sin(deg_to_rad(g.PITCH))*.5
    var wide=g.cam.size*g.ui.bounds.x/maxf(1.,g.ui.bounds.y)*.5
    var noise=g.wildlife.blast_time
    var fresh=noise>heard
    heard=maxf(heard,noise)
    var source=g.wildlife.blast_origin
    var lit=[]
    for lamp in lamps:
        var p=Vector2(g.islands[lamp.at][0],g.islands[lamp.at][1])+lamp.off*g.r.scale
        if lamp.has("entry"):lamp.entry[0]=p
        if absf(p.x-focus.x)<wide+4. and absf(p.y-focus.y)<tall+4.:lit.append([p.distance_squared_to(focus),Vector4(p.x,p.y,lamp.h*g.r.scale-.15,lamp.reach*1.75)])
    light(g,lit)
    var best=-1
    var close=26.
    for town in towns:
        var land=g.lands[town.at]
        if not is_instance_valid(land):return
        var at=Vector2(g.islands[town.at][0],g.islands[town.at][1])
        var gap=at-focus
        var seen=absf(gap.x)<wide+8. and absf(gap.y)<tall+9.
        # On the Living Chart nobody is at home while the island is still a drawing.
        if int(g.r.zone)==11 and at.distance_to(g.player.p)>12.8:seen=false
        if town.smoke:town.smoke.visible=seen
        if town.fires:town.fires.visible=seen
        if fresh and seen and at.distance_to(source)<11.+g.islands[town.at][2]:town.alarm=g.clock
        if seen and town.has("turtle"):
            # It dozes with its chin on the sand. Every so often it looks up, sooner when guns speak near by.
            var t=fposmod(g.clock*.11+town.at*.37,1.)
            var up=smoothstep(.45,.58,t)*(1.-smoothstep(.86,.98,t))
            up=maxf(up,clampf(2.5-.5*(g.clock-town.get("alarm",-99.)),0.,1.))
            town.turtle.rotation=Vector3(.05*sin(g.clock*.7),-.24+.30*sin(g.clock*.43)*up,-.10+.40*up+.02*sin(g.clock*1.4))
        if at.distance_to(g.player.p)<close:
            close=at.distance_to(g.player.p)
            best=town.at
        var fright=g.clock-town.get("alarm",-99.)
        for one in town.folk:
            one.node.visible=seen and not one.in
            if seen:live(g,one,dt,fright)
    birds(g,best,source,fresh)
    var hearth=g.models.daylight.get("hearth")
    if hearth:hearth.set_shader_parameter("drift",Vector2.from_angle(g.wildlife.wind)*.8)
    afloat(g,dt)

func live(g,one,dt,fright):
    var node=one.node
    var work=one.work
    var last=one.path.size()-1
    var scared=fright<6.5
    if last>0:
        var step=0.
        if scared:
            # Home is where the path starts. Those too far from it throw themselves down.
            if one.at<9.:
                step=-dt*5.2
                if one.at<=0.:one.in=true
        elif one.in:
            if fright>7.5+fposmod(one.face+node.position.x,1.)*3.:one.in=false
        elif one.rest>0.:one.rest-=dt
        else:step=one.way*dt*1.75
        if step!=0.:
            one.at=clampf(one.at+step,0.,last)
            if not scared and (one.at<=0. or one.at>=last):
                one.way=1. if one.at<=0. else -1.
                one.rest=1.5+fposmod(g.clock*.37,2.2)
            var a=one.path[int(one.at)]
            var b=one.path[mini(last,int(one.at)+1)]
            node.position=a.lerp(b,one.at-int(one.at))
            var course=Vector2(b.x-a.x,b.z-a.z) if a!=b else Vector2.ZERO
            if course!=Vector2.ZERO:one.face=(course*signf(step)).angle()
            work="carry" if node.get_meta("role","")=="porter" and one.way>0. and not scared else "walk"
        else:work="idle"
    if scared and not (last>0 and one.at<9.):work="brace"
    one.yaw=rotate_toward(one.yaw,one.face,dt*8.)
    node.rotation.y=-one.yaw
    Crew.act(g,node,work,dt)

func birds(g,best,source,fresh):
    if flock==null or not is_instance_valid(flock):return
    if best<0:
        flock.visible=false
        roost=-1
        return
    var at=Vector2(g.islands[best][0],g.islands[best][1])
    var age=g.clock-flown
    if best!=roost and (roost<0 or age>14. or age<0.):
        roost=best
        flown=-99.
        age=99.
        var perch=towns[best].perch
        var dice=RandomNumberGenerator.new()
        dice.seed=best*37+g.r.zone
        flock.multimesh.visible_instance_count=mini(FLOCK,perch.size()*2+1)
        for j in FLOCK:
            var q=perch[j%perch.size()]
            var h=q[1]
            var p=Vector3(q[0]+(.32*(j/perch.size())+dice.randf_range(-.08,.08))*(1. if j%2 else -1.),h,q[2]+dice.randf_range(-.06,.06))
            flock.multimesh.set_instance_transform(j,Transform3D(Basis(),p))
            flock.multimesh.set_instance_custom_data(j,Color(dice.randf(),dice.randf(),dice.randf(),0.))
    if roost<0:return
    at=Vector2(g.islands[roost][0],g.islands[roost][1])
    flock.position=g.to3(at)
    flock.visible=true
    if fresh and age>13. and at.distance_to(source)<12.+g.islands[roost][2]:
        flown=g.clock
        age=0.
        var away=(at-source).normalized()
        flock.material_override.set_shader_parameter("away",away)
    var mat=flock.material_override
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("age",clampf(age,0.,99.))
    mat.set_shader_parameter("night",g.tides.night)

# Pools of lamplight on the ground, for isle.gdshader. The nearest dozen are enough.
func light(g,lit):
    var mat=g.models.daylight.get("isle")
    if not mat:return
    var spots=PackedVector4Array()
    if g.tides.night>.02 and g.d.quality>0:
        lit.sort_custom(func(a,b):return a[0]<b[0])
        for q in lit.slice(0,12):spots.append(q[1])
    mat.set_shader_parameter("lamp_count",spots.size())
    if spots:
        while spots.size()<16:spots.append(Vector4.ZERO)
        mat.set_shader_parameter("lamps",spots)
