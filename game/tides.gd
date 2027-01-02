extends RefCounted

# Ambient objects are render-only. The combat clock and random stream never depend on them.
var lamps=[]
var traffic=[]
var workers=[]
var debris=[]
var wreckage=preload('res://wreckage.gd').new()
var night=0.
var amber=0.
var glow=0.
var pier_time=0.

func clear():
    for wreck in debris:
        release_parts(wreck)
    debris.clear()
    if wreckage.chips:wreckage.chips.visible_instance_count=0
    if wreckage.contact_shadows:wreckage.contact_shadows.visible_instance_count=0
    workers.clear()
    traffic.clear()
    lamps.clear()

func build_pier(g):
    for sign_x in [-1.,1.]:
        for z in [2.04,4.99,8.96]:
            var p=g.home_center+Vector2(sign_x*.82,z)
            g.prop("life_lamp",p,.79,.947)
            lamps.append([p,2.11,false])
    if g.d.build[5] and g.d.isles.get(5,0)==g.ward:
        var scale_factor=.81+.029*g.d.build[5]
        lamps.append([g.plot_pos(5),.9+scale_factor*(.11+5.72*.68),true])
    if g.tab!="Cảng":return
    for i in 3:
        var body=g.prop("life_worker"+str(i),g.home_center,.98)
        for side in [-1.,1.]:
            var leg=g.models.make("life_leg")
            body.add_child(leg)
            leg.position=Vector3(0,.23,.054*side)
        workers.append(body)
    for j in 2:
        var ferry=g.prop("life_ferry",g.home_center,.63+.13*j)
        traffic.append(ferry)

func port_traffic(g):
    for j in workers.size():
        var body=workers[j]
        var a=pier_time*(.32+.048*j)+j*2.11
        var length_z=2.68 if j!=2 else 1.83
        var z=4.52+length_z*sin(a)
        if j==2:z+=1.77
        var walk=sin(a*22.)*abs(cos(a))
        var p=g.home_center+Vector2((j-1)*.33,z)
        body.position=g.to3(p,.95+abs(walk)*.035)
        body.rotation.y=-PI*.5*tanh(8.*cos(a))
        body.get_child(0).rotation.z=.61*walk
        body.get_child(1).rotation.z=-.61*walk
    for j in traffic.size():
        var ferry=traffic[j]
        var a=pier_time*(.076+.018*j)+j*2.8
        var pos=Vector2(3.42+sin(a)*9.,10.77+cos(a)*.94) if j==0 else Vector2(8.72+cos(a)*1.06,1.85+sin(a)*4.46)
        var v=Vector2(9.*cos(a),-.94*sin(a)) if j==0 else Vector2(-1.06*sin(a),4.46*cos(a))
        # Leave the turning circle clear even for a fully rigged flagship.
        if g.player.has("armament"):
            pos+=Vector2(0,4.25) if j==0 else Vector2(1.56,0)
        ferry.position=g.to3(g.home_center+pos,.055+.034*sin(g.clock*2.+a))
        ferry.rotation=Vector3(.066*sin(g.clock*1.7+a),-v.angle(),.05*cos(g.clock*1.23+a))

# Local deck coordinates until the charge fires. Times are independent of
# the gameplay random stream, so simultaneous kills do not pulse in unison.
func charges(foe,cut,side,style,instant,dice):
    var variation=sin(foe.phase*5.+foe.id*1.72)
    var end=1. if cut.x>=0. else -1.
    var schedule=[]
    var heavy=foe.boss or foe.role==8
    if instant:
        # Ignite at the cut, then let separate sections flare up as they drift apart.
        var seam=1.02 if end>0. else -.92
        schedule.append({"at":0.,"local":Vector3(seam,1.06,.19*side),"power":dice.randf_range(1.87,2.16)* (1.19 if heavy else 1.)})
        var next=dice.randf_range(.42,.82)
        var positions=[-1.68*end,1.83*end,.12] if style==6 else [-1.68*end,1.83*end]
        for i in dice.randi_range(2 if heavy else 1,positions.size()):
            var origin=Vector3(positions[i]+dice.randf_range(-.21,.21),1.09,dice.randf_range(-.46,.46))
            schedule.append({"at":next,"local":origin,"power":dice.randf_range(.71,1.15)})
            next+=dice.randf_range(.56,.95)
        return schedule
    var main=3.06+variation*.45+(.68 if heavy else 0.)
    schedule.append({"at":.63+.17*variation,"local":Vector3(1.63*end,1.1,.64*side),"power":.72})
    schedule.append({"at":1.54-.21*variation,"local":Vector3(-1.28*end,1.24,-.5*side),"power":1.04})
    if heavy or style==5:
        schedule.append({"at":2.22+.16*variation,"local":Vector3(-1.91,1.34,.46*side),"power":.89})
    schedule.append({"at":main,"local":Vector3(.41*end,1.24,.17*side),"power":2.29 if heavy else 1.85})
    return schedule

