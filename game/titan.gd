extends RefCounted
# The sea beasts that swim on a spine: Giant Shark, Ice Sea Dragon, Leviathan. And the Phoenix, on wings.
# Meshes: tools/titans.py. Kraken arms stay in abyss47.gd, the sea god in colossus.gd.
#
# What drives a beast. abyss47.gd fills it in from cast47 and reload, a boss script may
# override any of it for as long as it wants with  boat.act={...}  (missing keys stay automatic):
#   windup   0..1  gathers itself: neck coils back, wings lift, jaw opens, glow builds
#   attack   0..1  the blow itself: lunge, bite, wing slam
#   hurt     0..1  flinch and white-hot flash (automatic from boat.flash)
#   submerge 0..1  0 at the surface, 1 gone below (Phoenix: flies off upward out of the light)
#   coil     0..1  curls into a ring around itself, for a shield or a whirlpool phase
#   rage     0..1  brighter seams and eyes (automatic from the number of broken parts)
#   breath   0..1  holds the jaw open and lights the throat, for a beam or breath attack
#   lean    -1..1  leans or sweeps to one side
# Broken parts are read from boat.parts (0 = broken); death from abyss47.sink.
const SKIN=preload("res://titan.gdshader")
const Starborn=preload("res://starborn.gd")
const N=24
# Control points from tail to head, x forward, y up, z to the side. Read by tools/titans.py too.
const POSES={
"shark":{"length":7.2,"head":1.0,
    "idle":[[-4.4,-0.10,0.55],[-2.9,0.02,0.05],[-1.4,0.22,-0.16],[0.2,0.52,0.0],[1.45,0.98,0.05]],
    "windup":[[-4.0,-0.55,1.7],[-2.9,-0.45,0.5],[-1.6,-0.30,-0.5],[-0.3,0.35,-0.4],[0.7,1.25,0.0]],
    "attack":[[-3.6,0.30,-0.7],[-2.0,0.95,-0.1],[-0.4,1.30,0.1],[1.3,1.15,0.0],[2.7,0.72,0.0]],
    "coil":[[-2.6,-0.30,-2.0],[-2.9,-0.1,-0.4],[-2.0,0.10,1.3],[-0.1,0.30,1.7],[1.3,0.6,0.8]]},
"dragon":{"length":14.6,"head":1.42,
    "idle":[[-5.0,1.55,-1.9],[-4.3,0.35,-1.9],[-3.5,-0.85,-1.2],[-2.5,0.95,0.3],[-1.9,1.15,1.5],[-0.8,-0.75,1.7],[0.1,-0.45,0.4],[-0.35,1.35,-0.2],[-0.35,2.65,-0.05],[0.55,3.35,0.0]],
    "windup":[[-4.6,2.05,-2.3],[-4.1,0.65,-2.1],[-3.4,-0.75,-1.3],[-2.5,1.15,0.3],[-1.9,1.35,1.6],[-0.8,-0.65,1.8],[0.0,-0.35,0.5],[-0.95,1.45,-0.2],[-1.35,2.95,-0.05],[-0.35,3.75,0.0]],
    "attack":[[-4.8,1.05,-1.6],[-4.1,-0.1,-1.6],[-3.3,-0.85,-1.0],[-2.4,0.55,0.3],[-1.7,0.75,1.2],[-0.8,-0.55,1.2],[0.1,-0.15,0.3],[0.55,1.05,-0.1],[1.35,1.75,0.0],[2.5,1.45,0.0]],
    "coil":[[-1.6,1.4,-2.6],[-2.7,0.6,-1.4],[-3.0,0.35,0.4],[-1.9,0.55,2.1],[0.2,0.45,2.6],[2.0,0.35,1.6],[2.1,0.55,-0.3],[0.9,1.35,-1.1],[0.1,2.45,-0.4],[0.75,3.15,0.0]]},
"leviathan":{"length":11.6,"head":1.0,
    "idle":[[-5.6,1.75,1.5],[-5.0,0.35,1.5],[-4.0,-0.75,0.9],[-2.7,0.55,-0.5],[-1.5,1.05,-0.9],[-0.4,0.35,-0.4],[0.4,0.55,0.0],[1.35,1.45,0.0]],
    "windup":[[-5.2,2.35,1.9],[-4.7,0.65,1.8],[-3.9,-0.65,1.1],[-2.9,0.85,-0.5],[-1.9,1.45,-1.0],[-0.8,0.65,-0.5],[-0.2,1.05,0.0],[0.35,2.25,0.0]],
    "attack":[[-5.2,1.15,1.0],[-4.4,-0.05,1.0],[-3.4,-0.65,0.5],[-2.0,0.65,-0.4],[-0.8,1.15,-0.5],[0.4,0.75,-0.2],[1.4,0.75,0.0],[2.6,0.95,0.0]],
    "coil":[[-1.7,1.2,2.9],[-2.9,0.3,2.0],[-3.4,0.1,0.3],[-2.6,0.5,-1.5],[-0.8,0.7,-2.2],[1.0,0.55,-1.6],[1.6,0.7,-0.6],[1.8,1.35,0.2]]}
}
const LOOK={
"shark":{"seam":Color(.95,.20,.14),"aura":Color(.24,.52,.58),"depth":0.,"wave":.34,"beat":2.7,"nod":.0},
"dragon":{"seam":Color(.35,.85,1.),"aura":Color(.34,.72,.92),"depth":.05,"wave":.30,"beat":1.55,"nod":-.30},
"leviathan":{"seam":Color(1.,.32,.70),"aura":Color(.52,.34,.86),"depth":.0,"wave":.26,"beat":1.25,"nod":-.16},
"phoenix":{"seam":Color(1.,.72,.22),"aura":Color(1.,.46,.14),"depth":0.,"wave":0.,"beat":3.,"nod":0.},
"jelly":{"seam":Color(1.,.80,.42),"aura":Color(.30,.86,.90)},
"turtle":{"seam":Color(1.,.74,.26),"aura":Color(.16,.62,.56)}}
const HINGE={"shark":Vector3(.42,-.36,0),"dragon":Vector3(.30,-.28,0),"leviathan":Vector3(.10,-.34,0)}
const REST={"shark":.34,"dragon":.22,"leviathan":.20}
const KIND={"beast0":"shark","beast2":"dragon","beast3":"phoenix","beast5":"leviathan","beast6":"jelly","beast7":"turtle"}

