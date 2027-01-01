extends RefCounted
# Distances along a limb, not locations in space. The tangent chain preserves
# length when the distal part curls or recoils after touching the surface.
const SKIN=preload("res://abyss47.gdshader")
const N=24
const LIFT=[.25,1.03,1.37,.51,.86,1.32,1.14,.34]
const LENGTH=[5.35,6.38,6.53,5.18,5.53,6.12,6.38,5.19]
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

func material(king,arm):
    var m=ShaderMaterial.new()
    m.shader=SKIN
    m.set_shader_parameter("regal",king)
    m.set_shader_parameter("limb",arm)
    m.set_shader_parameter("ripple",preload("res://art/swell.png"))
    return m

func limb(g,parent,lite,king):
    var arm=g.models.make("deep47_arm_lite" if lite else "deep47_arm")
    arm.layers=parent.layers if parent is MeshInstance3D else 1
    arm.custom_aabb=AABB(Vector3(-8,-9,-8),Vector3(16,18,16))
    arm.material_override=material(king,true)
    parent.add_child(arm)
    return arm

const Colossus=preload("res://colossus.gd")
const Titan=preload("res://titan.gd")
# One door for every sea beast: Kraken and its arms here, sea god in colossus.gd, the rest in titan.gd.
func beast(g,head,model,big):
    if model in ["beast1","beast4"]:return rig(g,head,model=="beast4",big)
    return Titan.rig(g,head,model,big)

func rig(g,head,king,big):
    # The sea god has a body of his own. Only the Kraken is all arms.
    if king and big:return Colossus.rig(g,head)
    if not big:
        head.mesh=g.models.make_mesh("deep47_arm_lite")
        head.custom_aabb=AABB(Vector3(-7,-7,-7),Vector3(14,14,14))
        head.material_override=material(king,true)
        return {"node":head,"age":0.,"stage":0,"yaw":0.,"big":false}
    head.mesh=g.models.make_mesh("deep47_mantle")
    head.material_override=material(king,false)
    head.extra_cull_margin=9.
    var body={"node":head,"arms":[],"age":0.,"yaw":head.rotation.y,"stage":0,"last":{},"big":big,"gone":Vector3.ZERO}
    if head.layers==1:
        var shadow=MeshInstance3D.new()
        var pad=PlaneMesh.new()
        pad.size=Vector2(14.,14.)
        shadow.mesh=pad
        shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        shadow.material_override=ShaderMaterial.new()
        shadow.material_override.shader=preload("res://abyss_shadow47.gdshader")
        shadow.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
        shadow.material_override.render_priority=-3
        head.add_child(shadow)
        shadow.top_level=true
        body.shadow=shadow
    for i in 8:
        var a=limb(g,head,not big or g.d.quality<2,king)
        var bearing=(i+.5)*TAU/8.
        a.rotation.y=-bearing+((-.36 if i==0 else .36) if i in [0,7] else 0.)
        a.position=Vector3(cos(bearing)*.88,1.06,sin(bearing)*.88)
        body.arms.append(a)
    return body

var middle_curve=PackedFloat64Array()
var tip_curve=PackedFloat64Array()
func _init():
    for j in N:
        var u:float=(j+.5)/N
        middle_curve.append(smoothstep(.12,.67,u))
        tip_curve.append(smoothstep(.61,1.,u))

