extends RefCounted
# The enemies of the later seas. Each asks one thing of the steering thumb:
#   miner   crosses ahead and leaves a fence of mines  go round the end, or through a gap
#   whaler  fires a harpoon down a marked lane         cross the lane, or the ship is held for a moment
#   mortar  lobs three shells along your course        turn off the course, or come in close where it cannot fire
#   ray     charges the water round itself             break off and run straight out of the ring, then come back
# They only have hull. Which sea has which: FOES in fury/coral.gd. Models: tools/foes.py.
# A new kind is an ordinary enemy of role 0 with "foe" set. combat.gd moves it, steer() says where to.
const KINDS=["miner","whaler","mortar","ray"]
const NAME={"miner":"Tàu rải mìn","whaler":"Tàu săn cá voi","mortar":"Tàu súng cối","ray":"Cá đuối sét"}
# hp is a share of the hull of an ordinary gun ship of the same stage: between a raider (.75) and a large ship (1.55).
const KIND={
    "miner":{"hull":"miner_1","size":.60,"hp":1.,"pace":5.,"helm":1.8,"like":"fort_1"},
    "whaler":{"hull":"whaler_1","size":.60,"hp":.95,"pace":2.7,"helm":1.4,"like":"saw_2"},
    "mortar":{"hull":"mortar_1","size":.68,"hp":1.35,"pace":2.3,"helm":1.2,"like":"fort_2"},
    "ray":{"hull":"","size":.82,"hp":1.1,"pace":4.6,"helm":2.3,"like":""}}
# Stern, bow and beam for fury/hulls.gd.
const FORM={"miner":[2.9,2.7,1.34],"whaler":[3.15,3.35,.92],"mortar":[2.68,2.66,1.48]}
const MINE_LIFE=11.
const MINE_ARM=1.1
const MINE_REACH=1.5
const MINE_MOST=12
const LANE=13.
const AIM=1.45
const LANE_HALF=.95
const SHAFT=24.
const RING=5.
const CHARGE=1.7

# --- who comes ----------------------------------------------------------------
# Two waves in five bring a new kind, if the sea has one. Everything else keeps its old order.
func pick(g):
    var r=g.r
    var list=g.Coral.FOES[clampi(int(r.zone),0,8)] if r.kind!="demo" else []
    var beat=r.wave_index%5
    if list.is_empty() or beat not in [2,4]:return ""
    var turn=int(r.wave_index/5)*2+int(beat==4)
    var kind=list[(turn+maxi(0,r.stop)%10)%list.size()]
    var same=0
    for e in g.enemies:
        if e.get("foe","")==kind and e.hp>0:same+=1
    return kind if same<2 else ""

func send(g,kind,from):
    var e=g.deploy(0,from)
    var spec=KIND[kind]
    e.foe=kind
    e.size=spec.size
    e.pace=spec.pace
    e.helm=spec.helm
    e.max=roundi(e.max*spec.hp)
    e.hp=e.max
    e.next=g.r.time+2.2
    if kind=="ray":
        e.model="beast_ray"
        e.surfaced_at=g.r.time
    elif g.r.zone==5:e.ambush_until=g.r.time+2.25
    if not g.r.has("foes_met"):g.r.foes_met=[]
    if kind not in g.r.foes_met:
        g.r.foes_met.append(kind)
        g.say(NAME[kind])
    return e

# --- where it goes --------------------------------------------------------------
func steer(g,e,dir,distance,side,_wish):
    var p=g.player.p
    var course=Vector2.from_angle(g.player.dir)
    match e.foe:
        "miner":
            # To and fro across the bow, drawing a fence of mines. Once passed it sails on beside the ship.
            var local=(e.p-p).rotated(-g.player.dir)
            if local.x<1.5:return course+course.orthogonal()*clampf((5.5 if local.y>0. else -5.5)-local.y,-1.,1.)*.5
            if not e.has("tack") or local.y*e.tack>4.6:e.tack=-1. if local.y>0. else 1.
            return course.orthogonal()*e.tack+course*clampf((8.-local.x)*.25,-.2,.9)
        "whaler":
            if e.get("aim_until",0.)>g.r.time:return Vector2.from_angle(e.lane_dir)
            return perch(g,e,7.6)
        "mortar":
            if e.get("recoil",0.)>g.r.time:return Vector2.from_angle(e.dir)
            return perch(g,e,10.6)
        "ray":
            if e.get("spark_at",0.)>g.r.time:return Vector2.from_angle(e.dir)
            if e.get("spent",0.)>g.r.time:
                e.pace=2.2
                return dir.orthogonal()*side-dir*.55
            e.pace=6.4 if distance>4. else KIND.ray.pace
            return e.p.direction_to(p+g.player.v*.35)
    return dir