static func skin(kind):
    var mat=ShaderMaterial.new()
    mat.shader=SKIN
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    var c=LOOK[kind].seam
    mat.set_shader_parameter("seam",Vector3(c.r,c.g,c.b))
    c=LOOK[kind].aura
    mat.set_shader_parameter("aura",Vector3(c.r,c.g,c.b))
    return mat

static func limb(g,head,id,mat):
    var node=MeshInstance3D.new()
    node.mesh=g.models.make_mesh(id)
    node.material_override=mat
    node.layers=head.layers
    node.extra_cull_margin=6.
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    head.add_child(node)
    return node

# big=false is the small guard shark: one mesh and no shadow pad.
static func rig(g,head,model,big):
    var kind=KIND[model]
    var body={"node":head,"beast":kind,"big":big,"arms":[],"age":0.,"yaw":head.rotation.y,"stage":0,"last":{},"parts":[1.,1.,1.],"gone":Vector3.ZERO,"now":{},"coats":[]}
    var mat=skin(kind)
    head.material_override=mat
    head.extra_cull_margin=9.
    head.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    body.coats.append(mat)
    if not big:
        head.mesh=g.models.make_mesh("titan_shark_lite")
        mat.set_shader_parameter("lite",true)
        return body
    if kind in ["jelly","turtle"]:Starborn.rig(g,head,body,mat)
    elif kind=="phoenix":
        head.mesh=g.models.make_mesh("titan_phoenix")
        mat.set_shader_parameter("bird",true)
    else:
        head.mesh=g.models.make_mesh("titan_%s_body"%kind)
        head.custom_aabb=AABB(Vector3(-9,-6,-7),Vector3(18,14,14))
        mat.set_shader_parameter("swims",true)
        mat.set_shader_parameter("reach",POSES[kind].length)
        var bone=skin(kind)
        body.coats.append(bone)
        body.skull=limb(g,head,"titan_%s_head"%kind,bone)
        body.jaw=limb(g,body.skull,"titan_%s_jaw"%kind,bone)
        body.jaw.position=HINGE[kind]
    if head.layers==1:
        var shadow=MeshInstance3D.new()
        var pad=PlaneMesh.new()
        pad.size=Vector2(16.,16.)
        shadow.mesh=pad
        shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        shadow.material_override=ShaderMaterial.new()
        shadow.material_override.shader=preload("res://titan_shadow.gdshader")
        shadow.material_override.set_shader_parameter("swell",preload("res://art/swell.png"))
        shadow.material_override.render_priority=-3
        head.add_child(shadow)
        shadow.top_level=true
        body.shadow=shadow
    return body

