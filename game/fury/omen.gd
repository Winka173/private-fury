extends RefCounted
# Signs of what is about to hurt, drawn as a part of the sea (omen.gdshader): dark water, a hem of foam and one thin line
# on the exact reach, a front that arrives with the blow. feel.gd hands over every mark of danger through take(); the blows
# that have a body of their own get it here: the ring of fire, the threads of the jellyfish, the drifting storm.
# Only pictures: nothing of a fight is read back from here, and the dice are pyre.gd's own.
const MOST=130
const ROOM=.8            # as in the shader
const DISC=0.
const FAN=1.
const LANE=2.
const LIGHTS=3.
const STORM=4.
const RING=5.
const WAY=6.
const HEAD=7.
const RIPPLE=8.
var field
var skin
var used=0
var fires                # the wall of flame: tongues of its own, so ships may burn as well
var lit=0
var heads                # thunderheads round the drifting dark
var cloth
var stacked=0

func setup(g):
    skin=ShaderMaterial.new()
    skin.shader=preload("res://omen.gdshader")
    skin.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    skin.render_priority=1
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE
    field=MultiMesh.new()
    field.transform_format=MultiMesh.TRANSFORM_3D
    field.use_colors=true
    field.use_custom_data=true
    field.mesh=plane
    field.instance_count=MOST
    field.visible_instance_count=0
    var node=MultiMeshInstance3D.new()
    node.multimesh=field
    node.material_override=skin
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.custom_aabb=AABB(Vector3(-65,-10,-65),Vector3(130,40,130))
    g.add_child(node)
    g.artillery.groups.append(node)
    fires=g.artillery.batch(g,g.artillery.pyre.tongue(4),g.artillery.fire.flame_material,150,true)
    cloth=ShaderMaterial.new()
    cloth.shader=preload("res://thunderhead.gdshader")
    cloth.render_priority=2
    heads=g.artillery.batch(g,QuadMesh.new(),cloth,HEADS*3,true)

func begin(g,paper):
    if field==null:setup(g)
    used=0
    lit=0
    stacked=0
    for key in ["clock","night"]:cloth.set_shader_parameter(key,g.clock if key=="clock" else g.tides.night)
    for pair in [["clock",g.clock],["night",g.tides.night],["paper",paper if paper!=null else 0.],["fine",g.d.quality>0]]:skin.set_shader_parameter(pair[0],pair[1])
    if g.mode=="play":
        for z in g.r.get("zones",[]):
            if z.has("big"):draught(g,z)

func finish():
    # One unseen mark when there is none: the shader is built before the first fight.
    if used==0:add(Vector2.ZERO,Vector2.RIGHT,Vector2.ONE*.1,LIGHTS,0.,0.,.006,Color.BLACK)
    field.visible_instance_count=used
    fires.visible_instance_count=lit
    heads.visible_instance_count=stacked

# half: the true half sizes of the shape, along its axis and across.
func add(p,axis,half,kind,t,more,strength,tone,extra=0.):
    if used>=MOST or strength<=.005:return
    var s=(half+Vector2.ONE*ROOM)*2.
    field.set_instance_transform(used,Transform3D(Basis(Vector3(axis.x,0.,axis.y)*s.x,Vector3.UP,Vector3(-axis.y,0.,axis.x)*s.y),Vector3(p.x,.095+.0004*used,p.y)))
    field.set_instance_custom_data(used,Color(kind,t,more,strength))
    field.set_instance_color(used,Color(tone.r,tone.g,tone.b,extra))
    used+=1

# What feel.gd is asked to lay on the water. True when it is a sign of danger or of the way out of it, and has been drawn here.
# The old marks carried a margin of a twentieth round their true reach.
func take(feel,p,axis,size,data,tone):
    match int(data.r):
        0:add(p,axis,size/2.1,DISC,data.g,data.b,data.a,tone)
        1:add(p,axis,size*.5,FAN,data.g,data.b,data.a,tone,float(size.x>=22.))
        2:
            if tone==feel.MINT:add(p,axis,Vector2(size.x*.5,size.y*.42),WAY,0.,0.,data.a,tone)
            else:add(p,axis,Vector2(size.x*.5,size.y/2.1),LANE,data.g,0.,data.a,tone)
        3:
            if not tone in [feel.MINT,feel.RED,feel.GOLD]:return false
            add(p,axis,size*.5,LIGHTS,0.,0.,data.a,tone)
        5:
            if data.b<0.:return false
            add(p,axis,size/2.1,RING,data.g,data.b,data.a,tone)
        10:
            if not tone in [feel.MINT,feel.RED]:return false
            add(p,axis,size*.5,HEAD,0.,0.,data.a,tone)
        _:return false
    return true

