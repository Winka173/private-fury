extends RefCounted
const Crew=preload("res://crew.gd")
const Fleet=preload("res://fury/fleet_data.gd")
# Archers shoot between volleys. Their timer lives in the save, independent of the powder reload.
const SPEED=17.5
const PERIOD=.46
const RANGE=14.
# The bow: reach, seconds between flights, weight of an arrow and its speed. Bow 0 is the one every ship starts with.
# A flight is as much lighter as it comes sooner, so all three do the same work at their own best distance.
const REACH=[14.,10.,18.]
const RHYTHM=[1.,.68,1.55]
const FLIGHT=[17.5,17.5,21.5]
var batch
var slipstream
var count=0

func station(index,total,forward=false):
    if forward:return Vector2(1.29,.53 if index%2==0 else -.53)
    var x=-1.33+2.57*index/maxi(1,total-1) if total>1 else .49
    return Vector2(x,.47 if index%2==0 else -.47)

func crew(g,b,total):
    for j in total:
        var name="Archer"+str(j)
        var actor=b.node.get_node_or_null(name)
        if not actor:
            actor=Crew.make(g,"archer",g.pilot if b.id==g.player.id and "pilot" in g else -1,g.r.zone,j+1)
            actor.name=name
            b.node.add_child(actor)
            if b.id==g.player.id and "pilot" in g:Crew.mixed(actor,g.pilot,j)
        var loc=station(j,total,b.get("fore_archers",false))
        if b.id==g.player.id and "dock" in g:
            # The captain's archers hold the bow he chose.
            var hold=g.dock.bow if g.mode=="home" else g.r.get("bow",0)
            if actor.get_meta("bow",0)!=hold:
                actor.set_meta("bow",hold)
                actor.mesh=g.models.make_mesh("crew_archer"+["","1","2"][hold])
        var age=g.r.get("time",0.)-b.get("draw"+str(j),-10.)
        if b.has("armament"):actor.scale=Vector3.ONE*(.82/b.size)
        var turn=b.get("bow_dir",signf(loc.y)*PI*.5)
        var resting="idle"
        if b.id==g.player.id and "pilot" in g:
            # Along the rail, no two alike. Arrows still leave from station().
            var dice=fposmod(j*.618+.13,1.)
            actor.scale=Vector3.ONE*minf(1.02,.82/b.size)*(.93+.13*dice)
            loc.x+=(.16*dice-.08)*float(total>3)
            loc.y=signf(loc.y)*(.60+.05*dice+.9*(Fleet.BEAM[g.pilot]-1.))
            if g.mode=="home":
                turn+=(dice-.5)*1.5+.25*sin(g.clock*.31+j*2.)
                resting=["idle","spy","brace","idle","load"][int(fposmod(j*2+floorf(g.clock*.13+dice),5.))]
        actor.position=Vector3(loc.x,.91+.057*absf(loc.x),loc.y)
        actor.rotation.y=-turn
        actor.rotation.z=exp(-age*11.)*.10
        var glad=g.r.get("time",g.clock) if g.mode!="home" else g.clock
        glad-=b.get("cheer_at",-9.)
        Crew.act(g,actor,"cheer" if glad>=0. and glad<2.2 else ("shoot" if b.has("bow_dir") and age<1.2 else resting),g.get_process_delta_time())

func volley(g,b,target,dt):
    var main=b.id==g.player.id
    var friendly=main or b.role==-1
    var timer=g.r if main else b
    var level=g.level(0) if main else (g.level(7) if friendly else 1)
    var count=g.battery.complement(g,b).y
    if not count or (main and level<=0):return
    var bow=g.r.get("bow",0) if main else 0
    var reach=REACH[bow] if main else (10. if friendly else 8.6)
    var cadence=PERIOD/(1.+.022*level)+.049*(count-1) if main else (1.31 if friendly else 2.49)
    if main and g.r.get("arrow",0):cadence*=1.36
    cadence*=RHYTHM[bow]
    timer.bow_cd=maxf(0.,timer.get("bow_cd",.38 if main else 1.07+.15*(absi(b.id)%5))-dt)
    if not target or target.hp<=0 or target.p.distance_squared_to(b.p)>reach*reach:return
    if timer.bow_cd>0.:return
    var pending=timer.get("remaining_bows",0)
    if pending<=0:
        if timer.get("battery",[]) or (not g.r.has("fury") and b.get("fired_at",-2.)+.18>g.r.time):return
        pending=count
        timer.quarry=target.id
        timer.bow_lanes=g.battery.lanes(g,count)
    if target.id!=timer.quarry:
        timer.remaining_bows=0
        timer.bow_cd=.13
        return
    timer.remaining_bows=pending-1
    timer.bow_cd=.064 if pending>1 else cadence-.064*(count-1)
    var index=count-pending
    var lanes=timer.get("bow_lanes",[])
    var lane=lanes[index] if index>=0 and index<lanes.size() else 0.
    var port=station(index,count,b.get("fore_archers",false)).rotated(b.dir)*b.size
    b["draw"+str(index)]=g.r.time
    var start=b.p+port
    var speed=FLIGHT[bow] if friendly else 8.8
    var offset=g.battery.aim_offset(start,target,lane)*(.82 if friendly else .49)
    var axis=g.lead(start,target,speed,offset)
    b.bow_dir=axis.angle()-b.dir
    # Retain a light hit even with many archers, without multiplying DPS by crew size.
    var power=(10.+2.25*(level-1))*g.strength()*g.r.power[0]*(1.43 if g.evolved(0) else 1.)*(1.+.22*(count-1))/count
    if not main:power=4.*g.strength()/count if friendly else (4.+g.r.zone*.35)/count
    var span=maxf(1.,start.distance_to(target.p+offset))
    g.shots.append({"arrow":true,"good":friendly,"start":start,"p":start,"v":axis*speed,
        "life":minf(18.,span+3.)/speed,"age":0.,"type":-1,"damage":power,"pierced":[],
        "flight":span,"lift":minf(.013*span*span,minf(span*.15,2.18)),"h0":1.35*b.size,"h1":target.size*.98})
    if main and g.r.has("arrow"):
        g.shots[-1].damage*=[1.,2.,3.5,5.][g.r.arrow_grade]
        g.shots[-1].hook=g.r.arrow==1
        g.shots[-1].double=g.r.arrow==2
        if bow:
            # Blows are whole numbers, so what a lighter or heavier arrow is owed is carried to the next one.
            var due=ceili(g.shots[-1].damage)*RHYTHM[bow]+g.r.get("bow_owed",0.)
            g.shots[-1].damage=floorf(due)
            g.r.bow_owed=due-floorf(due)
            if due<1.:
                # Less than one point is owed: this archer holds his arrow for the next flight.
                g.shots.pop_back()
                return
        if g.r.arrow==2:
            g.shots[-1].life=(REACH[bow]+3.)/speed
            g.shots[-1].flight=REACH[bow]+3.
    g.effect(start,"pluck")