# Turns cast47 and reload into the named drives, then lets boat.act override them.
static func drive(body,boat,cast):
    var act={"windup":smoothstep(-.95,-.15,cast)*(1.-smoothstep(-.02,.14,cast)),
        "attack":smoothstep(-.04,.16,cast)*(1.-smoothstep(.42,1.35,cast)),
        "hurt":clampf(boat.get("flash",0.)*5.,0.,1.),"submerge":0.,"coil":0.,"rage":clampf(boat.get("stage",0)/3.,0.,1.),"breath":0.,"lean":0.}
    act.merge(boat.get("act",{}),true)
    return act

static func pose(g,body,t:float,act:Dictionary,light:float,dying:float,intro:bool,dt:float=.016):
    var kind:String=body.beast
    var look:Dictionary=LOOK[kind]
    # Drives are eased, so a script may switch them on and off without a jump.
    var now:Dictionary=body.now
    for key in ["windup","attack","hurt","submerge","coil","rage","breath","lean"]:
        var goal:float=act.get(key,0.)
        var pace:float=22. if key in ["attack","hurt"] else 11.
        now[key]=lerpf(now.get(key,goal),goal,1.-exp(-dt*pace)) if dt>0. else now.get(key,goal)
    var windup:float=now.windup
    var attack:float=now.attack
    var breath:float=now.breath
    for i in 3:body.gone[i]=move_toward(body.gone[i],0. if body.parts[i]>0. else 1.,dt*1.5)
    for mat in body.coats:
        mat.set_shader_parameter("clock",t)
        mat.set_shader_parameter("night",.34 if intro else g.tides.night)
        mat.set_shader_parameter("bolt",light)
        mat.set_shader_parameter("charge",maxf(windup,maxf(breath,attack*.6)))
        mat.set_shader_parameter("fadeout",dying)
        mat.set_shader_parameter("flash",body.get("pain",0.)*3. if kind!="phoenix" else body.get("pain",0.)*1.6)
        mat.set_shader_parameter("frost",body.get("ice",0.))
        mat.set_shader_parameter("rage",now.rage)
        mat.set_shader_parameter("broken",body.gone)
    if not body.big:return
    if kind in ["jelly","turtle"]:
        Starborn.pose(g,body,t,now,dying,intro,dt)
        return
    if kind=="phoenix":
        wings(g,body,t,now,dying,intro)
        return
    var plan:Dictionary=POSES[kind]
    var idle:Array=plan.idle
    var count:int=idle.size()
    var knots:=PackedVector3Array()
    var ring:float=now.coil
    var wide:float=look.wave*(1.+.5*now.rage)*(1.-.55*attack)
    for i in count:
        var a:=Vector3(idle[i][0],idle[i][1],idle[i][2])
        a=a.lerp(Vector3(plan.windup[i][0],plan.windup[i][1],plan.windup[i][2]),windup*(1.-ring))
        a=a.lerp(Vector3(plan.attack[i][0],plan.attack[i][1],plan.attack[i][2]),attack*(1.-ring))
        a=a.lerp(Vector3(plan.coil[i][0],plan.coil[i][1],plan.coil[i][2]),ring)
        var u:float=1.-i/float(count-1)
        # A wave runs from the neck to the tail, wider as it goes.
        var beat:float=t*look.beat*(1.+.35*now.rage)+u*5.2
        a.z+=wide*(.25+1.1*u)*sin(beat)+now.lean*(1.-u)*1.1
        a.y+=wide*.55*(.35+u)*sin(beat*.83+1.4)
        # Flinch: the neck snaps back and to the side
        a.x-=now.hurt*.32*(1.-u)
        a.z+=now.hurt*.22*(1.-u)*sin(t*31.)
        if intro:a.y-=2.2*u*(1.-smoothstep(.6,2.2,t))
        if dying>0.:
            # The body goes slack and rolls under, head last.
            a.y+=sin(minf(1.,dying*2.6)*PI)*1.1*(1.-u)-dying*2.2*u
            a.z+=dying*1.7*sin(u*5.+1.)
            a.x-=dying*1.2*(1.-u)
        knots.append(a)
    var spine:=trace(knots)
    var beam:=PackedVector3Array()
    var side:=Vector3.ZERO
    for i in N+1:
        var f:Vector3=(spine[mini(N,i+1)]-spine[maxi(0,i-1)]).normalized()
        # Level where the body lies flat, carried over where the neck stands up.
        var w:Vector3=Vector3(-f.z,0.,f.x)*sqrt(f.x*f.x+f.z*f.z)+side*.45
        side=(w-f*w.dot(f)).normalized()
        beam.append(side)
    var hide:ShaderMaterial=body.coats[0]
    hide.set_shader_parameter("spine",spine)
    hide.set_shader_parameter("beam",beam)
    var front:Vector3=(spine[N]-spine[N-2]).normalized()
    var across:Vector3=(side-front*side.dot(front)).normalized()
    var skull:MeshInstance3D=body.skull
    var nod:float=look.nod*(1.-.55*attack)+.34*windup+.05*sin(t*1.9)-.5*dying
    skull.transform=Transform3D(Basis(front,across.cross(front),across),spine[N])*Transform3D(Basis(Vector3(0,0,1),nod)*Basis(Vector3(0,1,0),.10*sin(t*1.13)-.35*now.lean),Vector3.ZERO)
    skull.scale=Vector3.ONE*float(plan.head)
    # Mouth opens on the wind-up and shuts on the blow.
    var gape:float=REST[kind]+.07*sin(t*1.9)+.52*windup+.62*breath-.30*smoothstep(.55,1.,attack)+.30*now.hurt
    if intro:gape+=.55*smoothstep(1.2,1.7,t)*(1.-smoothstep(2.6,3.3,t))
    body.jaw.rotation.z=-maxf(.02,gape)*(1.-.35*body.gone.z)-.30*body.gone.z
    body.jaw.rotation.x=.16*body.gone.z
    if intro:return
    var head:MeshInstance3D=body.node
    for i in [0,7]:body["elbow"+str(i)]=head.to_global(spine[N]+Vector3(.8,0.,-.7 if i==0 else .7))
    body.mouth=skull.to_global(Vector3(1.7,0.,0.))
    if not body.has("shadow"):return
    var blots:=PackedVector4Array()
    for i in 8:
        var a:Vector3=head.to_global(spine[i*3])-head.global_position
        var b:Vector3=head.to_global(spine[i*3+3])-head.global_position
        blots.append(Vector4(a.x+.5*maxf(0.,a.y),a.z-.23*maxf(0.,a.y),b.x+.5*maxf(0.,b.y),b.z-.23*maxf(0.,b.y))/head.scale.x)
    blot(g,body,blots,{"shark":1.0,"dragon":.72,"leviathan":1.15}[kind],1.-now.submerge)
    # White water where the back cuts the surface
    if dt>0. and g.clock>=body.get("cut_at",0.):
        body.cut_at=g.clock+.16
        for i in range(2,N-1):
            if spine[i].y*spine[i+1].y<0.:
                var p:Vector3=head.to_global(spine[i])
                var way:Vector3=head.global_basis*(spine[i+1]-spine[i])
                g.surface.stamp(Vector2(p.x,p.z),Vector2(way.x,way.z).normalized(),1.9*head.scale.x,1.5*head.scale.x,2.,.55*(1.-now.submerge))