# What a tall phone shows round the ship, with a mast's height to spare.
func in_view(gap):return absf(gap.x)<8. and gap.y>-15. and gap.y<14.

# A place to shoot from that the tall screen shows: above or below the ship rather than far out on the beam.
func perch(g,e,reach):
    var off=e.p-g.player.p
    var x=clampf(off.x,-4.2,4.2)
    var goal=g.player.p+g.player.v*.5+Vector2(x,(-1. if off.y<2. else 1.)*sqrt(reach*reach-x*x))
    var way=goal-e.p
    if way.length()>1.6:return way
    return way*.4+Vector2.from_angle(e.dir)

# --- what it does ----------------------------------------------------------------
func tick(g,e):
    if e.hp<=0 or e.ice>0. or e.get("approaching",false) or g.buff("freeze"):return
    var r=g.r
    var gap=e.p-g.player.p
    var away=gap.length()
    match e.foe:
        "miner":
            var local=gap.rotated(-g.player.dir)
            # Left behind and out of sight, it comes round and in again from ahead, as every straggler does (fury/battle.gd, pulse).
            if local.x<1. and not in_view(gap):
                var course=Vector2.from_angle(g.player.dir)
                var far=minf(8.8/maxf(.05,absf(course.x)),15.5/maxf(.05,absf(course.y)))
                var at=g.player.p+course*far+course.orthogonal()*signf(local.y)*3.
                var berth=g.constrain(at,1.6)
                if berth.distance_to(at)>1. or g.enemies.any(func(o):return o.id!=e.id and o.p.distance_to(at)<4.):return
                e.p=berth
                e.v=-course*2.
                e.dir=(course.orthogonal()*-signf(local.y)).angle()
                e.erase("tack")
                e.next=r.time+.5
                return
            # Only ahead of the bow: a mine astern of the ship asks nothing of anyone.
            if r.time<e.next or away>13. or local.x<3.4 or absf(local.y)>6.:return
            e.next=r.time+1.25
            lay(g,e)
        "whaler":
            if e.get("aim_until",0.)>0.:
                if r.time<e.aim_until:return
                e.aim_until=0.
                e.next=r.time+4.6
                loose(g,e)
            elif r.time>=e.next and away<11. and away>3.6:
                # The lane lies where the ship will be if it holds its course.
                var lead=(AIM+away/SHAFT)*g.rng.randf_range(.88,1.04)
                var goal=g.player.p+g.player.v*lead
                # No shot at a ship that will be out of reach of the line.
                if goal.distance_to(e.p)>LANE-.5:return
                e.lane_dir=e.p.direction_to(goal).angle()
                e.lane_from=e.p
                e.aim_until=r.time+AIM
                e.wind_up=e.aim_until
                e.still_until=e.aim_until
                g.powder.at(g,"rope",e.p,2.,.8)
        "mortar":
            if r.time<e.next or away>15. or away<6.:return
            e.next=r.time+6.2
            e.recoil=r.time+.8
            e.wind_up=r.time+.3
            var aside=g.player.v.orthogonal().normalized()
            for i in 3:
                var wait=1.75+.45*i
                var at=g.player.p+g.player.v*wait*.86+aside*g.rng.randf_range(-.5,.5)
                g.danger(at,2.,wait,26)
                r.zones[-1].merge({"shell":"shell%d_%d"%[e.id,i],"from":e.p+Vector2.from_angle(e.dir)*e.size*.6})
            g.powder.at(g,"thump",e.p,2.,.8)
            g.effect(e.p+Vector2.from_angle(e.dir)*e.size*.7,"gun")
            g.effects[-1].merge({"axis":Vector2.from_angle(e.dir),"enemy":true,"pitch":.7})
        "ray":
            if e.has("spark_at"):
                if r.time<e.spark_at:return
                e.erase("spark_at")
                e.spent=r.time+2.4
                e.next=r.time+3.4
                discharge(g,e)
            elif r.time>=e.next and away<4.3:
                e.spark_at=r.time+CHARGE
                e.wind_up=e.spark_at
                e.still_until=e.spark_at
                e.spot=e.p
                g.danger(e.p,RING,CHARGE,28)
                r.zones[-1].owner=e.id
                g.powder.at(g,"charge",e.p,0.,1.25)