# Rings that somebody sends over the water, and a place that hurts between two circles and nowhere else.
func ripple(p,out,strength,tone):add(p,Vector2.RIGHT,Vector2.ONE*out,RIPPLE,0.,0.,strength,tone)
func belt(p,out,into,t,strength,tone):add(p,Vector2.RIGHT,Vector2.ONE*out,DISC,t,0.,strength,tone,into/out)

# ---- blows with a body of their own

func due(s,key,clock,gap):
    if clock<s.get(key,-9.) and s[key]-clock<3.:return false
    s[key]=clock+gap
    return true

# How far along its lane a thing that runs it has come, 0 to 1: it lies in wait at the start, then it goes, and it is over the middle with the blow.
func dash(s,now,run=.6):
    var t=now-s.end
    if t<-run:return .07*smoothstep(s.born,s.end-run,now)
    return minf(1.,.07+.93*(t+run)/(run+.45))

# A fin comes up, waits, and goes under again.
func dive(s,now):return 1.1*(1.-smoothstep(s.born,s.born+.3,now))+1.3*smoothstep(s.end+.22,s.end+.45,now)

const STINGS=[Color("7fe0ff"),Color("ff9fe0")]
const GHOST=Color("8fe6d2")
const STARLIGHT=Color("ffe9a8")

# The lanes of rulers. True when the lane needs no other mark.
func lane(g,feel,s):
    var left=s.end-g.r.time
    var axis=Vector2.from_angle(s.dir)
    if s.has("sting"):return sting(g,s,left,axis)
    if left<0. or not (s.has("fin") or s.has("ghost") or s.has("link")):return false
    var t=clampf(inverse_lerp(s.born,s.end,g.r.time),0.,1.)
    var seen=minf(1.,t*5.)
    var mid=s.p+axis*s.span*.5
    var half=Vector2(s.span*.5,s.half)
    if s.has("fin"):
        add(mid,axis,half,LANE,t,0.,seen,feel.RED,1.)
        # White water where the fin cuts the sea: that is what the eye follows.
        var go=clampf(1.-(left-.1)/.6,0.,1.)
        add(s.p+axis*(s.span*dash(s,g.r.time)+.35),axis,Vector2(1.1+.5*go,.95+.45*go),HEAD,0.,1.,seen*(.7+.3*go),Color("dff6ff"))
    elif s.has("ghost"):add(mid,axis,half,LANE,t,0.,seen,GHOST,1.)   # cold water where the dead ships will pass
    else:
        # Light runs along the thread from star to star, faster and faster, until it burns.
        add(mid,axis,half,LANE,t,0.,seen*.8,feel.RED,1.)
        var pyre=g.artillery.pyre
        for k in (2 if g.d.quality==0 else 3):
            var u=fposmod(k/3.+1.4*t+1.6*t*t,1.)
            var at=s.p+axis*s.span*u
            var dot=.10+.16*t
            var long=.45+.9*t
            pyre.ribbon([g.to3(at-axis*long,.58),g.to3(at,.58),g.to3(at+axis*.22,.58)],[.01,dot,.01],Color(STARLIGHT,seen*sin(PI*u)),.45)
    return true

# Threads hang from the bell over the whole lane. Sparks run outward in them; at the blow they let go a blue discharge.
func sting(g,s,left,axis):
    if left<-.34:return true
    var t=clampf(inverse_lerp(s.born,s.end,g.r.time),0.,1.)
    var pyre=g.artillery.pyre
    var side=axis.orthogonal()
    if s.p.distance_to(g.player.p)>s.span+12.:return true
    if left>0.:
        var seen=minf(1.,t*4.)
        add(s.p+axis*s.span*.5,axis,Vector2(s.span*.5,s.half),LANE,t,0.,seen,Color("ff6a8a"),1.)
        var many=5 if g.d.quality<2 else 7
        for k in (1 if g.d.quality<2 else 2):
            var path=[]
            var wide=[]
            var tones=[]
            var way=1. if k==0 else -1.
            for i in many+1:
                var u=i/float(many)
                var far=lerpf(1.6,s.span*minf(1.,t*3.5+.1),u)
                var sway=s.half*.62*way*sin(u*5.+g.clock*2.1+s.dir*3.)*smoothstep(0.,.25,u)
                path.append(g.to3(s.p+axis*far+side*sway,1.3*(1.-u)*(1.-u)+.22))
                # A spark is a knot of light in the thread
                var knot=pow(maxf(0.,sin(u*9.-g.clock*(5.+9.*t)+k*1.7)),6.)
                wide.append((.10+.15*knot*(.5+t))*(1.-.55*u))
                tones.append(Color(STINGS[k].lerp(Color.WHITE,.6*knot),seen*(.50+.5*knot)))
            pyre.ribbon(path,wide,tones,.22)
        return true
    for k in (1 if g.d.quality==0 else 2):
        pyre.bolt(g.to3(s.p+axis*1.5,1.),g.to3(s.p+axis*s.span*(1.-.25*k)+side*s.half*(.0 if k==0 else .7),.15),.34+left,.34,s.dir+s.end+k*.37,.85,Color("58c8ff"))
    if not s.has("spark"):
        s.spark=true
        for i in 4:
            var at=g.to3(s.p+axis*s.span*(.25+.22*i),.1)
            pyre.light(at,2.6,.45,Color("58c8ff"),.8,pyre.POOL,.03*i)
            for j in pyre.few(3):pyre.dart(at,pyre.way(1.6,pyre.r(2.,4.)),.05,.35,.45,pyre.SPARK,Color("9fe4ff"),1.,-8.)
    return true

