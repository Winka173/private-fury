extends RefCounted
var actors=[]
var materials={}
var rings=[]
var rain=0.
var land_zone=-1
var gates=[]
var wind=0.
var gust=.35
var passages=[]
var flock_origin=Vector2.ZERO

var blast_origin=Vector2.ZERO
var blast_time=-10.
func clear():
    blast_time=-10.
    blast_origin=Vector2.ZERO
    actors.clear()
    passages.clear()
    gates.clear()
    rings.clear()
    land_zone=-1
    rain=0.

func animal(g,key,id,p,scale_factor):
    var node=g.prop("blue_"+key,p,scale_factor)
    if not materials.has(id):
        var mat=ShaderMaterial.new()
        mat.shader=preload("res://pelagic.gdshader")
        mat.set_shader_parameter("species",id)
        mat.set_shader_parameter("sea",preload("res://art/swell.png"))
        mat.render_priority=-2
        materials[id]=mat
    node.material_override=materials[id]
    return node

func populate(g,home):
    var origin=g.home_center if home else Vector2.ZERO
    if not home:
        land_zone=g.r.zone
    # Simulate small groups in open water. No gameplay RNG or camera-relative orbit.
    flock_origin=origin if home else g.player.p
    var groups=[[3,5,Vector2(-9.,4.)],[2,12,Vector2(4.,2.)],[0,3,Vector2(-6.,-5.)],
        [3,4,Vector2(12.,-6.)],[2,10,Vector2(-12.,8.)],[1,1,Vector2(9.,-7.)]]
    for j in (3 if home else groups.size()):
        var desc=groups[j]
        var species=desc[0]
        var center=flock_origin+desc[2]
        var heading=desc[2].angle()+2.31
        passages.append({"p":center,"dir":heading,"species":species,"stamp":0,"flight":0.})
        for k in desc[1]:
            var s=[.425,.93,.137,.47][species]*(.87+.18*sin(k*5.+j))
            var key="gull" if species==3 else "swim"+str(species)
            var node=animal(g,key,species,center,s)
            var shadow=animal(g,key,4,center,s) if species==3 else null
            var offset=Vector2(-float(k)*.246,sin(k*2.4)*(.27+.062*k))
            if species==3:offset=Vector2(-ceil(k*.5)*1.21,(1 if k%2 else -1)*ceil(k*.5)*1.14)
            if species==0:offset=Vector2(-k*1.24,(1 if k%2 else -1)*.67)
            actors.append({"node":node,"kind":species,"group":j,"offset":offset,"k":k,
                "scale":s,"shadow":shadow,"lift":0.,"scatter":Vector2.ZERO,"p":center+offset.rotated(heading),"alpha":0.,"dir":heading,"speed":0.,"stamp":0})

const CRUISE=[1.94,.86,.94,3.42]

# Each swimmer advances along its own heading. The school supplies a loose
# destination, never the animal's transform. A turn propagates down the group.
func swim(a,group,dt,wave,repel):
    var speed=CRUISE[a.kind]+group.get("pace",0.)
    if a.stamp!=group.stamp:
        a.stamp=group.stamp
        a.p=group.p+a.offset.rotated(group.dir)
        a.dir=group.dir
        a.alpha=0.
        a.speed=speed
    var aim=group.p+a.offset.rotated(group.dir)-a.p
    var running=group.flight
    var prediction=Vector2.from_angle(group.dir+.12*sin(wave*.71))
    var desired=prediction*speed+aim.limit_length(2.4)*.77+repel.limit_length(2.8)
    var separation=Vector2.ZERO
    if a.kind==2:
        for other in actors:
            if other.group!=a.group or other.k==a.k:continue
            var diff=a.p-other.p
            var dist2=diff.length_squared()
            if dist2<.145:separation+=diff.normalized()*(1.-dist2/.145)
    desired+=separation*.94
    var rate=[1.07,.54,1.52][a.kind]*(1.+.58*running)/(1.+.023*a.k)
    a.dir=rotate_toward(a.dir,desired.angle(),dt*rate)
    var alignment=cos(angle_difference(a.dir,desired.angle()))
    var target=clampf(desired.length(),speed*.62,speed*(1.56+.34*running))
    target*=.76+.24*alignment
    a.speed=move_toward(a.speed,target,dt*speed*(.83+running))
    a.p+=Vector2.from_angle(a.dir)*a.speed*dt

