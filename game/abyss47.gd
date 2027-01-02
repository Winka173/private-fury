extends RefCounted
const N=24
var lost=[]
var strikes=[]
var entry={}
func clear():
    for body in lost:body.node.queue_free()
    lost.clear()
    for s in strikes:s.arm.queue_free()
    strikes.clear()
    entry={}
    prev=-1.

const Rigged=preload("res://rigged.gd")
const Titan=preload("res://titan.gd")
const Foes=preload("res://fury/foes.gd")
# One door for every sea beast: the big ones in rigged.gd, the small guard shark in titan.gd. Loose arms of the Kraken here.
func beast(g,head,model,big):
    if big and Rigged.KIND.has(model):return Rigged.rig(g,head,model)
    if model=="beast1":return feeler(head)
    if model.begins_with("beast_"):return Foes.rig(g,head,model)
    return Titan.rig(g,head)

# An arm on its own: the guards of the Kraken.
func feeler(head):
    var arm=Rigged.tentacle(head.layers)
    head.mesh=null
    head.add_child(arm)
    head.material_override=arm.get_meta("coat")
    return {"node":head,"arm":arm,"age":0.,"stage":0,"yaw":0.,"big":false}

func pose(g,body,t:float,cast:float,anger:float,light:float,dying:float=0.,intro:bool=false):
    if body.has("foe"):
        Foes.paint(g,body,light,dying,0.,0.)
        return
    if body.has("rig"):
        Rigged.pose(g,body,t,body.get("act",{}),light,dying,intro,body.get("dt",.016))
        return
    if body.has("beast"):
        Titan.pose(g,body,t,Titan.drive({},cast),light,dying,body.get("dt",.016))
        return
    # Detached guard arm. It leans toward its prey, opens and coils back.
    var sweep:float=smoothstep(-.7,-.1,cast)*(1.-smoothstep(.06,.8,cast))
    var attack:float=smoothstep(.0,.34,cast)*(1.-smoothstep(.37,1.24,cast))
    var points=PackedVector3Array([Vector3(0.,-.27,0.)])
    var tip:Vector3=points[0]
    for j in N:
        var u:float=(j+.5)/N
        var bend:float=1.47+.36*sin(2.4*t-5.*u)+.94*sweep-.84*attack
        bend+=smoothstep(.28,1.,u)*(1.55*sin(2.3*t-1.13)-1.2*attack+1.43*dying)
        tip+=Vector3(cos(bend),sin(bend),.27*sin(5.*u-1.6*t)).normalized()*.211
        points.append(tip)
    Rigged.lash(body.arm,points,1.,.5*sin(t*1.3))
    var m:ShaderMaterial=body.node.material_override
    m.set_shader_parameter("clock",t)
    m.set_shader_parameter("night",g.tides.night)
    m.set_shader_parameter("charge",sweep)
    m.set_shader_parameter("bolt",light)
    m.set_shader_parameter("flash",body.get("pain",0.)*3.)
    m.set_shader_parameter("frost",body.get("ice",0.))
    m.set_shader_parameter("fadeout",dying)

# A king no longer loses parts. He grows fiercer with each act of the fight instead.
func anger_of(boat):return maxi(boat.stage,boat.king.act-1) if boat.has("king") else boat.stage