# A ring that runs over the water. Of fire: a low wall of flame with smoke behind it, open in two places.
const SLOTS=48
func ring(g,feel,s):
    if not s.has("fire"):return false
    var r=g.r
    var wait=r.time<s.go
    var t=clampf(inverse_lerp(s.born,s.go,r.time),0.,1.)
    var reach=.8+maxf(0.,r.time-s.go)*s.speed
    # It is laid out wide, and is drawn in to where it will start.
    if wait:reach=lerpf(4.6,1.,smoothstep(.84,1.,t))
    var gone=smoothstep(0.,.6,s.until-r.time)
    add(s.p,Vector2.from_angle(s.dir),Vector2.ONE*(reach+.35),RING,t if wait else 1.,s.open,gone*(.9 if wait else .75)*minf(1.,t*6.),Color("ff5a1e"))
    var open=1. if wait else 1.-smoothstep(s.go+.8,s.go+1.5,r.time)
    for k in [0.,PI]:
        var axis=Vector2.from_angle(s.dir+k)
        add(s.p+axis*6.6,axis,Vector2(3.5,1.35),WAY,0.,0.,open*minf(1.,t*4.),feel.MINT)
    var pyre=g.artillery.pyre
    var size=(.30+.36*t)*(1.-.35*smoothstep(.84,1.,t)) if wait else .84*smoothstep(s.go-.2,s.go+.35,r.time)*gone
    if wait:size*=minf(1.,t*6.)
    size=maxf(.02,size)
    var step=1 if g.d.quality>0 else 2
    for half in 2:
        var from=s.dir+half*PI+s.open
        var span=PI-2.*s.open
        for j in range(0,SLOTS,step):
            # Every other tongue only joins when the ring has room for it.
            var room=1. if j%4==0 else (smoothstep(1.4,2.6,reach) if j%2==0 else smoothstep(4.,7.,reach))
            if room<.05 or lit>=fires.instance_count:continue
            var n=fposmod(j*.618+half*.31,1.)
            var way=Vector2.from_angle(from+span*(j+.5)/SLOTS)
            var at=s.p+way*(reach+.22*(n-.5))
            if at.distance_squared_to(g.player.p)>300.:continue
            var z=size*room*(.72+.5*n)
            fires.set_instance_transform(lit,Transform3D(Basis.from_scale(Vector3(z,z*1.12,z)),g.to3(at,.05)))
            # The wind of its own run lays the flames back.
            var back=-way*(0. if wait else 1.7)
            fires.set_instance_custom_data(lit,Color(n*37.,back.x,back.y,1.))
            lit+=1
    if due(s,"smoke",g.clock,[.10,.05,.035,.03][g.d.quality]) and size>.25:
        for k in 2:
            var way=Vector2.from_angle(s.dir+k*PI+s.open+(PI-2.*s.open)*pyre.r(.02,.98))
            var at=s.p+way*reach
            if at.distance_squared_to(g.player.p)>300.:continue
            var v=way*(0. if wait else s.speed*.55)
            pyre.puff(g.to3(at-way*.3,.75*size+.3),Vector3(v.x,1.1,v.y),.20*size+.08,pyre.r(.5,.9)*(.45+.6*size),1.25,pyre.SMOKE.darkened(pyre.r(.25,.5)),.55,.4,1.2,0.,pyre.SOOT)
            if k==0:pyre.dart(g.to3(at,.4),Vector3(v.x,0.,v.y)+pyre.way(.9,pyre.r(2.,4.)),.045,.3,.6,pyre.SPARK,pyre.WARM,1.,-4.)
    return true