func pose(g,body,t:float,cast:float,anger:float,light:float,dying:float=0.,intro:bool=false):
    if body.has("beast"):
        var act=body.get("act",{})
        if intro or dying>0.:act=Titan.drive(body,{"stage":0},cast)
        Titan.pose(g,body,t,act,light,dying,intro,body.get("dt",.016))
        return
    if body.has("god"):
        Colossus.pose(g,body,t,cast,anger,light,dying,intro)
        return
    var head:MeshInstance3D=body.node
    var m:ShaderMaterial=head.material_override
    if not body.big:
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
        m.set_shader_parameter("spine",points)
        m.set_shader_parameter("clock",t)
        m.set_shader_parameter("night",g.tides.night)
        m.set_shader_parameter("roll",.66*sin(t*2.4))
        m.set_shader_parameter("fadeout",dying)
        return
    for i in 3:body.gone[i]=move_toward(body.gone[i],0. if body.get("parts",[1.,1.,1.])[i]>0. else 1.,.03)
    m.set_shader_parameter("broken",body.gone)
    var blink:float=pow(maxf(0.,cos(t*1.48+1.7)),155.)
    var windup:float=smoothstep(-.74,-.09,cast)*(1.-smoothstep(.04,.54,cast))
    var rage:float=anger*.1
    var heft:float=sin(t*2.67)*.135+windup*.38-.53*dying
    m.set_shader_parameter("blink",maxf(blink,dying))
    m.set_shader_parameter("breath",heft)
    m.set_shader_parameter("charge",windup)
    m.set_shader_parameter("clock",t)
    m.set_shader_parameter("fadeout",dying)
    m.set_shader_parameter("bolt",light)
    var night:float=.34 if intro else g.tides.night
    m.set_shader_parameter("night",night)
    var shadows=PackedVector4Array()
    for i in 8:
        var arm:MeshInstance3D=body.arms[i]
        var side:float=-1. if i<4 else 1.
        var w:float=t*(1.58+.067*i)+i*2.69
        var aim:float=cast-.068*float((i*3)%5)
        var pull:float=smoothstep(-.76,-.12,aim)*(1.-smoothstep(.01,.53,aim))
        var whip:float=smoothstep(.03,.44,aim)*(1.-smoothstep(.54,1.52,aim))
        if i in [2,5]:whip*=.11
        elif i in [3,4]:whip*=.39
        var stretch:float=.5+.5*sin(w*.61+.26)
        var up:float=LIFT[i]+.53*sin(w*.94)+rage*stretch
        if intro:up+=.72*sin(PI*smoothstep(.08,2.68,t))*(.44 if i in [0,7] else 1.)
        var spine:=PackedVector3Array()
        spine.resize(N+1)
        var curl:float=1.55*sin(w*.83-1.1)+.48
        var dorsal:bool=i==2 or i==5
        var low:bool=i==0 or i==7
        var rise:float=.48*smoothstep(1.9,2.62,t) if intro and (i==1 or i==6) else 0.
        var p:=Vector3.ZERO
        # Two arms are cut short when the tentacle station breaks.
        var cut:float=body.gone.x if i in [1,6] else 0.
        var seg:float=LENGTH[i]/N*(1.-.58*cut)
        arm.material_override.set_shader_parameter("broken",Vector3(cut,0.,0.))
        for j in N:
            var u:float=(j+.5)/N
            var middle:float=middle_curve[j]
            var end:float=tip_curve[j]
            var wave:float=sin(w*1.62-u*8.7)
            var slope:float=-.44+.18*sin(w-u*6.)+middle*(up+.38*wave)+end*curl
            slope+=pull*(.89*middle+.28)-whip*(.61+middle*.95)*smoothstep(.0,.28,aim-.16*u)
            if dying>0.:slope+=dying*(.41+sin(3.4*u+i)*.89)-.78*dying*dying
            if dorsal:slope+=.35*middle
            slope+=middle*rise
            var lateral:float=.34*sin(w-u*5.)+.34*middle*sin(w*1.7-u*7.4)+.14*side
            if low:
                lateral*=.53
                slope=clampf(slope,-.6,.48+.068*wave)
            var planar:=cos(lateral)
            var direction:=Vector3(cos(slope)*planar,sin(slope)*planar,sin(lateral))
            p+=direction*seg
            spine[j+1]=p
        var mat:ShaderMaterial=arm.material_override
        mat.set_shader_parameter("spine",spine)
        mat.set_shader_parameter("roll",side*.96+.73*sin(w*.88))
        mat.set_shader_parameter("clock",t)
        mat.set_shader_parameter("night",night)
        mat.set_shader_parameter("bolt",light)
        mat.set_shader_parameter("fadeout",dying)
        mat.set_shader_parameter("flash",body.get("pain",0.))
        mat.set_shader_parameter("frost",body.get("ice",0.))
        if intro:continue
        var tip=arm.to_global(spine[20])
        var root=arm.to_global(spine[3])-head.global_position
        var off=tip-head.global_position
        var sz=head.scale.x
        shadows.append(Vector4(root.x,root.z,off.x+.21*tip.y,off.z+.14*tip.y)/sz)
        body["elbow"+str(i)]=arm.to_global(spine[16])
        var water=body.last.get(i,tip)
        if water.y>.02 and tip.y<=.02 and tip.distance_squared_to(water)<3.:
            var axis=Vector2(tip.x-water.x,tip.z-water.z).normalized()
            if axis.length_squared()<.1:axis=Vector2.RIGHT
            g.surface.stamp(Vector2(tip.x,tip.z),axis,2.46,1.53,2.,.83)
        body.last[i]=tip
    if body.has("shadow"):
        var shadow=body.shadow
        shadow.global_position=Vector3(head.position.x,.019,head.position.z)
        shadow.scale=head.scale
        var sm=shadow.material_override
        sm.set_shader_parameter("shadows",shadows)
        sm.set_shader_parameter("fine",g.d.quality>0)
        sm.set_shader_parameter("clock",g.clock)
        sm.set_shader_parameter("fade",dying)