# --- mines -------------------------------------------------------------------------
func lay(g,e):
    var r=g.r
    if not r.has("mines_laid"):r.mines_laid=[]
    if r.mines_laid.size()>=MINE_MOST:return
    r.mine_count=r.get("mine_count",0)+1
    r.mines_laid.append({"p":e.p-Vector2.from_angle(e.dir)*e.size*3.4,"born":r.time,"key":"laid%d"%r.mine_count})
    g.powder.at(g,"splash",e.p,0.)

func loose(g,e):
    var r=g.r
    if not r.has("shafts"):r.shafts=[]
    r.shaft_count=r.get("shaft_count",0)+1
    r.shafts.append({"from":e.lane_from,"dir":e.lane_dir,"born":r.time,"id":e.id,"far":0.,"held":0.,"key":"shaft%d"%r.shaft_count})
    g.powder.at(g,"bow",e.p,6.,.6)
    g.powder.at(g,"gun2",e.p,-3.)

func discharge(g,e):
    var r=g.r
    for i in 6:
        var way=Vector2.from_angle(TAU*i/6.+e.id)
        r.links.append([e.spot+way*.6,e.spot+way*RING*.96,r.time+.28])
    g.signal_wave(e.spot,RING,"9fe8ff")
    g.powder.at(g,"thunder",e.p,-3.,1.3)

# Once a step, whoever is left: mines in the water, harpoons in the air, rings whose ray is gone.
func sea_tick(g,_dt):
    var r=g.r
    var me=g.player.p
    if r.has("mines_laid"):
        for i in range(r.mines_laid.size()-1,-1,-1):
            var m=r.mines_laid[i]
            var age=r.time-m.born
            if age>=MINE_ARM and m.p.distance_squared_to(me)<MINE_REACH*MINE_REACH:
                g.damage(26.,m.p,m.p.direction_to(me))
                g.effect(m.p,"burst")
                g.effect(m.p,"spout")
                g.powder.at(g,"boom",m.p,-4.,1.2)
            elif age<MINE_LIFE:continue
            r.mines_laid.remove_at(i)
    if r.has("shafts"):
        for i in range(r.shafts.size()-1,-1,-1):
            var s=r.shafts[i]
            if s.held>0.:
                if r.time>s.held:r.shafts.remove_at(i)
                continue
            var was=s.far
            s.far=(r.time-s.born)*SHAFT
            var local=(me-s.from).rotated(-s.dir)
            if absf(local.y)<LANE_HALF and local.x>was-.9 and local.x<minf(s.far,LANE)+.9:
                var open=not (g.buff("shield") or g.buff("dodge") or g.buff("hurt") or g.buff("aloft"))
                g.damage(22.,me,Vector2.from_angle(s.dir))
                if open:
                    s.held=r.time+1.5
                    g.grant("slow",1.5)
                    g.effect(me,"heal","Bị móc!")
                    g.powder.at(g,"snap",me,2.)
                    continue
                s.far=LANE+1.
            if s.far>LANE:
                g.effect(s.from+Vector2.from_angle(s.dir)*LANE,"splash")
                r.shafts.remove_at(i)
    for i in range(r.zones.size()-1,-1,-1):
        if not r.zones[i].has("owner"):continue
        var here=false
        for e in g.enemies:
            if e.id==r.zones[i].owner and e.hp>0 and e.ice<=0.:here=true
        if not here:r.zones.remove_at(i)

# --- what is seen -------------------------------------------------------------------
# Marks on the water. Called by fury/feel.gd while it lays all the others.
func marks(g,feel):
    var r=g.r
    for m in r.get("mines_laid",[]):
        if m.p.distance_squared_to(g.player.p)>700.:continue
        var age=r.time-m.born
        var t=clampf(age/MINE_ARM,0.,1.)
        if t>=1.:t=.62+.16*sin(g.clock*5.+m.born)
        feel.put(m.p,Vector2.RIGHT,Vector2.ONE*MINE_REACH*2.1,Color(0.,t,0.,minf(1.,age*6.)*smoothstep(0.,.8,MINE_LIFE-age)),feel.RED)
    for e in g.enemies:
        if e.get("aim_until",0.)<=r.time or e.hp<=0:continue
        var t=1.-(e.aim_until-r.time)/AIM
        var axis=Vector2.from_angle(e.lane_dir)
        feel.put(e.lane_from+axis*LANE*.5,axis,Vector2(LANE,LANE_HALF*2.1),Color(2.,t,LANE*.45,minf(1.,t*5.)),feel.RED)

