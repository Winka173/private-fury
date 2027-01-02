extends RefCounted
# The one place fire, smoke, chips, light and mist come from, in the game's own faceted style.
# Four pools of bodies that move by themselves (pyre.gdshaderinc): the script only writes a body once, at birth.
#   body  faceted lumps: fire, stones, rolling things        dart  pointed ones: chips, sparks, spines, ice
#   veil  see-through puffs: smoke, gas, mist, ink           glow  light without a body
# Nothing here touches the rules of a fight, and it has its own dice, so same-seed fights stay the same.
const FIRE=0
const SOLID=1
const SPINE=3
const FLARE=4
const SPARK=5
const EMBER=6
const ORBIT=7
const COIN=8
const PLANK=9
const PUFF=2
const FLAT=7
const SOOT=8
const ROUND=0
const STREAK=1
const POOL=2
const STAR=3
const SMOKE=Color("bdb6ad")
const DARK=Color("6a6262")
const PALE=Color("ece8de")
const WARM=Color("ff9a2e")
const WOOD=[Color("a8703a"),Color("7d4b28"),Color("c99658")]
const ROOM=[220,340,210,190]

var dice=RandomNumberGenerator.new()
var pools=[]
var skins=[]
var line_skin
var lines=MeshInstance3D.new()
var clock=0.
var tier=-1
var some=1.
var shows
var calm=false

func setup(g):
    dice.seed=4177
    var shaders=[preload("res://pyre.gdshader"),preload("res://pyre.gdshader"),preload("res://pyre_veil.gdshader"),preload("res://pyre_glow.gdshader")]
    for i in 4:
        var skin=ShaderMaterial.new()
        skin.shader=shaders[i]
        skin.render_priority=[0,0,4,5][i]
        skins.append(skin)
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.use_custom_data=true
        mm.use_colors=true
        mm.mesh=[lump(1),spike(),lump(1,.35),QuadMesh.new()][i]
        mm.instance_count=ROOM[i]
        mm.visible_instance_count=0
        var node=MultiMeshInstance3D.new()
        node.multimesh=mm
        node.material_override=skin
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.custom_aabb=AABB(Vector3(-65,-10,-65),Vector3(130,60,130))
        g.add_child(node)
        g.artillery.groups.append(node)
        var ends=PackedFloat64Array()
        ends.resize(ROOM[i])
        ends.fill(-1.)
        pools.append({"mm":mm,"ends":ends,"low":0,"top":0,"worst":0})
    line_skin=ShaderMaterial.new()
    line_skin.shader=preload("res://pyre_line.gdshader")
    line_skin.render_priority=5
    lines.mesh=ImmediateMesh.new()
    lines.material_override=line_skin
    lines.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    g.add_child(lines)
    shows=load("res://fury/pageant.gd").new()
    shows.pyre=self
    # They hold each other: let go when the sea is taken down.
    g.tree_exiting.connect(func():shows.pyre=null)

func clear():
    for p in pools:
        p.ends.fill(-1.)
        p.low=0
        p.top=0
        p.mm.visible_instance_count=0
    lines.mesh.clear_surfaces()
    ribbons.clear()
    if shows:shows.clear()

# ---- the shapes

static func facets(list):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for f in list:
        var n=(f[2]-f[0]).cross(f[1]-f[0]).normalized()
        if n.dot(f[0]+f[1]+f[2])<0.:
            n=-n
            f=[f[0],f[2],f[1]]
        for v in f:
            st.set_normal(n)
            st.add_vertex(v)
    return st.commit()