# A king no longer loses parts. He grows fiercer with each act of the fight instead.
func anger_of(boat):return maxi(boat.stage,boat.king.act-1) if boat.has("king") else boat.stage

func swim(g,boat,dt,light):
    var body=boat.deep
    var target=(g.player.p-boat.p).angle()
    if not body.has("start"):
        body.yaw=-target
        body.start=g.clock
    var frozen=boat.ice>0. or g.buff("freeze")
    if not frozen:
        body.age+=dt
        body.yaw=rotate_toward(body.yaw,-target,dt*1.64)
    var t=body.age+boat.id*2.891
    var phase=g.r.time-boat.get("cast47",-8.)
    if not frozen and phase>1.62 and boat.reload>0. and boat.reload<.76:phase=-boat.reload
    # Kraken and sea god read the same drives as titan.gd: windup, attack and submerge.
    var act=boat.get("act",{})
    if act.get("attack",0.)>.02:phase=lerpf(-.05,.30,act.attack)
    elif act.get("windup",0.)>.02:phase=lerpf(-.76,-.11,act.windup)
    if frozen:phase=body.get("cast",phase)
    body.cast=phase
    if body.has("beast"):
        roam(g,boat,body,t,phase,target,dt,light)
        return
    var snap=smoothstep(.02,.38,phase)*(1.-smoothstep(.36,1.19,phase))
    var node=body.node
    body.stage=anger_of(boat)
    body.parts=boat.get("parts",[1.,1.,1.])
    body.pain=minf(boat.flash, .16) if g.d.flashes else .0
    body.ice=.45 if frozen else .0
    node.rotation=Vector3(.048*sin(t*2.1),body.yaw,.076*cos(t*1.54)-.16*snap)
    node.position.y+=boat.size*(.15*sin(t*2.67)-.42*snap+.12-6.2*act.get("submerge",0.))
    pose(g,body,t,phase,body.stage,light)
    if dt>0 and g.clock>=body.get("foam",0.):
        body.foam=g.clock+.18
        var width=5.4 if body.big else 2.3
        g.surface.stamp(boat.p,Vector2.from_angle(target),width*boat.size,width*boat.size,6.,.43)
        if body.big and phase>.18 and phase<.59:
            for i in [0,7]:
                var tip=body["elbow"+str(i)]
                g.surface.stamp(Vector2(tip.x,tip.z),Vector2.from_angle(target),2.7,2.1,2.,.81)