func swim(g,boat,dt,light):
    var body=boat.deep
    if body.has("foe"):
        Foes.swim(g,boat,body,dt,light,boat.ice>0. or g.buff("freeze"))
        return
    var target=(g.player.p-boat.p).angle()
    if not body.has("start"):
        body.yaw=-target
        body.start=g.clock
    # The Phoenix in her egg runs on the same clock as ice. She is not frozen.
    var hatching:bool=boat.get("egg",false) and not boat.get("reborn",false)
    body.egg=hatching
    body.hatch=clampf(1.-boat.ice/12.,0.,1.)
    var frozen=(boat.ice>0. and not hatching) or g.buff("freeze")
    if not frozen:
        body.age+=dt
        if body.has("rig"):Rigged.turn(body,-target,dt)
        else:body.yaw=rotate_toward(body.yaw,-target,dt*1.64)
    var t=body.age+boat.id*2.891
    var phase=g.r.time-boat.get("cast47",-8.)
    if not frozen and phase>1.62 and boat.reload>0. and boat.reload<.76:phase=-boat.reload
    var act=boat.get("act",{})
    if act.get("attack",0.)>.02:phase=lerpf(-.05,.30,act.attack)
    elif act.get("windup",0.)>.02:phase=lerpf(-.76,-.11,act.windup)
    if frozen:phase=body.get("cast",phase)
    body.cast=phase
    if body.has("rig"):
        prowl(g,boat,body,t,phase,target,0. if frozen else dt,light)
        return
    if body.has("beast"):
        roam(g,boat,body,t,phase,dt,light,target)
        return
    var snap=smoothstep(.02,.38,phase)*(1.-smoothstep(.36,1.19,phase))
    var node=body.node
    body.stage=anger_of(boat)
    body.parts=boat.get("parts",[1.,1.,1.])
    body.pain=minf(boat.flash, .16) if g.d.flashes else .0
    body.ice=g.rime.hold(g,boat)
    node.rotation=Vector3(.048*sin(t*2.1),body.yaw,.076*cos(t*1.54)-.16*snap)
    node.position.y+=boat.size*(.15*sin(t*2.67)-.42*snap+.12-6.2*act.get("submerge",0.))
    pose(g,body,t,phase,body.stage,light)
    if dt>0 and g.clock>=body.get("foam",0.):
        body.foam=g.clock+.18
        g.surface.stamp(boat.p,Vector2.from_angle(target),2.3*boat.size,2.3*boat.size,6.,.43)

# The small guard shark.
func roam(g,boat,body,t,phase,dt,light,target):
    var node=body.node
    body.act=Titan.drive(boat,phase)
    body.dt=dt
    body.pain=minf(boat.flash,.16) if g.d.flashes else 0.
    body.ice=g.rime.hold(g,boat)
    Titan.pose(g,body,t,body.act,light,0.,dt)
    node.rotation=Vector3(.03*sin(t*1.7)+.25*body.now.lean,body.yaw,0.)
    # sea.gd bobs every beast. Here each one gets its own height.
    node.position.y+=boat.size*(.20+.06*sin(t*1.6)-4.6*body.now.submerge)
    if dt>0 and g.clock>=body.get("foam",0.) and body.now.submerge<.6:
        body.foam=g.clock+.18
        g.surface.stamp(boat.p,Vector2.from_angle(target),1.9*boat.size,1.9*boat.size,6.,.34)

func prowl(g,boat,body,t,phase,target,dt,light):
    var node=body.node
    if dt>0. or not body.has("act"):body.act=Rigged.drive(boat,body,Rigged.foresee(g,boat,body,phase))
    body.dt=dt
    body.busy=boat.get("away",[0.,0.])
    body.stage=anger_of(boat)
    if not boat.get("act",{}).has("rage"):body.act.rage=clampf(body.stage/3.,0.,1.)
    body.parts=boat.get("parts",[1.,1.,1.])
    body.pain=minf(boat.flash,.16) if g.d.flashes else 0.
    body.ice=g.rime.hold(g,boat)
    body.full=node.scale.x/maxf(.01,boat.size)
    node.rotation=Vector3(.025*sin(t*1.1),body.yaw,0.)
    var spec=Rigged.SPEC[body.beast]
    # The bird has the height of her wing beat in her clips; the swell hardly lifts her.
    if spec.has("fly"):node.position.y*=.4
    node.position.y+=boat.size*(spec.float+spec.bob*sin(t*1.6)-spec.deep*clampf(body.now.get("submerge",0.),0.,1.1))
    pose(g,body,t,phase,body.stage,light)
    var now=body.now
    if dt>0 and g.clock>=body.get("foam",0.) and now.submerge<.6:
        body.foam=g.clock+.18
        var width=5.4 if body.beast in ["seagod","kraken","turtle","eater","scorpion","collector","drafter"] else 3.6
        if not spec.has("fly"):g.surface.stamp(boat.p,Vector2.from_angle(target),width*boat.size,width*boat.size,6.,.36)
        if now.attack>.55:
            for i in [0,7]:
                var tip=body["elbow"+str(i)]
                g.surface.stamp(Vector2(tip.x,tip.z),Vector2.from_angle(target),2.7,2.1,2.,.81)

