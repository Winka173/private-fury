extends RefCounted

var water=preload("res://plunge.gd").new()
var flight=preload('res://flight.gd').new()
var fire=preload("res://combustion.gd").new()
var impacts
var clouds
var fireball
var detonations=0
var ordnance
var plume
var bursts
var contacts=0
var jets
var vents
var smoking=0
var strikes
var fired=0
var struck=0
var balls
var trails
var gust=AudioStreamPlayer.new()
var rig={}
var ejected
# Batches hold world positions, so their bounds have to travel with the ship.
var groups=[]
var debris
var count=0
var sparks
var heat=[]
var material
const SLAB=[Vector3(-.5,0,0),Vector3(.5,0,0),Vector3(0,.5,0),Vector3(0,0,.5),Vector3(0,-.5,0),Vector3(0,0,-.5)]
const FACES=[0,2,3,0,3,4,0,4,5,0,5,2,1,3,2,1,4,3,1,5,4,1,2,5]

func burst_mesh(counts=[10,14,13,31,1]):
    var builder=SurfaceTool.new()
    builder.begin(Mesh.PRIMITIVE_TRIANGLES)
    for kind in 5:
        var total=counts[kind]
        for i in total:
            var attr=Vector2(float(kind),float(i)/total)
            if kind in [2,3]:
                for idx in FACES:
                    builder.set_uv2(attr)
                    builder.set_uv(Vector2.ZERO)
                    builder.add_vertex(SLAB[idx])
            else:
                for p in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
                    builder.set_uv2(attr)
                    builder.set_uv(p)
                    builder.add_vertex(Vector3(p.x-.5,.5-p.y,0))
    builder.index()
    return builder.commit()

func batch(g,mesh,mat,amount,params=false):
    var group=MultiMeshInstance3D.new()
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_custom_data=params
    mm.use_colors=not params
    mm.mesh=mesh
    mm.instance_count=amount
    mm.visible_instance_count=0
    group.multimesh=mm
    group.material_override=mat
    group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    group.custom_aabb=AABB(Vector3(-65,-10,-65),Vector3(130,40,130))
    g.add_child(group)
    groups.append(group)
    return mm

func follow(p):
    var box=AABB(Vector3(p.x-65.,-10.,p.y-65.),Vector3(130,40,130))
    for group in groups:group.custom_aabb=box

func setup(g):
    water.setup(g)
    fire.setup(g)
    flight.setup(g)
    g.archery.setup(g)
    material=ShaderMaterial.new()
    material.shader=preload("res://impact.gdshader")
    material.set_shader_parameter("turbulence",preload("res://art/squall.png"))
    material.render_priority=3
    impacts=batch(g,burst_mesh(),material,104,true)
    fireball=ShaderMaterial.new()
    fireball.shader=preload("res://detonation.gdshader")
    fireball.set_shader_parameter("field",preload("res://art/squall.png"))
    fireball.render_priority=3
    clouds=batch(g,QuadMesh.new(),fireball,64,true)
    ordnance=ShaderMaterial.new()
    ordnance.shader=preload("res://ordnance.gdshader")
    ordnance.set_shader_parameter("turbulence",preload("res://art/squall.png"))
    ordnance.render_priority=5
    vents=batch(g,burst_mesh([6,0,0,0,0]),ordnance,48,true)
    plume=ShaderMaterial.new()
    plume.shader=preload("res://powder.gdshader")
    plume.set_shader_parameter("cloud",preload("res://art/powder42.png"))
    plume.render_priority=6
    jets=batch(g,burst_mesh([6,6,0,9,1]),plume,96,true)
    bursts=batch(g,burst_mesh([5,7,0,0,1]),plume,96,true)
    strikes=batch(g,burst_mesh([9,13,14,24,1]),ordnance,96,true)
    var lit=ShaderMaterial.new()
    lit.shader=preload("res://coal.gdshader")
    var ball=SphereMesh.new()
    ball.radial_segments=10
    ball.rings=5
    var iron=ShaderMaterial.new()
    iron.shader=preload("res://iron.gdshader")
    balls=batch(g,ball,iron,400)
    var spine=QuadMesh.new()
    trails=batch(g,spine,lit,400)
    gust.stream=preload("res://art/snd/wind.ogg")
    gust.stream.loop=true
    gust.bus="Ambience"
    g.add_child(gust)
    var gun=g.models.make("carriage36")
    ejected=batch(g,gun.mesh,g.models.paint,18)
    gun.free()
    debris=batch(g,preload("res://art/wreck_scarlet_keg.res"),g.models.paint,24)