static func wings(g,body,t,now,dying,intro):
    var mat:ShaderMaterial=body.coats[0]
    var beat:float=t*3.1*(1.+.3*now.rage)
    var stroke:float=.30*sin(beat)+.07
    stroke=lerpf(stroke,.92+.05*sin(t*17.),now.windup)
    stroke=lerpf(stroke,-.62,now.attack)
    stroke=lerpf(stroke,-.95,now.coil)
    if intro:stroke=lerpf(.95,stroke,smoothstep(.9,1.9,t))
    stroke=lerpf(stroke,.75,minf(1.,dying*2.))
    mat.set_shader_parameter("flap",stroke-.25*now.hurt)
    mat.set_shader_parameter("curl",-cos(beat)*(1.-now.windup)*(1.-now.attack))
    mat.set_shader_parameter("sweep",.9*now.attack-.35*now.windup+1.1*now.coil+.25*now.lean)
    body.lift=.30*sin(beat-.9)+.65*now.windup-.55*now.attack
    body.tip=-.20*now.windup+.34*now.attack-.30*now.breath
    var head:MeshInstance3D=body.node
    body.mouth=head.to_global(Vector3(2.4,2.9,0.))
    if intro or not body.has("shadow"):return
    var high:float=1.7
    var blots:=PackedVector4Array()
    for q in [[-4.4,0.,-1.6,0.],[-1.6,0.,1.4,0.],[.5,0.,.6,2.6],[.5,0.,.6,-2.6],[.6,2.4,-.9,4.4],[.6,-2.4,-.9,-4.4],[-.4,1.4,-1.4,3.2],[-.4,-1.4,-1.4,-3.2]]:
        var a:Vector3=head.global_basis*Vector3(q[0],0.,q[1])/head.scale.x
        var b:Vector3=head.global_basis*Vector3(q[2],0.,q[3])/head.scale.x
        blots.append(Vector4(a.x+.74*high,a.z-.34*high+.6,b.x+.74*high,b.z-.34*high+.6))
    blot(g,body,blots,.62,1.)
    for i in [0,7]:body["elbow"+str(i)]=head.to_global(Vector3(1.2,0.,-3. if i==0 else 3.))