func sink(g,foe):
    var v=g.views.get(foe.id)
    if not v or not v.has("deep"):return
    var body=v.deep
    g.views.erase(foe.id)
    v.wake.queue_free()
    v.mirror.queue_free()
    body.node.show()
    body.node.material_override.set_shader_parameter("flash",0.)
    body.pain=0.
    body.start=g.clock
    body.origin=body.node.position
    # The Star Eater takes its time: it is pulled apart by the light, not by the sea.
    body.span=(5.2 if body.get("beast","") in ["eater","collector","drafter"] else 3.9) if foe.boss else 2.15
    lost.append(body)

# A separate submerged strike emerges beside the point of impact, swings
# through that point on the damage frame, then withdraws into the undertow.
func strikes_at(g,zone,angle):
    var arm=Rigged.tentacle(1)
    g.add_child(arm)
    arm.rotation.y=-angle
    var axis=Vector2.from_angle(angle)
    arm.position=g.to3(zone.p-axis*3.43,-.62)
    strikes.append({"arm":arm,"end":zone.end,"p":zone.p,"axis":axis,"stamp":false})

# An arm that stands up out of the water, falls flat along x and slides back under.
func whip(rise,fold,retreat,dt):
    var line=PackedVector3Array()
    for j in N+1:
        var u=float(j)/N
        var p=Vector3(.85*u+1.38*sin(4.37*u),4.71*u+.46*sin(4.*u),.46*sin(u*6.+dt*2.8))
        var q=Vector3(4.5*u,.8*u+.54*sin(PI*u),.15*sin(TAU*u))
        p=p.lerp(q,fold)
        p.y-=5.7*(1.-rise)+2.1*retreat+.56*smoothstep(-.06,.1,dt)
        p.x-=retreat*u*2.
        line.append(p)
    return line

# The same arm, large, for the Kraken's slam down a lane.
func slam(g,key,p,angle,dt):
    if not g.extras.has(key):
        g.extras[key]=Rigged.tentacle(1)
        g.add_child(g.extras[key])
    var arm=g.extras[key]
    g.visual_extra(key,"",p,1.9,-1.1,angle)
    arm.scale=Vector3.ONE*1.9
    Rigged.lash(arm,whip(smoothstep(-.95,-.4,dt),smoothstep(-.34,.02,dt),smoothstep(.16,.45,dt),dt),1.,0.)
    wet(g,arm)

func wet(g,arm):
    var mat=arm.get_meta("coat")
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)