# Exact downrange intersections for mortar fire. Cache rigid deck and rigging triangles per mesh.
func triangles(node):
    var mesh=node.mesh
    var id=mesh.get_instance_id()
    if not rig.has(id):
        var faces=mesh.get_faces()
        var cells={}
        for j in range(0,faces.size(),3):
            var a=faces[j]
            var b=faces[j+1]
            var c=faces[j+2]
            if maxf(a.y,maxf(b.y,c.y))<.79:continue
            for x in range(floori(minf(a.x,minf(b.x,c.x))),floori(maxf(a.x,maxf(b.x,c.x)))+1):
                for z in range(floori(minf(a.z,minf(b.z,c.z))),floori(maxf(a.z,maxf(b.z,c.z)))+1):
                    var key=Vector2i(x,z)
                    if not cells.has(key):cells[key]=PackedVector3Array()
                    cells[key].append(a)
                    cells[key].append(b)
                    cells[key].append(c)
        rig[id]=cells
    return rig[id]

func intercept(node,e,deck,axis):
    var cells=triangles(node)
    var dir=axis.rotated(-e.dir)
    var start=deck-Vector3(dir.x*.98,-5.7,dir.y*.98)
    var end=deck-Vector3.UP*.42
    var best=deck
    for x in range(floori(minf(start.x,end.x)),floori(maxf(start.x,end.x))+1):
        for z in range(floori(minf(start.z,end.z)),floori(maxf(start.z,end.z))+1):
            var faces=cells.get(Vector2i(x,z),[])
            for j in range(0,faces.size(),3):
                var p=Geometry3D.segment_intersects_triangle(start,end,faces[j],faces[j+1],faces[j+2])
                if p!=null and p.y>best.y:best=p
    return best

func mount(g,b):
    var id=g.preview_ship()
    var loadout=g.Book.arms(id,mini(5,g.d.rank[id]+int(g.mode=="home" and g.tab==g.TABS[1] and g.showcase_rank)))
    if g.player.has("armament"):loadout=g.player.armament
    g.archery.crew(g,b,loadout.y)
    var ports=loadout.x
    for side in [-1,1]:
        for j in ports:
            var slot=g.battery.ORDER[j]
            var key="port_"+str(slot)+"_"+str(side)
            var gun=b.node.get_node_or_null(key)
            if not gun:
                gun=g.models.make("carriage36",.63)
                gun.name=key
                b.node.add_child(gun)
                gun.rotation.y=-side*PI*.5
            var p=g.battery.deck(slot,side)
            gun.visible=b.get("lost_port",Vector2(-1,0))!=Vector2(slot,side)
            var age=(g.clock if g.mode=="home" else g.r.get("time",0.))-b.get(key,-10.)
            var pull=smoothstep(.0,.045,age)*(1.-smoothstep(.13,.77,age))
            gun.position=Vector3(p.x,.9+(.032*p.x*p.x if g.battery.rig.is_empty() else 0.)+.013*pull,p.y-side*(.294+.217*pull))
            gun.rotation.z=.048*pull

func add(point,kind,scale_factor,age,axis=0.,element=-1):
    if count>=impacts.instance_count:return
    var basis=Basis.IDENTITY.scaled(Vector3.ONE*scale_factor)
    impacts.set_instance_transform(count,Transform3D(basis,point))
    var color=0 if element<0 else 1+element%3
    impacts.set_instance_custom_data(count,Color(fposmod(axis,TAU)/TAU,age,float(kind)*.1,.1*color))
    count+=1