static func lump(cuts,rough=1.):
    var t=(1.+sqrt(5.))*.5
    var v=[Vector3(-1,t,0),Vector3(1,t,0),Vector3(-1,-t,0),Vector3(1,-t,0),Vector3(0,-1,t),Vector3(0,1,t),Vector3(0,-1,-t),Vector3(0,1,-t),Vector3(t,0,-1),Vector3(t,0,1),Vector3(-t,0,-1),Vector3(-t,0,1)]
    var f=[]
    for k in [[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]:
        f.append([v[k[0]].normalized(),v[k[1]].normalized(),v[k[2]].normalized()])
    for i in cuts:
        var more=[]
        for q in f:
            var a=((q[0]+q[1])*.5).normalized()
            var b=((q[1]+q[2])*.5).normalized()
            var c=((q[2]+q[0])*.5).normalized()
            more.append_array([[q[0],a,c],[a,q[1],b],[c,b,q[2]],[a,b,c]])
        f=more
    # Uneven on purpose: a round ball would show what it is.
    var bump=func(p):return p*(.90-.04*rough+.17*rough*sin(p.x*5.1+p.y*2.3)*cos(p.z*4.3+1.)+.09*rough*sin(p.y*7.+p.z*3.))
    return facets(f.map(func(q):return q.map(bump)))

static func spike():
    var f=[]
    for i in 5:
        var a=Vector3(-.18,cos(i*TAU/5.)*.5,sin(i*TAU/5.)*.5)
        var b=Vector3(-.18,cos((i+1)*TAU/5.)*.5,sin((i+1)*TAU/5.)*.5)
        f.append([Vector3(.5,0,0),a,b])
        f.append([Vector3(-.5,0,0),a,b])
    return facets(f)

# Seven flames in one body. UV2.x tells the shader which.
static func tongue(many=7):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for k in many:
        st.set_uv2(Vector2(k,0.))
        for i in 5:
            var ring=func(j,r,h):return Vector3(cos(j*TAU/5.)*r,h,sin(j*TAU/5.)*r)
            var a=ring.call(i,.62,0.)
            var b=ring.call(i+1,.62,0.)
            var c=ring.call(i,1.,.30)
            var d=ring.call(i+1,1.,.30)
            for f in [[a,d,b],[a,c,d],[c,Vector3(0,1,0),d]]:
                var n=(f[2]-f[0]).cross(f[1]-f[0]).normalized()
                if n.dot(Vector3(f[0].x+f[1].x+f[2].x,0.,f[0].z+f[1].z+f[2].z))<0.:
                    n=-n
                    f=[f[0],f[2],f[1]]
                for v in f:
                    st.set_normal(n)
                    st.set_uv2(Vector2(k,0.))
                    st.add_vertex(v)
    return st.commit()

# ---- one body

func cast(pool,at,v,s0,s1,life,kind,tone=Color.WHITE,gain=1.,pull=0.,drag=1.,stretch=0.,delay=0.):
    var p=pools[pool]
    var i=p.low
    var ends=p.ends
    var room=ends.size()
    while i<room and ends[i]>clock:i+=1
    if i>=room:
        # Full: the bodies take turns from the start.
        i=p.worst%room
        p.worst+=1
    p.low=i+1
    ends[i]=clock+delay+life
    p.ends=ends
    if i>=p.top:
        p.top=i+1
        p.mm.visible_instance_count=p.top
    p.mm.set_instance_transform(i,Transform3D(Basis(v,Vector3(s0,s1,pull),Vector3(drag,clock+delay,stretch)),at))
    p.mm.set_instance_custom_data(i,Color(life,dice.randf(),kind,gain))
    p.mm.set_instance_color(i,tone)

func lump_at(at,v,s0,s1,life,kind,tone=Color.WHITE,gain=1.,pull=0.,drag=1.,delay=0.):cast(0,at,v,s0,s1,life,kind,tone,gain,pull,drag,0.,delay)
func dart(at,v,wide,long,life,kind,tone=Color.WHITE,gain=1.,pull=0.,drag=.6,delay=0.):cast(1,at,v,wide,wide,life,kind,tone,gain,pull,drag,long,delay)
func puff(at,v,s0,s1,life,tone=SMOKE,gain=.7,pull=.5,drag=2.,delay=0.,kind=PUFF,air=1.):cast(2,at,v,s0,s1,life,kind,tone,gain,pull,drag,air,delay)
func light(at,size,life,tone=WARM,gain=1.,kind=ROUND,delay=0.,v=Vector3.ZERO,stretch=0.,pull=0.,grow=1.):
    if calm:gain*=.35
    cast(3,at,v,size,size*grow,life,kind,tone,gain,pull,.8,stretch,delay)

func way(flat=1.,lift=0.):
    var a=dice.randf()*TAU
    return Vector3(cos(a)*flat,lift,sin(a)*flat)
func few(n):return maxi(1,roundi(n*some))
func r(a,b):return dice.randf_range(a,b)

# ---- ribbons of light, drawn anew each frame: lightning, beams, tails

var ribbons=[]
func ribbon(points,widths,tone,core=.3):ribbons.append([points,widths,tone,core])
# A rope: two flat tones that alternate like its strands, no light.
func cord(points,wide,tone):
    if points.size()>3:
        var twist=[]
        for i in points.size():twist.append(tone if i%2 else tone.darkened(.30))
        tone=twist
    var w=[]
    w.resize(points.size())
    w.fill(wide)
    ribbon(points,w,tone,-1.)
func beam(a,b,wide,tone,core=.3,end=-1.):ribbon([a,b],[wide,wide if end<0. else end],tone,core)

func draw_lines(g):
    var m=lines.mesh
    m.clear_surfaces()
    if ribbons.is_empty():return
    var to=g.cam.global_transform.basis.z
    m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for row in ribbons:
        var pts=row[0]
        var n=pts.size()
        var left=[]
        for i in n:
            var along=pts[mini(i+1,n-1)]-pts[maxi(0,i-1)]
            var side=along.cross(to)
            side=side.normalized() if side.length_squared()>.000001 else Vector3.RIGHT
            left.append(side*row[1][i])
        for i in n-1:
            for c in [[i,-1.],[i,1.],[i+1,-1.],[i,1.],[i+1,1.],[i+1,-1.]]:
                m.surface_set_color(row[2] if not row[2] is Array else row[2][c[0]])
                m.surface_set_uv(Vector2(c[1],0.))
                m.surface_set_uv2(Vector2(row[3],0.))
                m.surface_add_vertex(pts[c[0]]+left[c[0]]*c[1])
    m.surface_end()
    ribbons.clear()

# A forked bolt. It thins towards the end, throws branches that thin faster, and jumps to a new path twice in its life.
func bolt(a:Vector3,b:Vector3,left,life,key,thick=1.,tone=Color("58c8ff")):
    var u=clampf(1.-left/maxf(.01,life),0.,1.)
    var beat=int(u*3.)
    var power=(1. if u<.16 else (.28 if u<.30 else (.95 if u<.5 else .55)))*(1.-smoothstep(.62,1.,u))
    if calm:power*=.5
    if power<=.02:return
    var d=RandomNumberGenerator.new()
    d.seed=int(key*1000.)*7+beat
    var span=a.distance_to(b)
    var n=clampi(int(span*1.5),5,13)
    var along=(b-a).normalized()
    var side=along.cross(Vector3(0,.743,.669)).normalized()
    var high=along.cross(side)
    var path=[a]
    var wide=[.30*thick]
    for i in range(1,n):
        var t=float(i)/n
        var off=span*.085*(sin(PI*t)*.6+.4)
        path.append(a.lerp(b,t)+side*d.randf_range(-1.,1.)*off+high*d.randf_range(-.6,.6)*off)
        wide.append(lerpf(.30,.11,t)*thick*d.randf_range(.8,1.25))
    path.append(b)
    wide.append(.05*thick)
    ribbon(path,wide,Color(tone,power),.24)
    for k in (2 if tier==0 else 4):
        var i=d.randi_range(1,n-2)
        var p=path[i]
        var aim=(path[i+1]-p).normalized().rotated(Vector3(0,.743,.669).normalized(),d.randf_range(.5,1.05)*(1. if d.randf()<.5 else -1.))
        var long=span*d.randf_range(.12,.28)
        var twig=[p]
        var thin=[wide[i]*.55]
        for j in 3:
            p+=aim.rotated(Vector3.UP,d.randf_range(-.6,.6))*long/3.
            twig.append(p)
            thin.append(wide[i]*[.4,.22,.03][j])
        ribbon(twig,thin,Color(tone,power*.8),.2)
    # It stands in its own light where it lands.
    for p in [a,b]:
        for c in 1:ribbon([p-Vector3(.5,0,0)*thick,p,p+Vector3(.5,0,0)*thick],[.02,.5*thick,.02],Color(tone,power*.8),.3)

# ---- recipes that everything shares

# A blast in order: light, a star of flame, rolls of fire in three tones, chips and sparks, then smoke.
func boom(p,size,tone=Color.WHITE,push=Vector3.ZERO,wood=true,smoke=SMOKE):
    var hot=WARM if tone==Color.WHITE else tone
    light(p+Vector3.UP*.3*size,size*3.1,.16,hot,.95)
    light(p+Vector3.UP*.3*size,size*2.3,.10,Color("ffe9a8") if tone==Color.WHITE else tone.lightened(.5),1.,STAR)
    light(Vector3(p.x,.06,p.z),size*3.6,.42,hot,.55,POOL)
    for i in few(7):
        var v=way(r(.5,1.),r(.15,1.1)).normalized()
        dart(p+v*size*.15,v,size*r(.13,.24),size*r(.9,1.55),r(.15,.24),FLARE,hot)
    # The heart burns longest and brightest, the skin is redder and goes first.
    for i in few(6):
        var v=way(r(.2,.8),r(.2,1.3))*size
        lump_at(p+v*.14,v*1.3+push,size*.22,size*r(.26,.46),r(.44,.62),FIRE,tone,r(1.12,1.36),size*.9,2.6)
    for i in few(13):
        var v=way(r(.8,1.6),r(.0,1.3))*size
        lump_at(p+v*.10,v*1.9+push,size*.14,size*r(.14,.38),r(.30,.58),FIRE,tone,r(.86,1.12),size*.9,3.2,r(0.,.06))
    for i in few(11):
        var v=way(r(.2,1.1),r(.4,1.5))*size
        puff(p+v*.25,v*1.05+push,size*.16,size*r(.26,.56),r(.9,1.6),smoke.darkened(r(0.,.34)),.72,.55*size,2.4,r(.10,.32),SOOT)
    for i in few(9):
        var v=way(r(2.,4.6),r(2.,6.))*sqrt(size)
        dart(p,v,.045*size+.02,.34*size+.1,r(.38,.75),SPARK,hot,1.,-9.,.7)
    if wood:
        chips(p,Vector3.ZERO,few(5),size)
        for i in few(4):lump_at(p,way(r(1.4,3.),r(3.4,6.))*sqrt(size),.36*sqrt(size),r(.34,.50)*sqrt(size),r(.9,1.3),PLANK,WOOD[i%3].darkened(r(0.,.2)),0.,-9.,.4)

# Splinters that tumble and fall back in the sea.
func chips(p,axis,many,size,tones=WOOD,long=1.):
    for i in many:
        var v=(way(r(1.1,2.8),r(2.4,5.2))+axis*r(.6,2.4))*sqrt(size)
        dart(p,v,r(.07,.14)*sqrt(size),r(.30,.62)*long*sqrt(size),r(.7,1.1),SOLID,tones[dice.randi()%tones.size()].darkened(r(0.,.2)),0.,-9.,.5)

func drift(p,size,many=4,tone=SMOKE,gain=.5,rise=.7,delay=0.):
    for i in few(many):puff(p+way(size*.3,r(0.,.3)*size),way(size*.35,rise*size),size*.25,size*r(.45,.8),r(1.,1.7),tone.darkened(r(0.,.18)),gain,.3,1.6,delay+r(0.,.2))

# ---- what the list of effects asks for

func begin(g):
    if clock>g.clock+.001:clear()
    clock=g.clock
    calm=not g.d.flashes
    if tier!=g.d.quality:
        tier=g.d.quality
        some=[.45,.72,1.,1.][tier]
        pools[0].mm.mesh=lump(0 if tier==0 else 1)
        pools[2].mm.mesh=lump(0 if tier==0 else 1,.35)
    var air=Vector2.from_angle(g.wildlife.wind)*(.5+.6*g.wildlife.gust)
    for skin in skins:
        skin.set_shader_parameter("clock",clock)
        skin.set_shader_parameter("night",g.tides.night)
        skin.set_shader_parameter("wind",air)
    for p in pools:
        p.low=0
        while p.top>0 and p.ends[p.top-1]<=clock:p.top-=1
        p.mm.visible_instance_count=p.top

# After everything has drawn: what goes on by itself, then the ribbons.
func finish(g):
    shows.tick(g)
    draw_lines(g)

const LIGHTER=.34     # how long after its moment an effect may still start: one that came into view late is left out

func event(g,fx):
    if fx.has("drawn"):return
    fx.drawn=true
    if fx.t>LIGHTER:return
    var p=g.to3(fx.p,fx.get("h",.73))
    if fx.has("look"):
        if fx.look:shows.call(fx.look,g,fx,p)
        return
    match fx.kind:
        "gun":muzzle(g,fx,p)
        "breach":
            var back=g.to3(fx.get("axis",Vector2.RIGHT))
            chips(p,back,few(7),.9)
            drift(p,.7,2,SMOKE,.5)
        "hit":
            if fx.has("contact"):strike(g,fx,p)

const TONES=[Color.WHITE,Color("64c6ff"),Color("c07aff")]
func tone_of(fx):return Color.WHITE if fx.get("element",-1)<0 else TONES[fx.element%3]

# ---- guns. Every one has its own shape of fire and its own bank of smoke.

const HEFT=[1.,.48,.93,1.32]
func gun_of(fx):
    if fx.has("gun"):return fx.gun
    var id=0
    for j in 4:
        if absf(HEFT[j]-fx.get("weight",1.))<absf(HEFT[id]-fx.get("weight",1.)):id=j
    return id

func muzzle(g,fx,p):
    var axis=g.to3(fx.get("axis",Vector2.RIGHT)).normalized()
    var side=Vector3(-axis.z,0.,axis.x)
    var tone=tone_of(fx)
    var hot=WARM if tone==Color.WHITE else tone
    var push=Vector3.ZERO
    if fx.get("enemy",false) or fx.get("escort",false):
        # Theirs is short and red, so the eye can tell it from your own.
        var red=Color("ff6a2a") if fx.get("enemy",false) else hot
        light(p+axis*.3,1.5,.10,red,.9)
        for k in few(3):dart(p,(axis+side*r(-.35,.35)+Vector3.UP*r(0.,.3)).normalized(),.20,r(.7,1.15),.15,FLARE,red)
        lump_at(p+axis*.25,axis*2.2,.18,.34,.24,FIRE,tone,1.1,.6,3.5)
        for k in few(3):puff(p+axis*.3,axis*r(1.,2.6)+side*r(-.5,.5)+Vector3.UP*.3,.18,r(.36,.52),r(.7,1.1),SMOKE,.55,.35,2.8,.05+.04*k,SOOT)
        return
    match gun_of(fx):
        1:
            # Quick gun: a needle, one ring of smoke no bigger than a hat.
            light(p+axis*.3,1.1,.07,hot,.9,STAR)
            dart(p,axis,.13,1.5,.11,FLARE,hot)
            for k in [-1.,1.]:dart(p,(axis*.5+side*k).normalized(),.08,.45,.09,FLARE,hot)
            dart(p,axis*16.,.05,.5,.16,SPARK,hot)
            puff(p+axis*.4,axis*1.7+Vector3.UP*.4,.10,.28,.55,PALE,.6,.4,2.4,.03)
        2:
            # Grape: a flat fan as wide as the five balls it throws.
            light(p+axis*.5,2.3,.10,hot,.8)
            for k in 7:
                var a=axis.rotated(Vector3.UP,(k-3)*.17)
                dart(p,a,.17,1.55-.16*absf(k-3),.14,FLARE,hot)
                if k%2==0:dart(p,a*r(8.,13.),.05,.4,.26,SPARK,hot,1.,-4.)
            for k in few(6):puff(p+axis.rotated(Vector3.UP,(k-2.5)*.2)*.5,axis.rotated(Vector3.UP,(k-2.5)*.26)*r(2.,2.9),.16,r(.34,.46),r(.7,1.),PALE,.52,.25,3.,.03)
        3:
            # Mortar: it spits up. A tall flame, a collar of smoke that rolls out round the mouth.
            light(p+Vector3.UP*.7,3.2,.16,hot,1.)
            var up=(axis*.55+Vector3.UP).normalized()
            dart(p,up,.42,2.5,.24,FLARE,hot)
            for k in 5:dart(p,(up+Vector3(cos(k*1.26),0.,sin(k*1.26))*.55).normalized(),.17,1.15,.17,FLARE,hot)
            for k in 3:lump_at(p+up*(.3+.45*k),up*3.4,.24,.50-.09*k,.36,FIRE,tone,1.22,.5,3.)
            for k in few(9):
                var a=k*TAU/few(9)
                puff(p,Vector3(cos(a),.12,sin(a))*3.,.22,.50,1.15,SMOKE,.62,.45,3.2,.05,SOOT)
            for k in few(4):puff(p+up*.8,up*r(2.,3.8),.25,r(.5,.75),r(1.2,1.7),SMOKE.darkened(.12),.62,.5,2.3,.10,SOOT)
        4:
            # Skipping gun: low and flat, with a cross bar, and the sea jumps under it.
            light(p+axis*.4,1.8,.10,hot,.9)
            dart(p,(axis+Vector3.DOWN*.16).normalized(),.26,1.9,.15,FLARE,hot)
            for k in [-1.,1.]:dart(p,(axis*.35+side*k).normalized(),.17,1.1,.13,FLARE,hot)
            for k in few(5):puff(Vector3(p.x,.30,p.z)+axis*(.5+.4*k),axis*2.2+side*r(-.5,.5),.14,.36,.75,PALE,.6,.1,3.,.03*k)
        5:
            # The swordfish leaves with a splash and a cheer of bubbles, there is no powder in it.
            light(p+axis*.3,1.3,.12,Color("9fe8ff"),.8)
            for k in few(9):dart(p,(axis*r(2.5,5.)+side*r(-1.2,1.2)+Vector3.UP*r(1.,3.4)),.09,.34,r(.4,.65),SOLID,Color("c9f4ff").darkened(r(0.,.16)),1.,-9.)
            for k in few(3):puff(p+axis*.3,axis*1.6+Vector3.UP*.5,.14,.4,.7,Color("e6fbff"),.6,-.4,2.4)
        6:
            # Bubble gun: a soft pop, a ring of small bubbles, no smoke.
            light(p+axis*.4,1.5,.16,Color("8ff0e6"),.8)
            for k in few(9):
                var a=axis*r(1.4,3.4)+side*r(-1.,1.)+Vector3.UP*r(.2,1.3)
                lump_at(p,a,.05,r(.09,.19),r(.5,.9),SOLID,[Color("b8fff2"),Color("d6eaff"),Color("ffd6f2")][k%3],1.,.9,2.6)
        7:
            # The great gun: fire forward, fire out of both sides, and a wall of smoke that hides the rail.
            light(p+axis*.9,5.4,.20,hot,1.)
            light(p+axis*.5,3.4,.12,Color("ffe9a8"),1.,STAR)
            dart(p,axis,.62,3.6,.26,FLARE,hot)
            for k in [-1.,1.]:
                dart(p+axis*.2,(axis*.25+side*k+Vector3.UP*.2).normalized(),.36,1.9,.21,FLARE,hot)
                dart(p,(axis+side*k*.5+Vector3.UP*.15).normalized(),.28,2.3,.20,FLARE,hot)
            for k in 6:lump_at(p+axis*(.3+.38*k),axis*(4.6-.3*k)+Vector3.UP*.5,.3,.68-.06*k,.34+.03*k,FIRE,tone,1.3-.05*k,.8,3.)
            for k in few(13):puff(p+axis*r(.2,1.3),axis*r(.6,4.)+side*r(-1.9,1.9)+Vector3.UP*r(.2,1.),.32,r(.6,.95),r(1.2,2.),SMOKE.darkened(r(0.,.25)),.66,.4,2.6,r(.03,.14),SOOT)
            for k in few(8):dart(p,axis*r(6.,12.)+side*r(-3.,3.)+Vector3.UP*r(0.,3.),.07,.5,r(.3,.5),SPARK,hot,1.,-8.)
        _:
            # The plain cannon: one long tongue and a slow round cloud after it.
            light(p+axis*.5,2.2,.11,hot,.9)
            dart(p,axis,.34,2.25,.18,FLARE,hot)
            for k in [-1.,1.]:dart(p,(axis+side*k*.42+Vector3.UP*.1).normalized(),.17,1.05,.14,FLARE,hot)
            lump_at(p+axis*.3,axis*3.2,.2,.42,.26,FIRE,tone,1.25,.4,3.4)
            lump_at(p+axis*.8,axis*3.6,.16,.32,.22,FIRE,tone,1.1,.4,3.4)
            for k in few(5):puff(p+axis*(.4+.3*k),axis*(3.1-.4*k)+side*r(-.35,.35)+Vector3.UP*.25,.2,.56-.05*k,r(.85,1.3),SMOKE.lightened(.16),.6,.35,2.6,.04+.02*k,SOOT)

# ---- what a hit throws up depends on the gun that made it and on what it met

func strike(g,fx,p):
    var axis=g.to3(fx.get("axis",Vector2.RIGHT))
    var back=-axis
    var surface=fx.get("surface",0)
    var arm=fx.get("arm",-1)
    var big=fx.get("critical",false) or fx.get("lethal",false)
    var push=Vector3.ZERO
    if g.views.has(fx.get("ship_id",-999)):
        var v=g.views[fx.ship_id].get("v",Vector2.ZERO)
        push=g.to3(v)
        p=g.views[fx.ship_id].node.to_global(fx.anchor)
    var tone=tone_of(fx)
    var hot=WARM if tone==Color.WHITE else tone
    if fx.get("spit",false):
        # A spark on a fuse or a tail of fire behind something that falls.
        lump_at(p,Vector3.UP*.3,.10,.26,.36,FIRE,tone,1.1,.5)
        puff(p,Vector3.UP*.5,.12,.32,.8,SMOKE,.5,.4,2.,.08,SOOT)
        return
    match surface:
        3:
            dart(p,back.normalized(),.10,.5,.10,FLARE,hot)
            return
        4:
            # Flesh and shell: a slap of light and wet scales, no gunpowder.
            light(p,1.1 if not big else 1.8,.10,Color("fff0cf"),.9,STAR)
            for k in few(6 if not big else 10):dart(p,(back*r(.8,2.4)+way(r(.6,2.),r(1.6,4.)))*(1.3 if big else 1.),.11,.32,r(.4,.7),SOLID,[Color("e6fbff"),Color("bfe9f2"),Color("ff9d8a")][k%3],.8,-9.)
            puff(p,back*.8+Vector3.UP*.5,.14,.42,.55,Color("eefcff"),.55,-.3)
            return
        5:
            # Canvas: no fire, rags of sail.
            for k in few(5):lump_at(p,back*r(.5,1.6)+way(.9,r(.4,1.8)),.12,.10,r(.7,1.2),SOLID,Color("e9dfc6").darkened(r(0.,.2)),0.,-3.2,1.6)
            puff(p,back*.5,.1,.3,.5,PALE,.5)
            return
        6:
            # Iron rings: a hard star and a spray of white sparks.
            light(p,1.6,.10,Color("fff0c2"),1.,STAR)
            for k in few(9):dart(p,back*r(2.,6.)+way(r(.5,3.),r(1.,5.)),.045,.42,r(.25,.5),SPARK,Color("ffc862"),1.,-10.,.5)
            puff(p,back*.8+Vector3.UP*.5,.14,.36,.6,SMOKE,.5)
            return
        7:
            for k in few(9):dart(p,back*r(1.,3.)+way(1.,r(1.,3.4)),.10,.26,r(.5,.9),SOLID,[Color("cfeeff"),Color("fff3c0")][k%2],1.,-9.)
            light(p,1.2,.10,Color("ffe9b0"),.9,STAR)
            return
    var s=1.35 if big else 1.
    match arm:
        1:
            light(p,.9*s,.07,hot,.9,STAR)
            for k in few(3):dart(p,back*r(1.,2.6)+way(.9,r(1.,2.6)),.05,.24,r(.25,.45),SPARK,hot,1.,-9.)
            chips(p+push*.02,back,2,.45)
        2:
            light(p,1.2*s,.08,hot,.8)
            lump_at(p,back*.6+push,.12,.26*s,.26,FIRE,tone,1.1,.6,3.)
            chips(p,back+Vector3.UP*.3,few(5),.55*s,WOOD,1.3)
            puff(p,back*1.2+Vector3.UP*.3+push,.12,.34,.55,Color("b79f86"),.5)
        4:
            # It comes in at the waterline: the planks fly up, with the sea after them.
            light(p,1.4*s,.08,hot,.8)
            for k in few(6):dart(p,Vector3.UP*r(3.,6.)+way(r(.3,1.2))+back*.6,r(.10,.15),r(.4,.75),r(.6,.9),SOLID,WOOD[k%3],0.,-9.5)
            for k in few(4):dart(p,Vector3.UP*r(2.,4.5)+way(.8),.10,.36,.6,SOLID,Color("dff8ff"),.9,-9.5)
        _:
            light(p,2.*s,.10,hot,.9)
            light(p,1.5*s,.07,Color("ffe9a8") if tone==Color.WHITE else tone,.9,STAR)
            for k in few(3):lump_at(p+way(.1),back*r(.4,1.2)+way(.5,r(.3,1.1))+push,.15*s,r(.28,.42)*s,r(.28,.42),FIRE,tone,r(1.0,1.28),.7,2.8)
            chips(p,back,few(6),.8*s)
            for k in few(3):puff(p,back*.8+way(.4,r(.5,1.1))+push,.16*s,r(.34,.52)*s,r(.8,1.3),SMOKE.darkened(.1),.56,.4,2.2,r(.08,.2),SOOT)
    if surface==11:
        boom(p,.9,tone)
    elif surface==8 and arm!=4:
        for k in few(5):dart(p,Vector3.UP*r(2.,4.)+way(.9)+back*.5,.10,.34,.55,SOLID,Color("dff8ff"),.9,-9.5)
# Looks that light the sea and the ships near them.
const HOT=["u0","u11","sweep","feathers"]