func draw(g):
    if g.mode not in ["play","pause"] or not g.r.has("fury"):return
    var r=g.r
    for m in r.get("mines_laid",[]):
        if m.p.distance_squared_to(g.player.p)>600.:continue
        var age=r.time-m.born
        var deep=-.9*(1.-smoothstep(0.,.5,age))-1.1*smoothstep(MINE_LIFE-.8,MINE_LIFE,age)
        g.visual_extra(m.key,"foe_mine",m.p,.86,.20+.09*sin(g.clock*2.9+m.born)+deep,g.clock*.5+m.born)
        g.extras[m.key].rotation.x=.22*sin(g.clock*2.1+m.born)
    for s in r.get("shafts",[]):
        var axis=Vector2.from_angle(s.dir)
        var head=g.player.p if s.held>0. else s.from+axis*minf(s.far,LANE)
        var tail=s.from
        for e in g.enemies:
            if e.id==s.id:tail=e.p+Vector2.from_angle(e.dir)*e.size*2.4
        var way=head-tail
        if way.length()<.5:continue
        g.visual_extra(s.key,"foe_harpoon",head,.62,.95,s.dir if s.held<=0. else way.angle())
        var line=s.key+"r"
        g.visual_extra(line,"foe_rope",tail,1.,.98,way.angle())
        g.extras[line].scale=Vector3(way.length(),.085,.085)
    for z in r.zones:
        if not z.has("shell") or not z.has("born"):continue
        var u=clampf(inverse_lerp(z.born,z.end,r.time),0.,1.)
        if u<=0. or u>=1.:continue
        g.visual_extra(z.shell,"foe_shell",z.from.lerp(z.p,u),.95,1.1*(1.-u)+11.*u*(1.-u),g.clock*3.)
        g.extras[z.shell].rotation.x=g.clock*6.

# --- the ray ------------------------------------------------------------------------
static func rig(g,head):
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://rigged.gdshader")
    mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    mat.set_shader_parameter("seam",Vector3(1.,.85,.3))
    mat.set_shader_parameter("aura",Vector3(.30,.62,.95))
    head.mesh=g.models.make_mesh("titan_ray")
    head.material_override=mat
    head.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    head.extra_cull_margin=4.
    return {"node":head,"ray":true,"mat":mat,"beat":0.,"lift":0.,"glow":0.,"age":0.,"yaw":head.rotation.y,"bank":0.,"big":false,"stage":0}

# One long stroke of the wings, the tail a step behind. She raises both wings while she gathers her charge.
static func swim(g,boat,body,dt,light,frozen):
    var now=g.r.time
    var node=body.node
    var load=clampf(1.-(boat.spark_at-now)/CHARGE,0.,1.) if boat.has("spark_at") else 0.
    var kick=clampf(1.-(now-(boat.get("spent",-9.)-2.4))/.5,0.,1.)
    if frozen:dt=0.
    body.beat+=dt*(3.1+.55*boat.v.length())*(1.-.75*load)
    body.lift=lerpf(body.lift,smoothstep(0.,.7,load)-.9*kick,1.-exp(-dt*9.))
    body.glow=maxf(load,kick)
    body.bank=lerpf(body.bank,clampf(boat.get("yaw",0.)*.30,-.42,.42),1.-exp(-dt*5.))
    body.yaw=-boat.dir
    node.rotation=Vector3(body.bank,body.yaw,.05*sin(body.beat*.5))
    node.position.y+=boat.size*(.42+.10*sin(body.beat-.8)+.25*body.lift)
    paint(g,body,light,0.,minf(boat.flash,.16) if g.d.flashes else 0.,.45 if frozen else 0.)
    if load>.1 and now>=boat.get("arc_at",0.):
        boat.arc_at=now+.27
        var way=Vector2.from_angle(body.beat*7.)
        g.r.links.append([boat.p+way*.5,boat.p+way*(1.2+1.9*load),now+.12])
    if dt>0. and g.clock>=body.get("foam",0.):
        body.foam=g.clock+.16
        for side in [-1.,1.]:g.surface.stamp(boat.p+Vector2(-.2,side*1.5).rotated(boat.dir)*boat.size,Vector2.from_angle(boat.dir),2.2*boat.size,1.5*boat.size,4.,.40)

static func paint(g,body,light,dying,pain,ice):
    var mat=body.mat
    mat.set_shader_parameter("flap",Vector4(.62*(1.-dying),body.beat,body.lift*1.1-1.5*dying,1.))
    mat.set_shader_parameter("clock",g.clock)
    mat.set_shader_parameter("night",g.tides.night)
    mat.set_shader_parameter("bolt",light)
    mat.set_shader_parameter("charge",body.glow*1.6)
    mat.set_shader_parameter("flash",pain*3.)
    mat.set_shader_parameter("frost",ice)
    mat.set_shader_parameter("fadeout",dying)