# The seed, fragment origin and wind at ignition are immutable. Advect the
# expanding gas alone. Rehashing a moving position teleports the whole burst.
func detonate(event,point,radius,age,axis,element=-1):
    if age<0. or age>=1.:return
    if not event.has("blast_start"):
        event.blast_start=point
        event.blast_angle=fposmod(axis+point.x*1.74+point.z*.78,TAU)
        event.blast_drift=Vector3(cos(fire.breeze),0.,sin(fire.breeze))*(.98+fire.gust*.64)
    var seed=event.blast_angle
    if age<.84:add(event.blast_start,2,radius,age,seed,element)
    if detonations>=clouds.instance_count:return
    var swell=1.-exp(-12.*age)
    var extent=radius*(.12+1.26*swell+.36*age)
    var centre=event.blast_start+event.blast_drift*radius*age*(.19+.96*age)
    centre.y+=radius*(.28*swell+age*(1.49+.63*age))
    var basis=Basis.IDENTITY.scaled(Vector3.ONE*extent)
    clouds.set_instance_transform(detonations,Transform3D(basis,centre))
    var bank=0 if element<0 else 1+element%3
    clouds.set_instance_custom_data(detonations,Color(seed,age,bank,radius))
    detonations+=1

# Oldest first so fresh hits remain visible through the previous salvo's smoke.
func discharge(fx,p,axis,size,kind):
    var group=jets if kind==1 else (vents if kind==12 else strikes)
    var index=fired if kind==1 else (smoking if kind==12 else struck)
    if index>=group.instance_count:return
    var bank=0 if fx.get("element",-1)<0 else 1+fx.element%3
    # Attached hits already have a moving flash. Suppress the old world-space disk.
    if kind not in [1,3,4,5,12] and fx.has("anchor"):bank+=4
    group.set_instance_transform(index,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p))
    group.set_instance_custom_data(index,Color(axis,fx.t,kind,bank+.95*fx.seed/7.))
    if kind==1:fired+=1
    elif kind==12:smoking+=1
    else:struck+=1

func ball_at(p,axis,speed,color,scale_factor):
    if sparks>=balls.instance_count:return
    var radius=.119*scale_factor
    var length=clampf(speed*.023*scale_factor,.16,.33)
    var side=axis.cross(Vector3.UP)
    if side.length_squared()<.0001:side=Vector3.RIGHT
    side=side.normalized()
    balls.set_instance_transform(sparks,Transform3D(Basis(axis,side.cross(axis),side).scaled(Vector3.ONE*radius),p))
    balls.set_instance_color(sparks,color)
    flight.shadow(sparks,p,color)
    var shape=Basis(axis*length,side.cross(axis)*(radius*2.95),side*radius)
    trails.set_instance_transform(sparks,Transform3D(shape,p-axis*length*.345))
    trails.set_instance_color(sparks,color)
    sparks+=1

func projectiles(g):
    for shot in g.shots:
        if shot.get("age",0.)<0 or shot.has("arrow") or shot.p.distance_squared_to(g.player.p)>1420.:continue
        if shot.has("muzzle") and shot.p.distance_squared_to(shot.start)<shot.muzzle.distance_squared_to(shot.start):continue
        var v=shot.v.normalized()
        var heavy=shot.get("heavy",false)
        var arc=sin(min(1.,shot.get("age",0.))*PI)
        var pos=g.to3(shot.p,.87+(.46 if heavy else .24)*arc)
        if shot.has("arc_length"):pos.y=g.battery.height(shot)
        if shot.has("wall") and not shot.has("end_at"):
            pos.y+=1.56*smoothstep(.0,1.,1.-shot.p.distance_to(shot.wall)/maxf(.01,shot.start.distance_to(shot.wall)))
        var color=Color("ff4115") if not shot.good else (Color("fff1ae") if shot.type<0 else [Color("ff932e"),Color("72f6ff"),Color("db8cff")][shot.type%3])
        # Carry a miss down to sea level at the actual expiration point.
        if not shot.has("end_at") and shot.get("life",1.)>0.:
            pos.y*=smoothstep(.0,.48,shot.get("life",1.))
        var heat_left=lerpf(1.,.48,smoothstep(.04,.81,shot.get("age",0.)))
        color.a=heat_left
        var axis=flight.record(g,flight.key(shot),pos,g.to3(v),heat_left,shot.v.length() if heavy else 0.)
        ball_at(pos,axis,shot.v.length(),color,1.12 if heavy else (.84 if shot.good else 1.07))
    for shot in g.r.get("barrage",[]):
        var t=(g.r.time-shot[2])/g.SALVO_FLIGHT
        if t<0. or t>1.:continue
        var distance=shot[0].distance_to(shot[1])
        var axis=g.to3(shot[0].direction_to(shot[1]),g.battery.salvo_slope(distance,t)).normalized()
        var pos=g.to3(shot[0].lerp(shot[1],t),(1.1+4.*g.battery.salvo_lift(distance)*t)*(1.-t))
        var tangent=flight.record(g,-1-roundi(shot[2]*10000.),pos,axis,.92)
        ball_at(pos,tangent,20.,Color("ffda65"),1.14)