static func blot(g,body,blots,wide,keep):
    var head:MeshInstance3D=body.node
    body.shadow.global_position=Vector3(head.global_position.x,.019,head.global_position.z)
    body.shadow.scale=head.scale
    var mat:ShaderMaterial=body.shadow.material_override
    mat.set_shader_parameter("shadows",blots)
    mat.set_shader_parameter("wide",wide)
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("fade",1.-keep*(1.-body.coats[0].get_shader_parameter("fadeout")))

# Even steps along a smooth curve through the knots.
static func trace(knots:PackedVector3Array)->PackedVector3Array:
    var line:=PackedVector3Array()
    var last:int=knots.size()-1
    for i in last:
        var before:Vector3=knots[i-1] if i>0 else 2.*knots[0]-knots[1]
        var after:Vector3=knots[i+2] if i+2<=last else 2.*knots[last]-knots[last-1]
        for j in 6:line.append(knots[i].cubic_interpolate(knots[i+1],before,after,j/6.))
    line.append(knots[last])
    var run:=PackedFloat32Array([0.])
    for i in range(1,line.size()):run.append(run[i-1]+line[i].distance_to(line[i-1]))
    var spine:=PackedVector3Array()
    var k:int=0
    for i in N+1:
        var want:float=run[-1]*i/N
        while k<line.size()-2 and run[k+1]<want:k+=1
        spine.append(line[k].lerp(line[k+1],clampf((want-run[k])/maxf(.0001,run[k+1]-run[k]),0.,1.)))
    return spine