func remember_ship(g,foe):
    if foe.model.begins_with("beast") or not g.views.has(foe.id):return
    if not g.views[foe.id].node.visible:return
    # Only detach the render mesh. The defeated actor is removed by the usual combat logic.
    g.models.damage_strip(g,g.views[foe.id],foe)
    var hull=g.views[foe.id].node
    var wake=g.views[foe.id].wake
    var mirror=g.views[foe.id].mirror
    var speed=g.views[foe.id].water_speed
    g.views.erase(foe.id)
    var cut=foe.get("cut",Vector3(-.9,.83,.73))
    var side=1. if foe.get("ignition",cut).z>=0. else -1.
    var dice=RandomNumberGenerator.new()
    dice.seed=hash([foe.id,foe.phase,cut])
    var style=dice.randi_range(0,6)
    if style==5:style=0
    if foe.boss or foe.role==8:
        if dice.randf()<.55:style=6
    if style not in [0,6]:
        if foe.burn>0.:style=3
        elif cut.x>2.2:style=2
    if not foe.boss and cut.y<.43 and dice.randf()<.58:style=1 if absf(cut.x)<1.46 else 2
    style=foe.get("fate",style)
    var powder=foe.get("detonated",false) or foe.get("cooked",false)
    if powder:style=5
    # Scripted powder chains have their own delayed blast and deal real damage.
    var instant=not powder and foe.get("instant_break",not foe.has("fate") and dice.randf()<.33)
    if instant and not foe.has("fate"):style=6 if dice.randf()<.42 else 0
    var schedule=charges(foe,cut,side,style,instant,dice)
    if not instant and style in [1,2] and cut.y<.43 and not foe.boss:
        for charge in schedule:charge.power*=.34
    var break_at=0. if instant else schedule[-1].at
    hull.material_override.set_shader_parameter("fallen",side)
    # Only the ship's existing momentum and the current carry the wreck.
    var current=Vector2.from_angle(g.wildlife.wind)*(.058+.072*g.wildlife.gust)
    var span=dice.randf_range(12.,17.) if foe.boss else (dice.randf_range(10.,15.) if foe.role==8 else dice.randf_range(8.4,13.))
    var drive=foe.v.limit_length(3.)*.84
    var initial=foe.get("smolder",0.)
    var ignite=foe.burn>0. or style==5 or initial>.18
    # A fallen king is on screen for three seconds: he breaks and heels within them.
    var king=foe.boss and g.r.has("fury")
    if king:
        span=6.5
        for charge in schedule:charge.at*=.47
        break_at*=.47
    debris.append({"charges":schedule,"break_at":break_at,"instant":instant,
        "force":dice.randf_range(1.08,1.36) if instant else dice.randf_range(.93,1.08),
        "wake":wake,"mirror":mirror,"speed":speed,"charred":ignite,"initial":initial,"smolder":initial,"start_y":hull.position.y,"pitch":hull.rotation.z,
        "flood_at":dice.randf_range(.12,.29)*(.4 if king else 1.),"dive_at":dice.randf_range(.61,.75)*(.55 if king else 1.),
        "bow_first":dice.randf()<.5,"fold_time":dice.randf_range(1.52,2.64),
        "phase":dice.randf_range(0.,TAU),"floaters":0,
        "keg_lost":foe.get("keg_lost",false),"model":foe.get("faction",foe.model),"style":style,"fore":null,"middle":null,"rigs":[],"chunks":[],"dice":dice,"cut":cut,"flame":foe.get("ignition",cut),"id":foe.id,"hull":hull,"age":0.,"p":foe.p,"pos":foe.p,"size":foe.size,
        "dir":foe.dir,"side":side,"v":current,"drive":drive,"span":span,"boss":foe.boss,
        "wear":float(hull.material_override.get_shader_parameter("wear")),"roll":hull.rotation.x})
    if debris.size()>[7,10,14,18][g.d.quality]:
        for old in debris:
            if not old.boss:
                remove_wreck(old)
                break