func duration(fx):
    match fx.kind:
        "wreck":return 4.45
        "blast":return 3.62
        "burst":return 2.64
        "gun":return 1.59
        "pluck","stick":return .13
        "skim":return .9
        "breach":return 2.23
        "hit":return 2.84 if fx.has("contact") else .94
        "spout","splash":return 1.99
        _:return 1.1

# Share one ignition point, temperature and smoke stream through the transition
# from a live hull to a detached wreck. Secondary seats ignite at higher heat.
func deck_fire(id,hull,front,seat,size,temperature,collapse=0.,middle=null,distant=false):
    if temperature<.012:return
    var burn=smoothstep(.16,.96,temperature)*(.91+.09*sin(id+fire.clock*5.5))
    var origin=seat
    origin.y=clampf(origin.y,.88,1.44)
    var source=front if origin.x>0. else hull
    if middle and origin.x>-.89 and origin.x<.99:source=middle
    var point=source.to_global(origin)
    var exposed=smoothstep(.035,.46,point.y/size)
    var smoke=smoothstep(.0,.29,temperature)*.68
    fire.feed(id*3,point,size,burn*exposed,smoke*exposed)
    if burn*exposed>.06:
        heat.append(Vector4(point.x,point.z,size*3.2,.48*burn*exposed))
    if temperature<.43 or (fire.crowded and distant):return
    var next=Vector3(-1.28 if origin.x>0. else 1.28,1.13,-origin.z*.67)
    var deck=(front if next.x>0. else hull).to_global(next)
    var spread=smoothstep(.47,.99,temperature)
    fire.feed(id*3+1,deck,size*.89,spread*smoothstep(.04,.55,deck.y/size))
    if temperature<.6:return
    var high=smoothstep(.6,.99,temperature)
    var tip=(middle if middle else hull).to_global(Vector3(-.28,1.23+high*1.31,.21))
    fire.feed(-id*13-2,tip,size*.67,high*(1.-collapse)*smoothstep(.05,.66,tip.y/size))

func foundering(g,w):
    if not w.hull or w.pos.distance_squared_to(g.player.p)>1296.:return
    var u=w.age/w.span
    var front=w.fore if w.fore else w.hull
    deck_fire(w.id,w.hull,front,w.flame,w.size,w.smolder,smoothstep(.19,.59,u),w.middle)
    for r in w.rigs:
        if not r.has("wet"):continue
        var t=(w.age-r.wet)/.77
        if t<1.48:water.jet(g,Vector2(r.contact.x,r.contact.z),w.dir,t,w.phase,.46*w.size,.16,2.85)
    for charge in w.charges:
        var elapsed=w.age-charge.at
        var heavy=charge.power>1.5
        var life=3.83 if heavy else 1.94
        if elapsed<0. or elapsed>=life:continue
        if not charge.has("origin"):
            # Freeze the launch site in world space so the wreck can drift
            # out from underneath the plume. Never play missed offscreen cues.
            var source=g.tides.wreckage.section(w,charge.local.x)
            charge.origin=source.to_global(charge.local)
            if charge.origin.y<.055 or elapsed>.15:
                charge.skipped=true
                continue
            var where=Vector2(charge.origin.x,charge.origin.z)
            if heavy:
                g.powder.emit(g,"break",where,-8. if w.boss else -10.5,.79 if w.boss else .96,.28)
                g.powder.emit(g,"bass",where,-8.,.74,.2)
                g.powder.dip=maxf(.58,g.powder.dip)
                g.wildlife.shock(where,w.boss)
                g.wildlife.disturb(g,where,14.)
                g.surface.stamp(where,Vector2.from_angle(w.dir),5.9*w.size,4.8*w.size,3.,.57)
            else:
                g.powder.emit(g,"light",where,-13.5,.85+.21*charge.power,.16)
                g.powder.emit(g,"wood",where,-15.,.84,.19)
        if charge.get("skipped",false):continue
        var p=charge.origin
        var radius=w.size*charge.power*(.86 if heavy else .93)
        if heavy:fire.haze(p,radius*3.2,1.-smoothstep(.0,1.27,elapsed))
        detonate(charge,p,radius,elapsed/life,w.dir+charge.at)
        # The short white flash gives way to a weaker orange reflection.
        var pulse=.69*(1.-smoothstep(.025,.58 if heavy else .32,elapsed))
        pulse+=.31*(1.-smoothstep(.17,.47,elapsed/life))
        if pulse>.01:
            var brightness=(1.54 if heavy else .81)*(1. if g.d.flashes else .06)
            heat.append(Vector4(p.x,p.z,2.64*radius,brightness*pulse))