func roam(g,boat,body,t,phase,target,dt,light):
    var node=body.node
    var act=Titan.drive(body,boat,phase)
    body.act=act
    body.dt=dt
    body.stage=anger_of(boat)
    if not boat.get("act",{}).has("rage"):act.rage=clampf(body.stage/3.,0.,1.)
    body.parts=boat.get("parts",[1.,1.,1.])
    body.pain=minf(boat.flash,.16) if g.d.flashes else 0.
    body.ice=.45 if boat.ice>0. or g.buff("freeze") else 0.
    if act.windup==0.:node.rotation=Vector3(0.,body.yaw,0.)
    pose(g,body,t,phase,body.stage,light)
    var now=body.now
    var bird=body.beast=="phoenix"
    node.rotation=Vector3((.05*sin(t*1.3) if bird else .03*sin(t*1.7))+.25*now.lean,body.yaw-body.get("spin",0.),body.get("tip",0.))
    # sea.gd bobs every beast. Here each one gets its own height.
    if bird:node.position.y=boat.size*(.15+body.lift+9.*now.submerge)*(1. if not boat.get("egg",false) or boat.get("reborn",false) else 0.)+node.position.y*.4
    else:node.position.y+=boat.size*(.20+.06*sin(t*1.6)+body.get("lift",0.)-4.6*now.submerge)
    if dt>0 and g.clock>=body.get("foam",0.) and not bird and now.submerge<.6:
        body.foam=g.clock+.18
        var width=3.6 if body.big else 1.9
        g.surface.stamp(boat.p,Vector2.from_angle(target),width*boat.size,width*boat.size,6.,.34)
        if body.big and now.attack>.55:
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
    body.span=3.9 if foe.boss else 2.15
    lost.append(body)

# A separate submerged strike emerges beside the point of impact, swings
# through that point on the damage frame, then withdraws into the undertow.
func strikes_at(g,zone,angle):
    var arm=limb(g,g,true,false)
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
    g.visual_extra(key,"deep47_arm_lite",p,1.9,-1.1,angle)
    var arm=g.extras[key]
    arm.scale=Vector3.ONE*1.9
    if not arm.has_meta("shader"):
        arm.material_override=material(false,true)
        arm.custom_aabb=AABB(Vector3(-8,-9,-8),Vector3(16,18,16))
        arm.set_meta("shader",true)
    var fold=smoothstep(-.34,.02,dt)
    var mat=arm.material_override
    mat.set_shader_parameter("spine",whip(smoothstep(-.95,-.4,dt),fold,smoothstep(.16,.45,dt),dt))
    mat.set_shader_parameter("roll",1.31+fold*.95)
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
            # The Phoenix burns out in the air, the swimmers fold and go down.
            body.dt=g.get_process_delta_time()
            if body.beast=="phoenix":body.node.position=body.origin+Vector3.DOWN*(1.3*a*a)*body.node.scale.x
            else:body.node.position=body.origin+Vector3.DOWN*(4.4*smoothstep(.34,1.,a))*body.node.scale.x
        body.node.rotation=Vector3(.34*a,body.yaw+.84*a,-.42*a)
        pose(g,body,body.age+elapsed,-3.,body.stage,0.,a)
        if g.clock>=body.get("foam",0.):
            body.foam=g.clock+.155
            var axis=Vector2.from_angle(elapsed*8.21)
            g.surface.stamp(Vector2(body.origin.x,body.origin.z)+axis*1.4,axis,4.1,2.65,2.,1.-a*.7)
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
            g.visual_extra("barb"+str(j),"deep47_arm_lite",tip,.95,-.27+.13*sin(a),a)
            var barb=g.extras["barb"+str(j)]
            barb.rotation.z=.54*sin(a+.4)
            if not barb.has_meta("shader"):
                barb.material_override=material(false,true)
                barb.set_meta("shader",true)
            var line=PackedVector3Array()
            for k in N+1:
                var u=k/float(N)
                line.append(Vector3(.32*sin(6.*u+a),2.03*u-.83,.24*sin(4.*u-a)))
            barb.material_override.set_shader_parameter("spine",line)
            barb.material_override.set_shader_parameter("clock",g.clock)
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
        var line=whip(rise,fold,retreat,dt)
        var mat=s.arm.material_override
        mat.set_shader_parameter("spine",line)
        mat.set_shader_parameter("roll",1.31+fold*.95)
        mat.set_shader_parameter("clock",g.clock)
        mat.set_shader_parameter("night",g.tides.night)
        if not s.stamp and dt>-.93:
            s.stamp=true
            g.surface.stamp(s.p-s.axis*3.43,s.axis,3.,2.,2.,.94)