func release_parts(wreck):
    wreckage.release(wreck)
    for part in [wreck.wake,wreck.mirror]:
        if part:part.queue_free()

func remove_wreck(wreck):
    release_parts(wreck)
    debris.erase(wreck)

# Only mask the floating marker while the hull is still above it. Pickup stays live.
func covered(p):
    for w in debris:
        if w.age<w.span*.72 and p.distance_squared_to(w.pos)<pow(3.24*w.size,2.):return true
    return false

# Project each section after applying roll, pitch and breakup. The shadow uses
# the current water-plane footprint, even when a bow is lifted out of the sea.
func reflect_wreck(g,w,u):
    var mirror=w.mirror
    var mat=mirror.material_override
    var split=w.fore and w.style in [0,5,6]
    var detached=smoothstep(.0,.64,w.age-w.break_at) if split else .0
    mirror.position=g.to3(w.pos+Vector2(0,1.5*w.size),.012)
    mat.set_shader_parameter("angle",-w.hull.rotation.y)
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("reflection",(1.-detached)*(1.-smoothstep(.35,.85,u)))
    mat.set_shader_parameter("broken",maxf(detached,smoothstep(.32,.68,u)))
    if not split and u<.32:return
    var depths=Vector3.ZERO
    var edges=[-3.0, wreckage.CUT_A, wreckage.CUT_B, 3.0]
    for i in 3:
        var node=wreckage.section(w,(edges[i]+edges[i+1])*.5)
        var a=node.to_global(Vector3(edges[i]+.36,.32,0.))
        var b=node.to_global(Vector3(edges[i+1]-.36,.32,0.))
        var center=Vector3(w.pos.x,0.,w.pos.y)
        var start=(a-center)/w.size
        var end=(b-center)/w.size
        mat.set_shader_parameter("span"+str(i),Vector4(start.x,start.z,end.x,end.z))
        depths[i]=smoothstep(-1.68,-.09,maxf(start.y,end.y))*(1.-smoothstep(1.,3.8,minf(start.y,end.y))*.4)
    mat.set_shader_parameter("depths",depths)

# How far the light is eaten, 0 to 1: a little in the last stages, nearly all of it when the eclipse is full.
func gloom(g):
    var r=g.r
    var low=[0.,0.,0.,0.,0.,.06,.20,.28,.42,.34][maxi(0,r.get("stop",0))%10]
    if r.has("eclipse"):low=lerpf(low,1.,smoothstep(.2,2.6,r.time-r.eclipse))
    if r.has("fall") and r.fall.zone==11:low*=1.-smoothstep(2.4,5.,r.time-r.fall.born)
    return low