func school(g,dt,focus,home):
    var t=g.clock
    var air=Vector2.from_angle(wind)
    for i in passages.size():
        var group=passages[i]
        var bird=group.species==3
        var delta=focus-group.p
        if delta.length()>35.:
            group.stamp+=1
            var bearing=2.4*(i+group.stamp)+.4*sin(t)
            group.p=focus+Vector2.from_angle(bearing)*27.
            group.dir=bearing+PI+.27
        var course=Vector2.from_angle(group.dir)
        var want=course.rotated(.74*sin(t*.47+i*2.)+.26*cos(t*1.1+i))
        if delta.length()>15.:want=delta.normalized().rotated(.43*sin(i+t*.4))
        if group.species==0 and not home:
            var drift=g.player.v
            var ahead=drift.normalized()
            var flank=1. if ahead.cross(-delta)>=0. else -1.
            var escort=smoothstep(1.35,3.8,drift.length())*(1.-smoothstep(.12,.43,rain))*(1.-group.flight)
            var bow=g.player.p+ahead*3.5+ahead.orthogonal()*flank*4.8
            var gap=bow-group.p
            want=want.lerp(ahead+gap.limit_length(6.)*.37,escort)
            var pace=clampf(drift.length()-CRUISE[0]+gap.dot(ahead)*.21,0.,3.1)
            group.pace=move_toward(group.get("pace",0.),pace*escort,dt*1.25)
        if bird:want+=air*gust*.42
        elif not home:
            for island in g.islands:
                var gap=group.p-Vector2(island[0],island[1])
                if gap.length()<island[2]+5. and gap.dot(want)<0.:
                    want+=gap.normalized().rotated(.72)*1.87
        var flee=group.p-g.player.p
        if flee.length()<5.7:want+=flee.normalized()*(5.7-flee.length())*.51
        if group.has("alarm"):want+=group.alarm.direction_to(group.p)*group.flight*1.74
        group.flight=move_toward(group.flight,0.,dt*.52)
        group.dir=rotate_toward(group.dir,want.angle(),dt*((.79 if bird else .39)+group.flight*.64))
        var speed=CRUISE[group.species]*(1.+.53*group.flight)+group.get("pace",0.)
        group.p+=Vector2.from_angle(group.dir)*dt*speed
    for a in actors:
        var kind=a.kind
        var node=a.node
        var group=passages[a.group]
        var k=a.k
        var bird=kind==3
        var enabled=g.d.quality>=2 or (a.group<3 and k<5) or (g.d.quality>0 and bird)
        if not enabled:
            node.hide()
            if bird:a.shadow.hide()
            continue
        var wave=t*1.61+a.group*3.14-k*.72
        var point=a.p
        if bird:point=group.p+a.offset.rotated(group.dir)+Vector2(.37*cos(wave*.68),.36*sin(.76*wave))
        var avoidance=point-g.player.p
        var repel=avoidance.normalized()*maxf(0.,4.6-avoidance.length())*.87
        for blast in rings:
            var radial=point-blast[0]
            repel+=radial.normalized()*maxf(0.,7.-radial.length())*(1.-smoothstep(.17,1.1,blast[1]))
        a.scatter=a.scatter.lerp(repel,1.-exp(-dt*3.2))
        point+=a.scatter
        var angle=group.dir+.14*sin(wave)+.16*a.scatter.cross(Vector2.from_angle(group.dir))
        if not bird:
            swim(a,group,dt,wave,a.scatter)
            point=a.p
            angle=a.dir
        var roll=.11*sin(wave)
        var pitch=0.
        var y=.048
        var alpha=1.-smoothstep(18.,26.,point.distance_to(focus))
        if bird:
            y=3.41+.58*sin(wave*.56)+group.flight*2.1+.67*gust
            roll+=.23*sin(.42*t+k*.6)
            alpha*=1.-smoothstep(.54,.9,rain)
        else:
            alpha*=1.-smoothstep(.24,.61,rain)
            alpha*=smoothstep(.96,3.72,avoidance.length())*(1.-.89*group.flight)
            if not home and alpha>.01:
                for island in g.islands:
                    var d=point.distance_to(Vector2(island[0],island[1]))-island[2]
                    alpha*=smoothstep(.22,1.57,d)
            if kind==2:
                y=.033+.014*sin(wave*.81)
            else:
                var phase=t*(1.11 if kind==0 else .47)-k*.51+1.26*a.group
                var lift=maxf(0.,sin(phase))
                y+=lift*lift*(.43 if kind==0 else .098)
                pitch=lift*cos(phase)*(.89 if kind==0 else .16)
                if kind==1 and lift>.9 and a.lift<=.9 and alpha>.5 and not home:
                    # She blows as her back comes up.
                    a.blow=t
                    g.surface.stamp(point,Vector2.from_angle(angle),2.6,1.1,4.,.5)
                if a.lift>.065 and lift<=.065 and alpha>.5:
                    g.surface.stamp(point,Vector2.from_angle(angle),1.35,.97,3.,.41)
                a.lift=lift
                if kind==1 and not home:breathe(g,a,t,point+Vector2.from_angle(angle)*.6*a.scale,air)
        a.alpha=move_toward(a.alpha,alpha,dt*1.83)
        a.p=point
        node.visible=a.alpha>.025
        if bird:a.shadow.visible=node.visible and g.d.quality>=2 and g.tides.night<.7
        if not node.visible:continue
        # Fade swimmers by diving below the surface, never by shrinking their bodies.
        node.scale=Vector3.ONE*a.scale*(a.alpha if bird else 1.)
        if not bird:y=lerpf(-.39*a.scale-.12,y,a.alpha)
        node.position=g.to3(point,y)
        node.rotation=Vector3(roll,-angle,pitch)
        if bird and a.shadow.visible:
            a.shadow.scale=node.scale
            a.shadow.position=g.to3(point+Vector2(.70,-.32)*y,.021)
            a.shadow.rotation.y=-angle