func muzzle_size(fx):
    if fx.get("enemy",false) or fx.get("escort",false):return .6
    return .73+.12*clampf(fx.get("weight",1.)-1.,0.,.75)

func contact_size(fx):
    if fx.get("critical",false) or fx.get("lethal",false) or fx.get("surface")==11:return 1.22
    return .81 if fx.get("surface",0) in [0,6,7,8,9] else .95

# Contact flame belongs to a rotating deck or broken hull. Detached chips and
# the outer pressure fan retain the original world-space point of impact.
func impact_position(g,fx):
    var origin=g.to3(fx.p,fx.get("h",.73))
    if not fx.has("anchor"):return origin
    if g.views.has(fx.ship_id):return g.views[fx.ship_id].node.to_global(fx.anchor)
    for w in g.tides.debris:
        if w.id==fx.ship_id and w.hull:
            return g.tides.wreckage.section(w,fx.anchor.x).to_global(fx.anchor)
    return origin

func update(g,home,force):
    contacts=0
    count=0
    detonations=0
    fired=0
    struck=0
    smoking=0
    sparks=0
    var guns=0
    var barrels=0
    heat.clear()
    fire.begin(g)
    water.begin(g)
    flight.begin(g)
    g.archery.draw(g,not home and g.finale<=0.)
    if force>.012 and g.mode=="play" and not g.ui.cover:
        gust.volume_db=linear_to_db(.61*force)
        if not gust.playing:gust.play()
    elif gust.playing:gust.stop()
    if not home or g.tab==g.TABS[1] or g.effects or g.shots:
        plume.set_shader_parameter("wind",Vector2.from_angle(g.wildlife.wind)*(.55+.79*g.wildlife.gust))
        plume.set_shader_parameter("flashes",1. if g.d.flashes else 0.)
        plume.set_shader_parameter("night",g.tides.night)
        plume.set_shader_parameter("detail",[.37,.57,.78,1.][g.d.quality])
        ordnance.set_shader_parameter("breeze",g.wildlife.wind)
        ordnance.set_shader_parameter("flashes",1. if g.d.flashes else 0.)
        ordnance.set_shader_parameter("detail",[.35,.55,.78,1.][g.d.quality])
        for fx in g.effects:
            if fx.t<0.:continue
            if fx.p.distance_squared_to(g.player.p)>1460.:continue
            if fx.kind not in ["gun","breach"] and not fx.has("contact"):continue
            var point=g.to3(fx.p,fx.get("h",.73))
            var heading=fx.get("axis",Vector2.RIGHT).angle()
            if fx.kind=="gun":
                discharge(fx,point,heading,muzzle_size(fx),1)
            elif fx.kind=="breach":
                discharge(fx,point,heading+PI,.84,2)
            else:
                var kind=fx.get("surface",0)
                if fx.t<2.23:discharge(fx,point,heading+PI,contact_size(fx),kind)
                if kind in [8,9] and fx.has("anchor") and fx.t>.08:
                    var cut=impact_position(g,fx)
                    if cut.y>.06:discharge(fx,cut,heading+PI,.52,12)
                if kind not in [3,4,5,8,9] and fx.has("anchor"):
                    var hole=impact_position(g,fx)
                    if hole.y>.035 and fx.t>=0. and fx.t<1.94 and contacts<bursts.instance_count:
                        var extent=contact_size(fx)
                        bursts.set_instance_transform(contacts,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*extent),hole))
                        bursts.set_instance_custom_data(contacts,Color(heading+PI,fx.t,0.,fx.seed*.125))
                        contacts+=1
                    if hole.y>.045 and fx.t>.36:discharge(fx,hole,heading+PI,.73,12)
        fireball.set_shader_parameter("steps",([6,8,12,17] if fire.crowded else [7,10,16,22])[g.d.quality])
        fireball.set_shader_parameter("flashes",1. if g.d.flashes else 0.)
        fireball.set_shader_parameter("night",g.tides.night)
        material.set_shader_parameter("breeze",g.wildlife.wind)
        material.set_shader_parameter("flashes",1. if g.d.flashes else 0.)
        material.set_shader_parameter("detail",[.26,.45,.71,1.][g.d.quality])
        if (not home or g.shots) and g.finale<=0.:projectiles(g)
        # New impacts always take priority over older smoke in dense fights.
        for index in range(g.effects.size()-1,-1,-1):
            var fx=g.effects[index]
            if fx.p.distance_squared_to(g.player.p)>1460.:continue
            var t=fx.t
            if t<0.:continue
            var span=duration(fx)
            var p=g.to3(fx.p,fx.get("h",.73))
            var axis=fx.get("axis",Vector2.RIGHT).angle()
            var element=fx.get("element",-1)
            var intensity=0.
            var size=1.
            match fx.kind:
                "pluck","stick":
                    if not fx.has("heard"):
                        fx.heard=true
                        g.powder.emit(g,"bow" if fx.kind=="pluck" else "stick",fx.p,-15. if fx.kind=="pluck" else -10.)
                "gun":
                    size=muzzle_size(fx)*.67
                    if not fx.has("heard"):
                        fx.heard=true
                        g.powder.report(g,fx)
                        g.wildlife.disturb(g,fx.p,5.6)
                    fire.haze(p,1.58,1.-smoothstep(.0,.28,t))
                    intensity=1.03
                "skim","spout","splash":
                    water.splash(g,fx)
                "hit":
                    if not fx.has("contact"):continue
                    p=impact_position(g,fx)
                    var material_id=fx.get("surface",0)
                    if fx.has("keg") and barrels<debris.instance_count:
                        var lift=t*(3.14-4.82*t)
                        var center=fx.keg+g.to3(fx.launch*t,lift)
                        if center.y>.01:
                            var spin=Basis.from_euler(Vector3(6.4*t,fx.yaw,4.1*t)).scaled(Vector3.ONE*fx.keg_scale)
                            debris.set_instance_transform(barrels,Transform3D(spin,center-spin*Vector3(.18,1.01,.61)))
                            barrels+=1
                        elif not fx.has("sunk"):
                            fx.sunk=true
                            var water=Vector2(center.x,center.z)
                            g.surface.stamp(water,fx.launch.normalized(),1.4,1.2,2.,.85)
                            g.powder.emit(g,"wash",water,-16.,1.07)
                    if material_id==g.battery.WATERLINE and t<.98:
                        water.jet(g,fx.p,axis+PI,t*1.4,fx.seed,.51,.24,1.35)
                        if not fx.has("wash"):
                            fx.wash=true
                            g.surface.stamp(fx.p,-fx.axis,1.87,1.14,2.,.89)
                    if material_id==g.battery.MAGAZINE and t>.42:
                        detonate(fx,p,.71,(t-.42)/2.42,axis)
                        if not fx.has("flare"):
                            fx.flare=true
                            g.powder.emit(g,"light",fx.p,-14.,.83)
                    if t>.43 and t<1.24 and material_id in [0,6,7,9,10,11] and not fx.has("chips"):
                        fx.chips=true
                        var side=fx.p-fx.axis*(.96+fx.seed*.13)
                        g.surface.stamp(side,fx.axis,.81,.54,2.,.49)
                        g.powder.emit(g,"wash",side,-22.,1.32,.21)
                    size=contact_size(fx)
                    if fx.has("eject") and guns<18:
                        var side=fx.eject.y
                        var port=g.battery.port(int(fx.eject.x),side)
                        var xz=fx.pivot+(port*fx.scale+Vector2(.34,side*2.81)*t).rotated(fx.ship_dir)
                        var height=fx.scale*.76+t*(3.44-6.8*t)
                        if height>0.:
                            var basis=Basis.from_euler(Vector3(t*8.,-fx.ship_dir,t*4.)).scaled(Vector3.ONE*.63*fx.scale)
                            ejected.set_instance_transform(guns,Transform3D(basis,g.to3(xz,height)))
                            guns+=1
                        elif not fx.has("dropped"):
                            fx.dropped=true
                            g.surface.stamp(xz,Vector2.RIGHT,1.83,1.83,3.,.89)
                            g.powder.emit(g,"wash",xz,-13.)
                        if not fx.has("clang"):
                            fx.clang=true
                            g.powder.emit(g,"metal",fx.p,-9.,.69)
                    intensity=.38 if material_id in [5,8] else 1.23
                    size*=.74
                "wreck","blast","burst":
                    size=2.82 if fx.kind=="wreck" else (1.77 if fx.kind=="blast" else 1.23)
                    if t<span:detonate(fx,p,size,t/span,axis+fx.seed,element)
                    # Dry powder bursts never trigger a second water column.
                    intensity=1.57
            var glow=.19 if fx.kind=="gun" else (.58 if fx.kind=="hit" else 1.74)
            if intensity>0. and t<glow:
                heat.append(Vector4(p.x,p.z,3.48*size,intensity*pow(1.-t/glow,2.)*(1. if g.d.flashes else .12)))
        if not home:g.bastions.particles(g,self)
        for w in g.tides.debris:foundering(g,w)
        for ship in g.views.values():
            if not ship.node.visible or ship.model.begins_with("beast"):continue
            if ship.water_speed>3.5 and (ship.id==g.player.id or (g.d.quality>=2 and ship.water_speed>6.)):
                var rush=smoothstep(3.5,8.5,ship.water_speed)
                var forward=Vector2.from_angle(ship.dir)
                for side in [-1,1]:
                    var bow=ship.p+(forward*2.25+forward.orthogonal()*side*.74)*ship.size
                    add(g.to3(bow,.09),7 if side>0 else 8,ship.size*rush,fposmod(g.clock*1.74+.23*side,1.),ship.dir)
            var wear=ship.get("weathering",0.)
            if ship.has("leak") and wear>.38 and g.clock>=ship.get("drip",-1.):
                ship.drip=g.clock+.33
                var leak=ship.node.to_global(ship.leak)
                g.surface.stamp(Vector2(leak.x,leak.z),Vector2.from_angle(ship.dir),1.36*ship.size,1.34*ship.size,2.,.78)
            if ship.has("leak") and wear>.49:
                var leak=ship.node.to_global(ship.leak)
                water.jet(g,Vector2(leak.x,leak.z),ship.dir,fposmod(g.clock*1.6+ship.id*.13,1.3),ship.phase,.18*ship.size,.1)
            deck_fire(ship.id,ship.node,ship.node,ship.get("ignition",Vector3(-1.23,1.16,.72)),ship.size,ship.get("smolder",0.),0.,null,ship.p.distance_squared_to(g.player.p)>115.)
    water.finish()
    fire.finish()
    ejected.visible_instance_count=guns
    debris.visible_instance_count=barrels
    bursts.visible_instance_count=contacts
    jets.visible_instance_count=fired
    vents.visible_instance_count=smoking
    strikes.visible_instance_count=struck
    impacts.visible_instance_count=count
    clouds.visible_instance_count=detonations
    balls.visible_instance_count=sparks
    trails.visible_instance_count=sparks
    flight.marks.visible_instance_count=sparks if g.d.quality>0 else 0
    if heat.size()>3:heat.sort_custom(func(a,b):return a.w>b.w)
    for i in 3:
        var key="heat"+str(i)
        var value=heat[i] if i<heat.size() else Vector4.ZERO
        g.models.ocean.set_shader_parameter(key,value)
        g.models.lights.set_pixel(i,0,Color(value.x,value.y,value.z,value.w))
    g.models.sources.update(g.models.lights)