func settle(g,dt):
    wreckage.used=0
    wreckage.shaded=0
    wreckage.shade_material.set_shader_parameter("clock",g.clock)
    for w in debris.duplicate():
        w.age+=dt
        var t=w.age
        if t>=w.span:
            remove_wreck(w)
            continue
        var p=w.p+w.v*(t-1.+exp(-t))+w.drive*(1.-exp(-t*1.1))
        if w.style==4:p+=w.drive*(1.-exp(-t*.74))*1.38
        w.pos=p
        var u=t/w.span
        if w.hull:
            var h=w.hull
            # Momentum, flooding, then the bow dives as the stern lifts clear.
            var flood=smoothstep(w.flood_at,.84,u)
            var plunge=pow(smoothstep(w.dive_at,1.,u),1.79)
            var roll=w.roll*(1.-flood)+w.side*(.11*smoothstep(.0,.28,u)+.44*flood+.39*plunge)
            var pitch=.028*sin(2.1*t)+.49*smoothstep(.32,.87,u)
            var growth=smoothstep(.06,.44,u) if w.charred else smoothstep(.16,.52,u)
            w.smolder=lerpf(w.initial,.97 if w.charred else .64,growth)*(1.-smoothstep(.49,.84,u))
            match w.style:
                0,5,6:
                    # Both sides of a fracture start from the same undisturbed keel.
                    pitch=.021*sin(1.65*t+w.phase)
                    roll*=.55
                1:
                    roll+=w.side*1.68*smoothstep(.25,.82,u)
                    pitch*=.14
                2:
                    pitch*=2.5
                    roll*=.32
                3:
                    roll*=.51
                    pitch*=.31
                4:
                    roll*=.31
                    pitch*=.76
            var intact=1.-smoothstep(.0,.38,t-w.break_at) if w.style in [0,5,6] else 1.
            if w.wake.visible:
                w.wake.position=g.to3(p,.024)
                w.wake.material_override.set_shader_parameter("speed",clampf(w.speed/8.,0.,1.)*exp(-t*1.1))
                w.wake.material_override.set_shader_parameter("clock",g.clock)
                w.wake.material_override.set_shader_parameter("pressure",intact*(1.-smoothstep(.06,.3,u)))
                if u>.3 or intact<=0.:w.wake.hide()
            if u>w.dive_at and not w.has("gulp"):
                w.gulp=true
                g.powder.emit(g,"wash",p,-9.,.57,.32)
                g.powder.emit(g,"wood",p,-15.,.66,.34)
            if u>=.14 and not w.has("rope"):
                w.rope=true
                g.powder.emit(g,"snap",p,-9.,.92)
            # Cooling cloth stays torn after the deck fire dies down.
            w.canvas_damage=maxf(w.get("canvas_damage",0.),smoothstep(.13,.95,w.smolder))
            h.material_override.set_shader_parameter("canvas_damage",w.canvas_damage)
            var bob=.035*sin(t*1.67)*smoothstep(.0,1.2,t)
            h.position=g.to3(p,w.start_y*(1.-flood)+bob-(.68*flood+2.34*plunge+3.91*smoothstep(.9,1.,u))*w.size)
            h.rotation=Vector3(lerpf(w.roll,roll,smoothstep(.0,.13,u)),-w.dir+w.side*(.16*flood+.12*plunge),lerpf(w.pitch,-pitch,smoothstep(.0,.29,u)))
            h.material_override.set_shader_parameter("flash",0.)
            h.material_override.set_shader_parameter("bolt",0.)
            h.material_override.set_shader_parameter("bruise",1.-smoothstep(.0,1.8,t))
            h.material_override.set_shader_parameter("wear",lerpf(w.wear,1.,smoothstep(.06,.6,u)))
            h.material_override.set_shader_parameter("night",night)
            h.material_override.set_shader_parameter("clock",g.clock)
            h.material_override.set_shader_parameter("embers",smoothstep(.13,.95,w.smolder))
            wreckage.update(g,w)
            if w.mirror.visible:reflect_wreck(g,w,u)
    wreckage.chips.visible_instance_count=wreckage.used
    wreckage.contact_shadows.visible_instance_count=wreckage.shaded

func update(g,dt,home):
    var r=g.r
    if home:
        pier_time+=dt
        port_traffic(g)
    # Campaign sunset is anchored to the stage timer. No real-world clock, no jump on reload.
    var cycle=pier_time/132.+.16
    var aurora=0.
    if not home:
        var rounds=max(1,roundi(r.limit/210.))
        cycle=.14+r.time/float(r.limit)*(rounds-.40)
        if r.intro:cycle=.17
        if r.endless:
            cycle=rounds-.26+r.extra/180.
            aurora=smoothstep(.0,1.,r.extra/65.)
    var sun=sin(TAU*cycle)
    night=1.-smoothstep(-.52,.1,sun)
    # Dark seas keep some day: a fight must stay readable on a phone in daylight.
    if not home:night*=[.9,.9,.78,.9,.42,.66,.9,.7,.62,.5,.45,.55][clampi(r.get("zone",0),0,11)]
    amber=1.-smoothstep(.0,.48,abs(sun))
    if not home and int(r.get("zone",0))==8:
        # It is always night in the Starfall Sea, only darker or lighter.
        night=maxf(.44,night)
        amber=0.
    if not home and int(r.get("zone",0))==9:
        # Morning that never comes on the Sky Sea. The nearer the Star Eater, the less of it is left.
        var dark=gloom(g)
        night=lerpf(.10+.08*night,.90,dark)
        amber=lerpf(.10,0.,dark)
        g.models.ocean.set_shader_parameter("darkness",dark)
    if not home and int(r.get("zone",0))==10:
        # Candle light: always a little evening in the study.
        night=g.kings.jar.dusk(g,.16+.55*night)
        amber=maxf(amber,.22)
    glow=night*aurora
    for mat in [g.models.ocean,g.models.paint]+g.models.daylight.values():
        mat.set_shader_parameter("night",night)
        mat.set_shader_parameter("amber",amber)
    g.models.ocean.set_shader_parameter("aurora",glow)
    if not home:settle(g,dt)