var prev=-1.
func update(g):
    for body in lost.duplicate():
        var elapsed=g.clock-body.start
        var a=elapsed/body.span
        if a>=1.:
            body.node.queue_free()
            lost.erase(body)
            continue
        body.node.position=body.origin+Vector3.DOWN*(7.2*smoothstep(.08,1.,a))*body.node.scale.x
        if body.has("beast"):
            # The Phoenix falls out of the air, the swimmers fold and go down.
            body.dt=g.get_process_delta_time()
            if body.beast=="eater":
                body.node.position=body.origin+Vector3.DOWN*(1.2*smoothstep(.1,.5,a))*body.node.scale.x
                body.home=body.get("home",body.node.scale)
                body.node.scale=body.home*maxf(.001,1.-smoothstep(.48,.68,a))
            elif body.beast=="collector":
                # He lets go and takes his hands home, slowly.
                var up=pow(smoothstep(.30,1.,a),1.6)
                body.node.position=body.origin+Vector3(0.,17.*up,-15.*up)*body.node.scale.x
            elif body.beast=="drafter":
                # It kneels, and goes into the wet paper to the brim of its hat.
                body.node.position=body.origin+Vector3.DOWN*(7.5*pow(smoothstep(.42,1.,a),1.5))*body.node.scale.x
            elif body.beast=="margin":
                # It lies down in its margin and is a drawing again. Then the ink runs.
                body.home=body.get("home",body.node.scale)
                var flat=smoothstep(.16,.44,a)
                body.node.position=body.origin+Vector3.DOWN*(.55*smoothstep(.80,1.,a))*body.home.x+Vector3.UP*.05
                body.node.scale=Vector3(body.home.x,body.home.x*lerpf(1.,.045,flat),body.home.z)
                for mat in body.coats:mat.set_shader_parameter("ink",flat)
            elif body.beast=="phoenix":body.node.position=body.origin+Vector3.DOWN*(6.2*pow(smoothstep(.10,1.,a),1.5))*body.node.scale.x
            else:body.node.position=body.origin+Vector3.DOWN*(4.4*smoothstep(.34,1.,a))*body.node.scale.x
        body.node.rotation=Vector3(.34*a,body.yaw+.84*a,-.42*a) if body.get("beast","") not in ["collector","margin","drafter"] else Vector3(0.,body.yaw,0.)
        # Each ruler has a last pose of its own.
        if body.has("beast"):Foes.Farewell.rest(body,a)
        if body.has("foe"):Foes.founder(body,a)
        pose(g,body,body.age+elapsed,-3.,body.stage,0.,a)
        if g.clock>=body.get("foam",0.):
            body.foam=g.clock+.155
            var axis=Vector2.from_angle(elapsed*8.21)
            g.surface.stamp(Vector2(body.origin.x,body.origin.z)+axis*1.4,axis,3.1,2.2,2.,.5-a*.35)
    if g.mode in ["victory","result"]:
        for s in strikes:s.arm.queue_free()
        strikes.clear()
        return
    for j in g.r.hazards.size():
        var hazard=g.r.hazards[j]
        var tip=hazard[0]
        if tip.distance_squared_to(g.player.p)>625.:continue
        if hazard.size()>2:
            var a=g.clock*2.7+j
            var key="barb"+str(j)
            if not g.extras.has(key):
                g.extras[key]=Rigged.tentacle(1)
                g.add_child(g.extras[key])
            var barb=g.extras[key]
            g.visual_extra(key,"",tip,.95,-.27+.13*sin(a),a)
            barb.scale=Vector3.ONE*.95
            barb.rotation.z=.54*sin(a+.4)
            var line=PackedVector3Array()
            for k in N+1:
                var u=k/float(N)
                line.append(Vector3(.32*sin(6.*u+a),2.03*u-.83,.24*sin(4.*u-a)))
            Rigged.lash(barb,line,.6,.4*sin(a))
            wet(g,barb)
        else:g.visual_extra("mine"+str(j),"deep47_mine",tip,.96,.21+.105*sin(g.clock*3.+j),.67*g.clock)
        if int(g.clock*6.)!=int(prev*6.):
            g.surface.stamp(tip,Vector2.RIGHT,1.6,1.2,8.,.97)
    for z in g.r.zones:
        if not z.get("arm47",false) and int(g.clock*9.)!=int(prev*9.):
            var a=z.p.x+z.p.y+g.clock*4.1
            var axis=Vector2.from_angle(a)
            var depth=1.-smoothstep(.0,1.75,z.end-g.r.time)
            g.surface.stamp(z.p+axis*.38,axis,1.7+depth*1.8,1.4,2.,.29+depth*.71)
        if not z.get("arm47",false):continue
        if z.end-g.r.time>1.63 or z.p.distance_squared_to(g.player.p)>576.:continue
        if strikes.any(func(s):return s.end==z.end and s.p==z.p):continue
        strikes_at(g,z,z.angle47)
    prev=g.clock
    for s in strikes.duplicate():
        var dt=g.r.time-s.end
        if dt>1.17 or g.mode in ["victory","result"]:
            s.arm.queue_free()
            strikes.erase(s)
            continue
        var rise=smoothstep(-1.59,-.67,dt)
        var fold=smoothstep(-.52,.025,dt)
        var retreat=smoothstep(.04,1.14,dt)
        Rigged.lash(s.arm,whip(rise,fold,retreat,dt),1.,0.)
        wet(g,s.arm)
        if not s.stamp and dt>-.93:
            s.stamp=true
            g.surface.stamp(s.p-s.axis*3.43,s.axis,3.,2.,2.,.94)