func land(g,e,point,axis):
    g.effect(point,"stick")
    if e.id!=g.player.id:return
    if not e.has("arrows"):e.arrows=[]
    if e.arrows.size()>=4:e.arrows.pop_front()
    var p=(point-e.p).rotated(-e.dir)/e.size
    e.arrows.append([p,axis.angle()-e.dir,g.r.time])

func mesh():
    var s=SurfaceTool.new()
    s.begin(Mesh.PRIMITIVE_TRIANGLES)
    # Shaft, forged head and split feather vanes. Two crossed planes retain a silhouette edge-on.
    for n in [Vector3.UP,Vector3.BACK]:
        s.set_color(Color("ffd069") if n==Vector3.BACK else Color("462315"))
        for v in [Vector2(-.48,-.023),Vector2(.24,-.023),Vector2(.24,.023),Vector2(-.48,-.023),Vector2(.24,.023),Vector2(-.48,.023)]:
            s.add_vertex(Vector3.RIGHT*v.x+n*v.y)
        s.set_color(Color("fffdf4"))
        for v in [Vector2(.21,-.072),Vector2(.45,0),Vector2(.21,.072)]:
            s.add_vertex(Vector3.RIGHT*v.x+n*v.y)
        s.set_color(Color("fff3d1"))
        for sign_y in [-1.,1.]:
            for v in [Vector2(-.55,.077),Vector2(-.25,.0),Vector2(-.48,.0)]:
                s.add_vertex(Vector3.RIGHT*v.x+n*v.y*sign_y)
    return s.commit()

func setup(g):
    var mat=StandardMaterial3D.new()
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.vertex_color_use_as_albedo=true
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    batch=g.artillery.batch(g,mesh(),mat,72)
    var air=ShaderMaterial.new()
    air.shader=preload("res://slipstream.gdshader")
    slipstream=g.artillery.batch(g,QuadMesh.new(),air,batch.instance_count)

func pose(p,axis,scale_factor,ally=true):
    if count>=batch.instance_count:return
    var across=axis.cross(Vector3.UP).normalized()
    var basis=Basis(axis,across.cross(axis),across).scaled(Vector3.ONE*scale_factor)
    batch.set_instance_transform(count,Transform3D(basis,p))
    batch.set_instance_color(count,Color.WHITE if ally else Color("ff7954"))
    count+=1

func draw(g,active):
    count=0
    var streaks=0
    if active:
        for s in g.shots:
            if not s.has("arrow"):continue
            if count>=batch.instance_count:break
            var t=clampf(s.p.distance_to(s.start)/s.flight,0.,1.22)
            var h=lerpf(s.h0,s.h1,t)+4.*s.lift*t*(1.-t)
            var slope=(s.h1-s.h0+4.*s.lift*(1.-2.*t))/s.flight
            var head=g.to3(s.p,maxf(.05,h))
            var dir=s.v.normalized()
            var axis=g.to3(dir,slope).normalized()
            pose(head,axis,.5,s.good)
            # Trace the actual previous arc, stopping at the fletching. Never extend past the bow.
            var back=minf(t*s.flight,s.v.length()*.08)
            if back<.21 or h<=.05:continue
            var u=t-back/s.flight
            var prev_h=lerpf(s.h0,s.h1,u)+4.*s.lift*u*(1.-u)
            var prev=g.to3(s.p-dir*back,maxf(.05,prev_h))
            var tip=head-axis*.15
            var delta=tip-prev
            var side=delta.cross(Vector3.UP).normalized()
            var shape=Basis(delta,side.cross(delta).normalized(),side)
            slipstream.set_instance_transform(streaks,Transform3D(shape,(prev+tip)*.5))
            slipstream.set_instance_color(streaks,Color.WHITE if s.good else Color("ff8762"))
            streaks+=1
        for ship in g.views.values():
            if ship.id!=g.player.id or not ship.node.visible:continue
            for a in ship.get("arrows",[]):
                var t=g.r.time-a[2]
                if t>2.46:continue
                var head=ship.node.to_global(Vector3(a[0].x,.92,a[0].y))
                var dir=g.to3(Vector2.from_angle(a[1]+ship.dir),-.29+.15*sin(t*71.)*exp(-13.*t)).normalized()
                var size=.265*(1.-smoothstep(2.,2.46,t))
                pose(head-dir*size*.38,dir,size)
    slipstream.visible_instance_count=streaks
    batch.visible_instance_count=count