# The drifting dark of the Sky Sea: a ring of thunderheads that turns as it comes. Lightning stays inside it.
const HEADS=13
func storm(g,s,show,reach):
    var pyre=g.artillery.pyre
    var way=s.v.normalized()
    add(s.p,Vector2.from_angle(s.seed),Vector2.ONE*reach*1.3,STORM,0.,s.seed,show,Color.WHITE)
    add(s.p,Vector2.RIGHT,Vector2.ONE*reach*.9,DISC,-1.,0.,show,Color("ff4a2e"))
    for k in 2:add(s.p+way*(reach+1.5+1.0*k),way,Vector2.ONE*(.85-.14*k),HEAD,0.,0.,show*(.95-.3*k),Color("ff4a2e"))
    if s.p.distance_squared_to(g.player.p)>600.:return
    if due(s,"flash_at",g.clock,pyre.r(.5,1.2)):
        var a=pyre.dice.randf()*TAU
        s.flash=[a,a+pyre.r(.5,1.2),g.clock]
        if show>.5:pyre.light(g.to3(s.p,.1),reach*1.5,.22,Color("6a5ad8"),.4,pyre.POOL)
    var age=g.clock-s.flash[2]
    var glow=(1. if age<.07 else (.25 if age<.13 else .8))*smoothstep(.34,.10,age)*(.35 if pyre.calm else 1.)
    var row=[]
    var many=HEADS if g.d.quality>0 else 9
    for i in many:
        var a=i*TAU/many+g.clock*.16+s.seed
        var n=fposmod(i*.618+s.seed,1.)
        var out=Vector2.from_angle(a)
        row.append([s.p+out*reach*(1.04+.08*n),(1.55+.75*n)*float(HEADS)/many*(1.+.05*sin(g.clock*1.7+i)),n,glow*maxf(0.,1.-absf(angle_difference(a,s.flash[0]))/.9)])
    row.sort_custom(func(a,b):return a[0].y<b[0].y)
    for h in row:
        if stacked>=heads.instance_count:break
        heads.set_instance_transform(stacked,Transform3D(Basis.IDENTITY,g.to3(h[0],.75)))
        heads.set_instance_custom_data(stacked,Color(h[1]*lerpf(.4,1.,show),h[2],h[3],show*.97))
        stacked+=1
    if age<.26 and show>.5:
        pyre.bolt(g.to3(s.p+Vector2.from_angle(s.flash[0])*reach*.84,1.3),g.to3(s.p+Vector2.from_angle(s.flash[1])*reach*.62,.3),.26-age,.26,s.flash[2],.5,Color("b6a4ff"))

# The flagship carries an admiral's pennant and a lantern at the stern. Nothing lies round her on the sea.
func colours(g,e):
    var pyre=g.artillery.pyre
    var fore=Vector2.from_angle(e.dir)
    var top=g.to3(e.p+fore*.25*e.size,MAST*e.size)
    var wind=Vector2.from_angle(g.wildlife.wind)
    var path=[]
    var wide=[]
    for i in 10:
        var u=i/9.
        var off=wind*3.6*u*e.size+wind.orthogonal()*.42*sin(u*6.-g.clock*5.)*u*e.size
        path.append(top+Vector3(off.x,-.5*u*u+.10*sin(u*8.-g.clock*6.),off.y))
        wide.append((.26*(1.-u)+.05)*e.size)
    pyre.cord(path,.1,Color("ffcf5a"))
    pyre.ribbons[-1][1]=wide
    var stern=e.p-fore*2.2*e.size
    pyre.light(g.to3(stern,1.9*e.size),1.5*e.size,.06,Color("ffc35a"),.9)
    pyre.light(g.to3(stern-fore*.6,.1),5.2*e.size,.06,Color("ffb347"),.35+.25*g.tides.night,pyre.POOL)
const MAST=5.

# A mouth drinks the sea: spray and light are torn off the water all round it and fly in.
func draught(g,z):
    if not due(z,"sip",g.clock,[.10,.05,.035,.03][g.d.quality]):return
    var pyre=g.artillery.pyre
    var to=g.to3(z.p,.2)
    for e in g.enemies:
        if e.boss and e.hp>0 and g.views.has(e.id) and g.views[e.id].has("deep") and g.views[e.id].deep.has("mouth"):to=g.views[e.id].deep.mouth
    for k in 2:
        var at=g.to3(z.p+Vector2.from_angle(pyre.dice.randf()*TAU)*z.radius*pyre.r(.95,1.5),.1)
        var life=pyre.r(.55,.85)
        # First it is lifted, then it falls in: an arc that ends in the mouth.
        var v=(to-at)/life
        pyre.dart(at,v+Vector3(0.,1.6,0.),.05,pyre.r(.5,.9),life,pyre.SPARK,Color("cfeaff") if k==0 else Color("ffe0a0"),1.,-3.2/life,.01)
        if k==0 and pyre.dice.randf()<.5:pyre.puff(at,v*.8+Vector3(0.,1.2,0.),.12,pyre.r(.3,.5),life,Color("e6f4ff"),.5,-2./life,.01,0.,pyre.PUFF,0.)