# Her breath: a few puffs of spray that climb, spread and drift off.
func breathe(g,a,t,nose,air):
    if not a.has("blow"):return
    if not a.has("puffs"):
        if not materials.has("breath"):
            materials.breath=ShaderMaterial.new()
            materials.breath.shader=preload("res://king_dust.gdshader")
            materials.breath.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
            materials.breath.set_shader_parameter("tint",Vector3(1.30,1.42,1.66))
            materials.breath.set_shader_parameter("fine",.55)
            materials.breath.set_shader_parameter("thick",.46)
        a.puffs=[]
        for q in 4:
            a.puffs.append(g.prop("king_dust",nose,.2))
            a.puffs[q].material_override=materials.breath
            a.puffs[q].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for q in 4:
        var age=t-a.blow-.07*q
        var node=a.puffs[q]
        node.visible=age>0. and age<1.5
        if not node.visible:continue
        var rise=1.-exp(-age*3.)
        node.scale=Vector3(1.,1.3,1.)*(.10+.06*(3-q)+.20*rise+.10*age)*(1.-.3*smoothstep(.9,1.5,age))
        node.position=g.to3(nose+air*age*.5+Vector2.from_angle(q*2.4)*.16*rise,.2+rise*(1.7-.42*q))

func disturb(g,p,range_limit):
    blast_origin=p
    blast_time=g.clock
    for group in passages:
        if group.p.distance_to(p)<range_limit:
            group.flight=1.
            group.alarm=p

func shock(p,large):
    for group in passages:
        if group.p.distance_to(p)<(18. if large else 11.):group.flight=1.
    rings.push_front([p,.001,large])
    if rings.size()>3:rings.pop_back()

func update(g,dt,home,focus):
    var t=g.clock
    var calm=g.mode in ["victory","result"]
    var target=0. if home or calm or g.r.get("intro",false) else clampf(g.storm*(.83+.14*sin(t*.21))+.18*smoothstep(.42,.98,sin(t*.081+g.r.zone)),0.,1.)
    rain=move_toward(rain,target,dt*(.62 if calm else .22))
    wind=.9*sin(t*.14)+.34*sin(t*.26) if home else g.r.wind
    if not home and land_zone!=g.r.zone:
        land_zone=g.r.zone
        for gate in gates:gate.mesh=load("res://art/blue_gate"+str(mini(7,land_zone))+".res")
    gust=clampf(.43+.21*sin(t*.85)+.13*cos(t*1.76)+.46*rain,.08,1.)
    for mat in materials.values():
        mat.set_shader_parameter("clock",t)
        mat.set_shader_parameter("darkness",min(1.,g.tides.night+.5*rain))
    school(g,dt,focus,home)
    var ocean=g.models.ocean
    for j in 3:
        var wave=Vector4.ZERO
        if j<rings.size():
            var entry=rings[j]
            entry[1]+=dt
            var u=min(1.,entry[1]/(1.96 if entry[2] else 1.15))
            wave=Vector4(entry[0].x,entry[0].y,(1.-pow(1.-u,2))*(10. if entry[2] else 4.85),(1.-u)*(.74 if entry[2] else .32))
        ocean.set_shader_parameter("ring"+str(j),wave)
    while rings and rings[-1][1]>2.:rings.pop_back()
    ocean.set_shader_parameter("calm",smoothstep(.0,1.8,g.finish_length-g.finale) if calm else 0.)

