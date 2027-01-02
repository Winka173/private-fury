extends RefCounted
# The sixteen kings of the sea. One question at a time: every attack draws its shape on
# the water first, strikes once, and the big ones leave the king open for a moment.
# Station 0 is the stern or tail, 1 the middle, 2 the bow or head. A wrecked station
# takes its attacks out of the script. Losing a station, or a third of the hull, also
# opens the next act. Nothing here is saved: a voyage always starts from port.
const RED=Color("ff4a2e")
const SCRIPT_OF=[
    [[["broadside",1],["charge",2],["kegs",0]],[["cross_fire",1],["charge",2],["kegs",0]],[["keg_ring",-1],["charge",2],["cross_fire",1],["kegs",0]]],
    [[["charge",2],["fins",1],["lash",0]],[["double_charge",2],["fins",1],["lash",0]],[["breach",-1],["double_charge",2],["fins",1],["lash",0]]],
    [[["grasp",0],["ink",1],["whirl",2]],[["grasp",0],["whirl",2],["ink",1]],[["arms",-1],["whirl",2],["grasp",0],["ink",1]]],
    [[["breath",2],["spikes",1],["lash",0]],[["breath",2],["ice_charge",2],["spikes",1],["lash",0]],[["hail",-1],["breath",2],["ice_charge",2],["spikes",1],["lash",0]]],
    [[["wings",0],["fire_ring",1],["swoop",2]],[["wings",0],["fire_rings",1],["swoop",2]],[["embers",-1],["swoop",2],["fire_rings",1],["wings",0]]],
    [[["souls",0],["vanish",1],["charge",2]],[["vanish",1],["phantoms",2],["souls",0]],[["phantoms",-1],["vanish",1],["souls",0],["charge",2]]],
    [[["tidal",0],["trident",2],["pillars",1]],[["tidal",0],["pillars",1],["trident",2]],[["twin_tides",-1],["trident",2],["pillars",1],["tidal",0]]],
    [[["coils",0],["devour",2],["pulse",1]],[["devour",2],["pulse",1],["coils",0]],[["abyss",-1],["coils",0],["devour",2],["pulse",1]]],
    [[["shell_spin",1],["lunge",2],["boulders",0]],[["shell_spin",1],["boulders",0],["lunge",2]],[["landslide",-1],["lunge",2],["boulders",0],["shell_spin",1]]],
    [[["stings",0],["brood",1]],[["stings",0],["brood",1]],[["bloom",-1],["stings",0],["brood",1]]],
    # The two of the Sky Sea: skysea.gd. The Star Eater has a fourth act.
    [[["pincers",2],["darts",0],["charge",2]],[["weave",1],["pincers",2],["darts",0],["charge",2]],[["crown",-1],["weave",1],["double_charge",2],["pincers",2],["darts",0]]],
    [[["claws",2],["hunt",1],["tide",0]],[["swallow",2],["pyre",0],["claws",2],["deep",1]],[["landslide",-1],["gaze",1],["claws",2],["parade",0],["swallow",2]],[["ten",-1],["gaze",1],["parade",0],["swallow",2]]],
    # The two of the Sea in a Bottle: bottle.gd. The Collector has a fourth act.
    [[["rows",1],["charge",2],["threads",0]],[["rows",1],["pirouette",0],["charge",2],["threads",0]],[["squadron",-1],["threads",0],["double_charge",2],["rows",1],["pirouette",0]]],
    [[["pinch",2],["press",1],["scorch",0]],[["clutter",0],["pinch",2],["pins",1],["scorch",0],["press",1]],[["shake",-1],["sweep",1],["pins",0],["scorch",2],["clutter",0],["pinch",1]],[["clap",-1],["shake",0],["clutter",1],["sweep",2],["pins",0]]],
    # The two of the Living Chart: chart.gd. The Chartmaker has a fourth act.
    [[["sketches",1],["charge",2],["spouts",0]],[["spouts",0],["fold",1],["charge",2],["loops",0]],[["fold",-1],["sketches",1],["double_charge",2],["loops",0],["spouts",1]]],
    [[["measure",1],["stab",2],["compass",0]],[["redraw",1],["hem",0],["rubout",2],["stab",1],["measure",0]],[["stamp",-1],["compass",0],["redraw",1],["rubout",2],["hem",0],["measure",1]],[["stamp",-1],["stab",0],["redraw",1],["measure",2],["rubout",0]]]]
# Said once per voyage, the first time the shape appears. Everything else is drawn.
const HINT={"broadside":"Ra khỏi rẻ quạt","charge":"Né sang bên","breach":"Đừng đứng yên","grasp":"Thoát qua khe hở","whirl":"Lái ra xa miệng xoáy",
    "ice_charge":"Dụ nó đâm vào băng","fire_ring":"Lọt qua khe lửa","vanish":"Chạm đèn để lộ mặt nó","tidal":"Lái vào khe sóng","twin_tides":"Lái vào khe sóng","devour":"Thoát khỏi miệng vực",
    "coils":"Luồn giữa các vòng","pulse":"Lọt qua khe hở","trident":"Đứng giữa hai tia","wings":"Giữ giữa hai vệt lửa","keg_ring":"Thoát qua khe hở",
    "shell_spin":"Lọt qua khe hở","lunge":"Né sang bên","boulders":"Rời khỏi bóng đá rơi","stings":"Đứng giữa các tua","brood":"Tránh xa sứa con","bloom":"Lọt qua khe hở",
    "pincers":"Đứng giữa hai càng, rồi rời ra","darts":"Đừng đứng yên","weave":"Đứng giữa các đường sao","crown":"Lọt qua khe hở",
    "claws":"Đứng giữa các vệt vuốt","hunt":"Tránh đường bóng ma chạy","tide":"Lái vào khe sóng","pyre":"Giữ giữa hai vệt lửa","deep":"Luồn giữa các vòng","swallow":"Lái ra xa cái miệng","gaze":"Chạy theo chiều quét",
    "parade":"Các vị vua cũ đi qua  ·  Né từng bóng","ten":"Mười mảnh sao rơi  ·  Đừng đứng yên","landslide":"Thoát qua khe hở",
    "rows":"Đứng giữa hai hàng đạn","threads":"Đứng giữa các sợi chỉ","pirouette":"Lọt qua khe hở","squadron":"Luồn giữa các tàu tí hon",
    "pinch":"Đừng đứng yên","press":"Rời khỏi bóng bàn tay","scorch":"Chạy khỏi đốm nắng","clutter":"Tránh đồ rơi xuống","pins":"Thoát qua khe hở","shake":"Quay mũi vào từng con sóng","sweep":"Luồn giữa hai bàn tay","clap":"Chạy lên hoặc chạy xuống",
    "sketches":"Luồn giữa các bức phác thảo","spouts":"Tránh vòng đỏ  ·  Vũng mực níu tàu","loops":"Thoát qua khe hở","fold":"Rời khỏi nếp gấp",
    "measure":"Tránh đường cây thước rơi","stab":"Đừng đứng yên","compass":"Vào sát tâm, hoặc ra hẳn ngoài vòng","redraw":"Đạn đổi hướng theo nét vẽ","hem":"Thoát qua khe hở","rubout":"Rời khỏi dải nét đứt","stamp":"Rời khỏi bóng con dấu"}
const OPENING="Trùm sơ hở  ·  Bắn mạnh"
const REST=[1.35,1.05,.8,.8]
const FALL=3.3
const SkySea=preload("res://fury/skysea.gd")
const Bottle=preload("res://fury/bottle.gd")
const Chart=preload("res://fury/chart.gd")
var sky=SkySea.new()
var jar=Bottle.new()
var map=Chart.new()
# Where the questions are kept. The files of later seas go to the end.
var courts=[self,sky,jar,map]
var swell=preload("res://fury/swell.gd").new()
var body={}
var stands={}

func water(g):
    if not g.r.has("sea"):g.r.sea={"lanes":[],"walls":[],"rings":[],"fields":[]}
    return g.r.sea

# ---- shapes on the water

func lane(g,p,angle,span,half,delay,power,more={}):
    var s={"p":p,"dir":angle,"span":span,"half":half,"born":g.r.time,"end":g.r.time+delay,"hit":power}
    s.merge(more)
    water(g).lanes.append(s)
    return s

func fan(g,p,angle,reach,wide,delay,power,more={}):
    var s=lane(g,p,angle,reach,0.,delay,power,more)
    s.wide=wide
    return s

# A wall of water that crosses the fight. It has one gap.
func wall(g,p,angle,half,gap,open,speed,delay,power):
    var s={"p":p,"dir":angle,"half":half,"gap":gap,"open":open,"speed":speed,"born":g.r.time,"go":g.r.time+delay,"until":g.r.time+delay+22./speed,"hit":power}
    water(g).walls.append(s)
    return s

# A ring that runs outward. Its two gaps face each other.
func ring(g,p,angle,open,speed,delay,power,tone=RED):
    var s={"p":p,"dir":angle,"open":open,"speed":speed,"born":g.r.time,"go":g.r.time+delay,"until":g.r.time+delay+15./speed,"hit":power,"tone":tone}
    water(g).rings.append(s)
    return s

func field(g,p,radius,kind,life,power=0.):
    var list=water(g).fields
    if list.size()>26:list.pop_front()
    var s={"p":p,"radius":radius,"kind":kind,"born":g.r.time,"until":g.r.time+life,"hit":power,"seed":randf()*TAU}
    list.append(s)
    return s

func inside(s,p):
    var q=(p-s.p).rotated(-s.dir)
    if s.has("wide"):return q.length()<s.span and absf(q.angle())<s.wide
    return q.x>0. and q.x<s.span and absf(q.y)<s.half

func reach_of(s,t):return .8+maxf(0.,t-s.go)*s.speed
# How much further a beast's body reaches than the size its attacks were first cut for.
func girth(e):return 2.1*(e.size-1.08) if e.model.begins_with("beast") else 0.
func wall_at(s,t):return s.p+Vector2.from_angle(s.dir)*maxf(0.,t-s.go)*s.speed

func sea_tick(g,dt):
    var r=g.r
    sky.tick(g,dt)
    jar.tick(g,dt)
    map.tick(g,dt)
    for z in r.zones:
        # Young jellies drift until they swell. A star or a boulder throws up the sea where it lands.
        if z.has("drift") and r.time<z.lock:z.p+=z.drift*dt
        if z.end-r.time<.06 and not z.has("lit") and (z.has("star") or z.has("rock") or z.has("young") or z.has("dart")):
            z.lit=true
            g.signal_wave(z.p,z.radius*1.5,"ffe08a" if z.has("star") or z.has("dart") else ("ff9fc0" if z.has("young") else "d8f4ff"))
            if z.has("star") or z.has("dart"):
                g.effect(z.p,"burst")
                g.effects[-1].merge({"look":"starfall","tone":z.get("tone",Color("ffe08a"))})
            g.feel.shake=maxf(g.feel.shake,.16)
    if not r.has("sea"):return
    var sea=r.sea
    var p=g.player.p
    for s in sea.lanes.duplicate():
        if s.end>r.time:continue
        if not s.has("struck"):
            s.struck=true
            strike(g,s)
        if r.time>s.end+.45:sea.lanes.erase(s)
    for s in sea.walls.duplicate():
        if r.time>s.until:
            sea.walls.erase(s)
            continue
        if r.time<s.go or s.has("done"):continue
        var q=(p-wall_at(s,r.time)).rotated(-s.dir)
        if absf(q.x)<.55+s.speed*dt*.5 and absf(q.y)<s.half and absf(q.y-s.gap)>s.open:
            s.done=true
            g.damage(s.hit)
            g.effect(p,"splash")
            g.player.v+=Vector2.from_angle(s.dir)*4.
    for s in sea.rings.duplicate():
        if r.time>s.until:
            sea.rings.erase(s)
            continue
        if r.time<s.go or s.has("done"):continue
        var q=p-s.p
        if absf(q.length()-reach_of(s,r.time))>.5+s.speed*dt*.5:continue
        # Only the moment the ring crosses the ship counts.
        s.done=true
        if in_gap(s,q.angle()):continue
        g.damage(s.hit)
        g.effect(p,"splash")
    var drag=false
    for s in sea.fields.duplicate():
        if r.time>s.until:
            sea.fields.erase(s)
            continue
        var gap=p-s.p
        if s.kind=="whirl":
            if gap.length()<s.radius and not g.buff("aloft"):
                var pull=smoothstep(s.born,s.born+.8,r.time)*s.hit*(1.-.35*gap.length()/s.radius)
                g.player.p=g.navigate(g.player,p-gap.normalized().rotated(-.42)*minf(pull*dt,gap.length()))
            continue
        if gap.length()>s.radius:continue
        match s.kind:
            "fire":
                if r.time>=s.get("tick",s.born+.35):
                    s.tick=r.time+1.
                    g.damage(s.hit)
            "ink":drag=true
            "floe":
                sea.fields.erase(s)
                shatter(g,s.p)
                g.player.v*=.45
    if drag:g.grant("slow",.15)

func in_gap(s,angle):
    return absf(angle_difference(s.dir,angle))<s.open or absf(angle_difference(s.dir+PI,angle))<s.open

func strike(g,s):
    var axis=Vector2.from_angle(s.dir)
    if s.hit>0. and inside(s,g.player.p):
        g.damage(s.hit)
        if s.get("ice",false):g.grant("slow",1.6)
    var steps=maxi(2,int(s.span/3.2))
    for i in steps:
        var at=s.p+axis*(i+.7)*s.span/steps
        if s.has("wide"):at=s.p+axis.rotated(s.wide*.62*(i%3-1))*(i+1.)*s.span/steps
        if at.distance_squared_to(g.player.p)>500.:continue
        match s.get("after",""):
            "fire":
                g.effect(at,"burst")
                g.effects[-1].merge({"look":"sweep","wait":.05*i})
                field(g,at,1.35,"fire",s.get("burn",3.6),9.)
            "bolt":g.effect(at,"splash")
            "ink","body":pass   # body: what runs the lane is seen itself, no spouts on top
            "ice":
                g.effect(at,"spout")
                g.effects[-1].merge({"look":"ice","much":1.05})
                if i%2:field(g,at,.95,"floe",11.)
                else:g.rime.spikes["breath%d_%d"%[int(at.x*50.),int(at.y*50.)]]={"p":at,"s":.95,"v":i&3,"end":g.r.time,"n":i}
            _:
                g.effect(at,"spout")
                g.effects[-1].merge({"axis":axis,"steep":1.4,"caliber":1.2})
    if s.get("after","")=="bolt":
        g.r.links.append([s.p,s.p+axis*s.span,g.r.time+.34])
        g.strike=maxf(g.strike,.3)
    g.feel.shake=maxf(g.feel.shake,.2)

func shatter(g,p):
    g.effect(p,"splash")
    g.powder.emit(g,"snap",p,-9.,1.4)
    for j in 4:g.surface.stamp(p+Vector2.from_angle(j*1.6)*.6,Vector2.from_angle(j*1.6),1.5,1.1,2.,.8)

# ---- the king himself

func later(e,at,what):e.king.todo.append([at,what])

func enter(g,e):
    e.king={"act":1,"step":0,"next":g.r.time+(2.6 if g.r.kind!="demo" else 1.6),"todo":[],"since":0}
    e.sunk=0.

func act_of(e):
    if e.get("last",false):return 4
    if not e.has("parts"):return clampi(e.stage+1,1,3)
    var broken=e.parts.count(0.)
    var share=float(e.hp)/e.max
    return clampi(maxi(broken+1,1+int(share<.67)+int(share<.34)),1,3)

func alive(g,e,station):return station<0 or g.station_active(e,station)

# Runs before ordinary steering. Returns false while the king moves by himself.
func tick(g,e,dt):
    var r=g.r
    if not e.has("king"):enter(g,e)
    jar.posture(g,e,dt)
    map.posture(g,e,dt)
    var k=e.king
    if e.get("act_until",INF)<=r.time:
        # Emptied, not erased: the picture of a ship keeps whatever it was last told.
        e.act={}
        e.erase("act_until")
    # The guns of the old kings stay cold: only the script fires.
    e.uncork=0
    e.reload=maxf(.2,k.next-r.time)
    if e.get("egg",false) and not e.get("reborn",false):
        k.todo.clear()
        k.erase("move")
        e.sunk=0.
        return true
    for job in k.todo.duplicate():
        if r.time<job[0]:continue
        k.todo.erase(job)
        job[1].call()
    if e.ice>0. or g.buff("freeze"):
        k.next+=dt
        return true
    var act=act_of(e)
    if act>k.act:turn_act(g,e,act)
    if k.has("move"):
        move(g,e,dt)
        return false
    if k.has("charge_at") and not e.has("shock_at") and r.time>k.charge_at+.1 and e.rush<=0.:after_charge(g,e)
    ice_check(g,e)
    # A king held up behind an island, or left astern, finds another way round.
    k.far=k.get("far",0.)+dt if e.p.distance_to(g.player.p)>14. else 0.
    if k.far>1.5 and e.rush<=0. and not e.has("shock_at"):
        k.far=0.
        e.p=g.approach_point(g.player.p+Vector2(12. if e.p.x>g.player.p.x else -12.,-3.),1.)
        e.approaching=not e.model.begins_with("beast")
        e.dir=e.p.direction_to(g.player.p).angle()
        e.v=Vector2.from_angle(e.dir)*5.
        if e.model.begins_with("beast"):
            e.surfaced_at=g.r.time
            g.effect(e.p,"splash")
    # Without his lamp the ghost cannot hide any more.
    if r.zone==5 and act_of(e)>=2:g.grant("light",.3)
    var dir=e.p.direction_to(g.player.p)
    if r.time>=k.next and e.rush<=0. and not e.has("shock_at") and e.p.distance_to(g.player.p)<16. and not e.get("approaching",false):attack(g,e,dir)
    return true

func turn_act(g,e,act):
    var k=e.king
    k.act=act
    k.step=0
    e.phase_at=g.r.time
    g.grant("boss_guard"+str(e.id),.9)
    k.next=maxf(k.next,g.r.time+1.5)
    g.signal_wave(e.p,7.,"ffb08a")
    g.battery.wave(g,e.p,2.)
    g.powder.emit(g,"horn",e.p,-7.,.62,.5)
    g.feel.shake=maxf(g.feel.shake,.5)
    if g.r.zone==0 and act==2:
        for side in [-1.,1.]:g.deploy(0,g.player.p+Vector2.from_angle(g.player.dir+side*1.2)*12.)
        g.say("Vua Hải Tặc gọi đồng bọn")
    elif g.r.zone==2 and act==3:
        var guard=g.deploy(9,g.offshore(7.))
        guard.guardian47=e.id
    elif int(e.get("zone",g.r.zone))==11:sky.act(g,e,act)
    elif int(e.get("zone",g.r.zone)) in [12,13]:jar.act(g,e,act)
    elif int(e.get("zone",g.r.zone)) in [14,15]:map.act(g,e,act)
    else:g.say("Trùm nổi giận")

func script_for(g,e):
    var plan=SCRIPT_OF[int(e.get("zone",g.r.zone))][e.king.act-1]
    return plan.filter(func(a):return alive(g,e,a[1]))

func attack(g,e,dir):
    var k=e.king
    var plan=script_for(g,e)
    # A king stripped of everything still throws what he has left.
    var name_of="volley" if plan.is_empty() else plan[k.step%plan.size()][0]
    k.step+=1
    e.cast47=g.r.time
    var great=not plan.is_empty() and plan[(k.step-1)%plan.size()][1]<0
    perform(g,e,name_of,dir)
    # The great move of the last act costs him his breath.
    if great and not k.has("move"):later(e,k.next-REST[2]*.7,func():open(g,e,2.4))

func perform(g,e,name_of,dir):
    var k=e.king
    k.name=name_of
    k.seen=k.get("seen",{})
    k.seen[name_of]=k.seen.get(name_of,0)+1
    if HINT.has(name_of) and not g.r.get("hints",[]).has(name_of):
        g.r.hints=g.r.get("hints",[])+[name_of]
        g.say(HINT[name_of])
    g.powder.emit(g,"horn",e.p,-14.,1.15,.8)
    var span=courts.filter(func(c):return c.has_method(name_of))[0].call(name_of,g,e,dir)
    k.next=g.r.time+span+REST[k.act-1]*(1.25 if g.r.zone==0 and g.r.kind=="story" else 1.)

# Late seas ask faster, but never below what a slow hull can answer.
# A ship that is closing bow on gets longer: she has to turn before she can leave.
func pace(g,e):
    var closing=clampf(g.player.v.dot(g.player.p.direction_to(e.p))/6.,0.,1.)
    return lerpf(1.10,.96,minf(1.,g.r.zone/7.))*(.95 if e.king.act==3 else 1.)+.34*closing

func open(g,e,seconds):
    e.open_until=g.r.time+seconds
    e.drag_until=maxf(e.get("drag_until",0.),g.r.time+seconds)
    e.king.next=maxf(e.king.next,g.r.time+seconds+.25)
    if g.r.get("openings",0)<2:g.say(OPENING)
    g.r.openings=g.r.get("openings",0)+1

func ahead(g,seconds):return g.player.p+g.player.v*seconds
func cast_at(g,e,at):later(e,at,func():e.cast47=g.r.time)

# ---- Vua Hải Tặc: guns, bow, powder

func broadside(g,e,dir):
    var t=1.25*pace(g,e)
    volley_at(g,e,e.p.direction_to(ahead(g,.5)).angle(),t)
    return t+.5

func cross_fire(g,e,dir):
    var t=1.2*pace(g,e)
    var angle=e.p.direction_to(ahead(g,.3)).angle()
    volley_at(g,e,angle,t)
    later(e,g.r.time+t+.45,func():
        if alive(g,e,1):volley_at(g,e,e.p.direction_to(ahead(g,.9)).angle(),t))
    return t*2.+.9

func volley_at(g,e,angle,t):
    e.aim_for=t
    e.aim_at=g.r.time+t
    e.aim_dir=angle
    e.aim_wide=.44
    later(e,g.r.time+t,func():
        if not alive(g,e,1):return
        # A bigger ship speaks with more guns across the same fan.
        var guns=9 if e.size>1.2 else 7
        for i in guns:g.fire(e.p,Vector2.from_angle(angle+(i-(guns-1)*.5)*.78/(guns-1)),false,22,-1,7.)
        g.feel.shake=maxf(g.feel.shake,.25))

func charge(g,e,_dir):
    begin_charge(g,e,1.2*pace(g,e),1.2)
    e.king.left=0
    return 3.4

func double_charge(g,e,_dir):
    begin_charge(g,e,1.15*pace(g,e),1.05)
    e.king.left=1 if e.king.act==2 else 2
    return 3.4

func begin_charge(g,e,warn,run):
    e.shock_for=warn
    e.shock_at=g.r.time+warn
    e.rush_for=run
    e.strike_dir=e.p.direction_to(ahead(g,.45)).angle()
    e.king.charge_at=g.r.time+warn
    g.powder.emit(g,"horn",e.p,-10.,.9,.4)

# A charge that hits nothing leaves the king wallowing.
func after_charge(g,e):
    var k=e.king
    var struck=e.get("hull_at",-9.)>k.charge_at
    k.erase("charge_at")
    if k.get("left",0)>0 and alive(g,e,2) and not struck:
        k.left-=1
        begin_charge(g,e,.98*pace(g,e),1.05)
        k.next=g.r.time+3.
        return
    if not struck:open(g,e,2.6)

func kegs(g,e,_dir):
    var course=Vector2.from_angle(g.player.dir)
    for i in 4:
        g.danger(ahead(g,.35)+course*(i*2.5-1.5)+course.orthogonal()*(1.1 if i%2 else -1.1),1.8,(1.5+.24*i)*pace(g,e),24)
        g.r.zones[-1].keg=true
    return 2.5

func keg_ring(g,e,_dir):
    circle(g,ahead(g,.5),4.4,8,1.75,1.9,.0,24,{"keg":true})
    g.danger(ahead(g,.5),2.7,3.,28)
    g.r.zones[-1].keg=true
    return 3.2

# A ring of strikes with two neighbours missing: the way out.
func circle(g,at,radius,count,size,delay,step,power,more):
    var first=g.rng.randf()*TAU
    var way=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
    # The gap opens ahead or to one side, never dead astern.
    first=way+g.rng.randf_range(-1.3,1.3)+TAU/count
    for i in count-2:
        var angle=first+(i+.5)*TAU/count
        g.danger(at+Vector2.from_angle(angle)*radius,size,delay+step*i,power)
        g.r.zones[-1].merge(more)
        if more.has("arm47"):g.r.zones[-1].angle47=angle+PI
    e_gap(g,at,first-TAU/count,radius)

func e_gap(g,at,angle,radius):
    g.r.way_out={"p":at,"dir":angle,"span":radius+3.,"until":g.r.time+1.9,"born":g.r.time}

func volley(g,e,dir):
    e.aim_for=1.2*pace(g,e)
    e.aim_at=g.r.time+e.aim_for
    e.aim_dir=dir.angle()
    e.aim_wide=.2
    later(e,e.aim_at,func():
        for i in [-1,0,1]:g.fire(e.p,Vector2.from_angle(dir.angle()+i*.13),false,18,-1,6.))
    return 1.8

# ---- Cá Mập Khổng Lồ: speed, fins, the deep

func fins(g,e,dir):
    var t=1.45*pace(g,e)
    var at=ahead(g,.7)
    for i in (2 if e.king.act<3 else 3):
        var angle=dir.angle()+[.62,-.62,PI*.5][i]
        lane(g,at-Vector2.from_angle(angle)*11.,angle,22.,1.15,t+.34*i,24,{"fin":true,"after":"body"})
    return t+.9

func lash(g,e,_dir):
    var t=1.25*pace(g,e)
    if e.p.distance_to(g.player.p)<7.5+girth(e):
        g.danger(e.p,5.4+girth(e),t,26,g.r.zone==3)
        later(e,g.r.time+t,func():
            if e.king.act>1:ring(g,e.p,g.player.dir,.62,5.,.05,18,Color("7fe6ff")))
        return t+1.6
    ring(g,e.p,e.p.direction_to(ahead(g,1.2)).angle()+.75,.62,5.2,t,22,Color("7fe6ff"))
    return t+1.7

# Down, a shadow under the keel, then straight up.
func breach(g,e,_dir):
    submerge(g,e,1.,3.2+girth(e))
    return 5.4

func submerge(g,e,side,radius):
    var warn=.98*pace(g,e)
    g.danger(g.player.p,radius,1.7+warn,34)
    var z=g.r.zones[-1]
    z.lock=g.r.time+1.7
    z.track=true
    z.big=true
    e.king.move={"kind":"under","zone":z,"side":side,"born":g.r.time,"up":g.r.time+1.7+warn}

func move(g,e,dt):
    var k=e.king
    var m=k.move
    var r=g.r
    if m.kind=="under":
        var z=m.zone
        if r.time<z.lock:z.p=z.p.move_toward(g.player.p+g.player.v*.25,dt*8.)
        e.sunk=m.side*smoothstep(0.,.55,r.time-m.born)*(1.-smoothstep(-.16,.12,r.time-m.up))
        e.v=(z.p-e.p)*2.
        if r.time>m.born+.5:e.p=e.p.lerp(z.p,1.-exp(-dt*4.))
        if r.time>m.up-1.:g.hulls.make_room(g,e,dt)
        if r.time>=m.up:
            e.p=g.constrain(z.p,1.6)
            e.sunk=0.
            e.cast47=r.time
            k.erase("move")
            g.battery.wave(g,e.p,3.)
            g.feel.shake=maxf(g.feel.shake,.6)
            g.effect(e.p,"splash")
            if m.side<0.:
                for j in 5:field(g,e.p+Vector2.from_angle(j*TAU/5.)*(2.6+girth(e)),1.35,"fire",4.,9.)
            # The upthrust throws a ship that stands on the spot clear of the body.
            var off=g.player.p-e.p
            if off.length()<3.4+girth(e):g.player.v+=off.normalized()*7.
            open(g,e,2.8)
    elif m.kind=="mist":
        var u=r.time-m.born
        e.sunk=0.
        e.fade=smoothstep(0.,.5,u)*(1.-smoothstep(m.span-.35,m.span,u))
        if u>.6 and not m.has("there"):
            m.there=true
            var course=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
            var flank=1. if g.rng.randf()<.5 else -1.
            e.p=g.constrain(g.player.p+Vector2.from_angle(course+flank*1.75)*9.4,1.6)
        if m.has("there"):
            e.dir=e.p.direction_to(g.player.p).angle()
            e.v=Vector2.from_angle(e.dir)*.5
            g.hulls.make_room(g,e,dt)
        if u<m.span:return
        e.fade=0.
        k.erase("move")
        g.effect(e.p,"splash")
        if g.buff("light"):
            open(g,e,3.4)
            g.say("Lộ mặt rồi  ·  Bắn mạnh")
        elif alive(g,e,2):
            begin_charge(g,e,1.3*pace(g,e),1.2)
            k.left=0
            k.next=r.time+3.6
        else:souls(g,e,e.p.direction_to(g.player.p))

# ---- Kraken: arms, ink, whirlpool

func grasp(g,e,_dir):
    circle(g,ahead(g,.45),4.4,8,1.72,1.75*pace(g,e),.05,24,{"arm47":true})
    if e.king.act>1:g.danger(ahead(g,.45),2.6,2.95*pace(g,e),26)
    cast_at(g,e,g.r.time+1.7)
    return 3.2 if e.king.act>1 else 2.4

func ink(g,e,_dir):
    var t=1.15*pace(g,e)
    var angle=e.p.direction_to(ahead(g,.5)).angle()
    fan(g,e.p,angle,11.+girth(e),.34,t,16,{"after":"ink"})
    later(e,g.r.time+t,func():
        for i in 3:field(g,e.p+Vector2.from_angle(angle+(i-1)*.3)*(6.+girth(e)+i%2*2.5),2.5,"ink",6.5)
        # The eye has to come up to aim.
        open(g,e,1.7))
    return t+.6

func whirl(g,e,_dir):
    var span=3.3
    var f=field(g,e.p,12.5,"whirl",span,2.1 if e.king.act<3 else 2.5)
    f.owner=e.id
    g.danger(e.p,4.7+girth(e),span,36)
    g.r.zones[-1].big=true
    e.drag_until=g.r.time+span
    hold_still(g,e,span)
    cast_at(g,e,g.r.time+span-.1)
    later(e,g.r.time+span,func():open(g,e,2.8))
    return span+.3

func hold_still(g,e,seconds):e.still_until=g.r.time+seconds

func arms(g,e,dir):
    var t=1.5*pace(g,e)
    var angle=dir.angle()+PI*.5
    var at=ahead(g,.5)
    for i in 3:
        var mid=at+dir*(i-1)*4.7
        lane(g,mid-Vector2.from_angle(angle)*9.,angle,18.,1.25,t+.5*i,24,{"arm":true})
    return t+1.7

# ---- Hải Long Băng: breath, spines, floes

func breath(g,e,_dir):
    # A tenth longer than it was: turning hard no longer lets a shell pass through the ship.
    var t=1.5*pace(g,e)
    var angle=e.p.direction_to(ahead(g,.45)).angle()
    fan(g,e.p,angle,13.+girth(e),.36,t,24,{"ice":true,"after":"ice"})
    if e.king.act==3:
        later(e,g.r.time+t+.1,func():fan(g,e.p,e.p.direction_to(ahead(g,.8)).angle(),13.+girth(e),.3,t,24,{"ice":true,"after":"ice"}))
        later(e,g.r.time+t*2.+.4,func():open(g,e,1.9))
        return t*2.+.6
    later(e,g.r.time+t+.4,func():open(g,e,1.9))
    return t+.6

func spikes(g,e,dir):
    for i in 6:
        g.danger(e.p+dir*(3.4+girth(e)+2.5*i),1.55,(1.05+.2*i)*pace(g,e),22,true)
        g.r.zones[-1].merge({"spike":true,"look":"ice"})
    return 2.6

func ice_charge(g,e,_dir):
    begin_charge(g,e,1.25*pace(g,e),1.35)
    e.king.left=0
    e.king.breaker=true
    # There is always at least one floe to hide behind.
    var near_one=water(g).fields.any(func(f):return f.kind=="floe" and f.p.distance_to(g.player.p)<8.)
    if not near_one:field(g,g.player.p+e.p.direction_to(g.player.p)*4.4+Vector2.from_angle(g.player.dir)*2.,1.1,"floe",9.)
    return 3.6

func ice_check(g,e):
    if e.rush<=0. or not e.king.has("breaker"):return
    for f in water(g).fields.duplicate():
        if f.kind!="floe" or f.p.distance_to(e.p)>e.size*2.3+f.radius:continue
        water(g).fields.erase(f)
        shatter(g,f.p)
        e.rush=0.
        e.v*=.2
        e.king.erase("breaker")
        e.king.erase("charge_at")
        g.feel.shake=maxf(g.feel.shake,.6)
        g.say("Đâm vào băng  ·  Trùm choáng")
        open(g,e,3.8)
        return

func hail(g,e,_dir):
    var t=1.45*pace(g,e)
    var base=g.rng.randf()*TAU
    g.danger(ahead(g,.4),1.9,t,24,true)
    g.r.zones[-1].merge({"spike":true,"look":"ice"})
    for i in 6:
        g.danger(ahead(g,.4)+Vector2.from_angle(base+i*TAU/6.)*4.9,1.75,t+.55+.12*i,24,true)
        g.r.zones[-1].merge({"spike":true,"look":"ice"})
    later(e,g.r.time+t+1.3,func():field(g,ahead(g,.6)+Vector2.from_angle(base)*5.,1.,"floe",10.))
    return t+1.5

# ---- Phượng Hoàng Lửa: burning lanes, rings, the dive

func wings(g,e,dir):
    var t=1.4*pace(g,e)
    var at=ahead(g,.35)
    var angle=dir.angle()
    for side in [-1.,1.]:
        lane(g,at-dir*9.+dir.orthogonal()*side*3.3,angle,20.,1.4,t,26,{"after":"fire","burn":3.6 if e.king.act==1 else .9})
    if e.king.act>1:
        # The safe middle burns a beat later.
        lane(g,at-dir*9.,angle,20.,1.3,t+2.1,26,{"after":""})
    return t+(2.5 if e.king.act>1 else .7)

func fire_ring(g,e,_dir):
    ring(g,e.p,e.p.direction_to(ahead(g,1.)).angle()+g.rng.randf_range(.5,.8)*(1. if g.rng.randf()<.5 else -1.),.52,4.5,1.15*pace(g,e),24).fire=true
    hold_still(g,e,1.2)
    return 2.6

func fire_rings(g,e,_dir):
    var base=e.p.direction_to(ahead(g,1.)).angle()+g.rng.randf_range(.4,.7)*(1. if g.rng.randf()<.5 else -1.)
    ring(g,e.p,base,.55,4.3,1.1*pace(g,e),24).fire=true
    ring(g,e.p,base+.55,.55,4.3,1.1*pace(g,e)+1.5,24).fire=true
    hold_still(g,e,2.7)
    return 4.4

func swoop(g,e,_dir):
    submerge(g,e,-1.,3.+girth(e))
    return 5.2

func embers(g,e,_dir):
    var t=1.4*pace(g,e)
    var course=Vector2.from_angle(g.player.dir)
    for i in 7:
        var at=ahead(g,.3)+course*(i*1.9-3.)+course.orthogonal()*[0.,3.4,-3.4,.6,-4.6,4.6,-.6][i]
        g.danger(at,1.5,t+.2*i,24)
        g.r.zones[-1].merge({"burn":true,"look":"crash"})
    return t+1.6

# ---- Chiến Hạm U Linh: fog, lamp, doubles

func souls(g,e,dir):
    var hole=dir.angle()+g.rng.randf_range(.35,.6)*(1. if g.rng.randf()<.5 else -1.)
    var t=1.4*pace(g,e)
    g.danger(e.p,3.2,t,18)
    later(e,g.r.time+t,func():
        for i in 16:
            var angle=i*TAU/16.
            if absf(angle_difference(angle,hole))>.6:g.fire(e.p,Vector2.from_angle(angle),false,18,1,5.2))
    return t+1.2

func vanish(g,e,_dir):
    var course=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
    var side=1. if g.rng.randf()<.5 else -1.
    g.r.beacon=g.constrain(g.player.p+Vector2.from_angle(course+side*.55)*7.,1.)
    g.r.timer.erase("light")
    e.king.move={"kind":"mist","born":g.r.time,"span":2.9}
    return 6.

func phantoms(g,e,dir):
    var t=1.4*pace(g,e)
    var at=ahead(g,.4)
    var angle=dir.angle()+.5
    var axis=Vector2.from_angle(angle)
    for side in [-1.,1.]:lane(g,at-axis*10.+axis.orthogonal()*side*3.2,angle,21.,1.25,t,24,{"ghost":true,"after":"body"})
    lane(g,at-axis*10.,angle,21.,1.25,t+1.2,24,{"ghost":true,"after":"body"})
    return t+1.6

# ---- Hải Thần: tide, columns, trident

func tidal(g,e,dir):
    tide_from(g,e.p,dir.angle(),1.85*pace(g,e))
    return 3.8

func tide_from(g,from,angle,delay):
    var axis=Vector2.from_angle(angle)
    var gone=(ahead(g,1.)-from).dot(axis.orthogonal())
    var side=1. if g.rng.randf()<.5 else -1.
    # The water draws back a little way off, whatever the distance.
    var start=g.player.p-axis*minf(9.,maxf(6.,g.player.p.distance_to(from)))
    var offset=(ahead(g,1.)-start).dot(axis.orthogonal())
    return wall(g,start,angle,13.,offset+side*3.4,2.3,6.,delay,30)

func twin_tides(g,e,dir):
    tide_from(g,e.p,dir.angle(),1.6*pace(g,e))
    later(e,g.r.time+2.9,func():tide_from(g,g.player.p-dir.rotated(1.3)*9.,dir.rotated(1.3).angle(),1.6*pace(g,e)))
    return 6.4

func pillars(g,e,_dir):
    var t=1.35*pace(g,e)
    var at=ahead(g,.45)
    var spin=g.player.dir
    for i in 5:
        g.danger(at+(Vector2.ZERO if i==4 else Vector2.from_angle(spin+i*PI*.5)*3.9),1.7,t,24)
        g.r.zones[-1].column=true
    if e.king.act>1:
        for i in 4:
            g.danger(at+Vector2.from_angle(spin+(i+.5)*PI*.5)*3.9,1.7,t+1.1,24)
            g.r.zones[-1].column=true
        return t+1.6
    return t+.7

func trident(g,e,_dir):
    var t=1.5*pace(g,e)
    var angle=e.p.direction_to(ahead(g,.4)).angle()
    for i in [-1,0,1]:lane(g,e.p,angle+i*.40,19.+girth(e),1.05,t,28,{"after":"bolt"})
    hold_still(g,e,t)
    cast_at(g,e,g.r.time+t-.05)
    # The points are stuck in the sea bed.
    later(e,g.r.time+t+.1,func():open(g,e,2.7))
    return t+.4

# ---- Leviathan: coils, the maw, the pulse of the abyss

func coils(g,e,dir):
    var t=1.45*pace(g,e)
    var angle=dir.angle()+PI*.5
    var at=ahead(g,.5)
    var side=1. if g.rng.randf()<.5 else -1.
    for i in (3 if e.king.act<3 else 4):
        lane(g,at+dir*side*(i-1)*4.6-Vector2.from_angle(angle)*10.,angle,20.,1.3,t+.52*i,26,{"coil":true})
    return t+2.

func devour(g,e,_dir):
    var span=3.
    var maw=g.player.p.move_toward(e.p,3.2)
    var f=field(g,maw,11.,"whirl",span,2.9 if e.king.act<3 else 3.2)
    f.owner=e.id
    g.danger(maw,4.5,span,40)
    g.r.zones[-1].big=true
    hold_still(g,e,span)
    cast_at(g,e,g.r.time+span-.1)
    later(e,g.r.time+span,func():open(g,e,3.))
    return span+.3

func pulse(g,e,_dir):
    var base=e.p.direction_to(ahead(g,1.)).angle()+g.rng.randf_range(.35,.65)*(1. if g.rng.randf()<.5 else -1.)
    ring(g,e.p,base,.55,4.6,1.15*pace(g,e),26,Color("c78bff"))
    if e.king.act>1:ring(g,e.p,base-.5,.55,4.6,1.15*pace(g,e)+1.55,26,Color("c78bff"))
    hold_still(g,e,2.4)
    return 3. if e.king.act<2 else 4.4

func abyss(g,e,dir):
    tide_from(g,e.p,dir.angle(),1.7*pace(g,e))
    later(e,g.r.time+3.2,func():coils(g,e,e.p.direction_to(g.player.p)))
    return 6.6

# ---- Rùa Đảo: the shell, the beak, the island it carries

# It tucks in and spins. The wave it throws off has two gaps.
func shell_spin(g,e,_dir):
    var t=1.3*pace(g,e)
    var base=e.p.direction_to(ahead(g,1.)).angle()+g.rng.randf_range(.35,.65)*(1. if g.rng.randf()<.5 else -1.)
    ring(g,e.p,base,.58,4.3,t,26,Color("8fe9d0"))
    if e.king.act>1:ring(g,e.p,base+.5,.58,4.3,t+1.6,26,Color("8fe9d0"))
    var span=t+(.5 if e.king.act<2 else 2.)
    hold_still(g,e,span)
    tuck(g,e,span)
    later(e,g.r.time+span+.3,func():open(g,e,2.2))
    return span+.9

func tuck(g,e,seconds):
    e.act={"coil":1.}
    e.act_until=g.r.time+seconds

func lunge(g,e,_dir):
    begin_charge(g,e,1.35*pace(g,e),.95)
    e.king.left=0
    cast_at(g,e,g.r.time+1.35*pace(g,e))
    return 3.2

func toss(g,e,at,size,delay):
    g.danger(at,size,delay,24)
    g.r.zones[-1].merge({"rock":true,"from":e.p,"fly":minf(1.25,delay*.8)})

func boulders(g,e,_dir):
    var t=1.5*pace(g,e)
    var course=Vector2.from_angle(g.player.v.angle() if g.player.v.length()>1. else g.player.dir)
    toss(g,e,ahead(g,.5),1.9,t)
    for i in (3 if e.king.act==1 else 5):
        toss(g,e,ahead(g,.6)+course*[3.6,-.6,-.6,4.2,7.2][i]+course.orthogonal()*[.9,4.,-4.,-3.4,2.2][i],1.7,t+.26*(i+1))
    cast_at(g,e,g.r.time+.35)
    return t+1.9

# The island shakes: rocks on every side but one, then the wave.
func landslide(g,e,_dir):
    var at=ahead(g,.5)
    circle(g,at,4.5,8,1.75,1.85*pace(g,e),.05,24,{"rock":true,"from":e.p,"fly":1.3})
    ring(g,e.p,g.r.way_out.dir,.66,4.3,3.1*pace(g,e),26,Color("8fe9d0"))
    hold_still(g,e,3.4)
    later(e,g.r.time+2.1,func():tuck(g,e,1.9))
    return 4.6

# ---- Sứa Chúa: arms that sweep, young that burst

func stings(g,e,_dir):
    var t=1.45*pace(g,e)
    # The first set leaves the ship between two arms. Each next set has turned a little further.
    var base=e.p.direction_to(ahead(g,.6)).angle()+PI/6.
    var turn=(1. if g.rng.randf()<.5 else -1.)*.42
    for k in (2 if e.king.act==1 else 3):
        for i in 6:lane(g,e.p,base+i*TAU/6.+turn*k,12.+girth(e),.8,t+1.05*k,22,{"sting":true,"after":"body"})
        cast_at(g,e,g.r.time+t+1.05*k-.05)
    var span=t+1.05*(1. if e.king.act==1 else 2.)
    hold_still(g,e,span)
    later(e,g.r.time+span+.1,func():open(g,e,2.1))
    return span+.5

func brood(g,e,_dir):
    var t=2.5*pace(g,e)
    var many=4 if e.king.act==1 else 6
    var spin=g.rng.randf()*TAU
    for i in many:
        var goal=ahead(g,.7)+Vector2.from_angle(spin+i*TAU/many)*(0. if i==0 else 4.4)
        var from=e.p+e.p.direction_to(goal).rotated((i-many*.5)*.35)*(2.2+girth(e))
        var end=t+.22*i
        g.danger(from,1.75,end,22)
        g.r.zones[-1].merge({"young":true,"drift":(goal-from)/maxf(.1,end-1.15),"lock":g.r.time+end-1.15})
    cast_at(g,e,g.r.time+.3)
    return t+1.

# She opens like a flower: a ring with two gaps, and the young come through behind it.
func bloom(g,e,dir):
    ring(g,e.p,e.p.direction_to(ahead(g,1.)).angle()+g.rng.randf_range(.3,.55)*(1. if g.rng.randf()<.5 else -1.),.60,4.4,1.4*pace(g,e),24,Color("ff9fc0"))
    hold_still(g,e,2.4)
    cast_at(g,e,g.r.time+1.4*pace(g,e))
    later(e,g.r.time+2.9,func():brood(g,e,dir))
    return 6.4

# ---- a death worth watching

func fall_time(foe):return {11:SkySea.FALL,13:Bottle.FALL,15:Chart.FALL}.get(int(foe.get("zone",-1)),FALL)

func begin_fall(g,foe):
    var r=g.r
    r.fall={"p":foe.p,"zone":int(foe.get("zone",r.zone)),"born":r.time,"until":r.time+fall_time(foe),"size":foe.size,"dir":foe.dir,"beat":0}
    if foe.has("king"):foe.king.todo.clear()
    foe.act={}
    r.zones.clear()
    r.hazards.clear()
    if r.has("sea"):
        for key in r.sea:r.sea[key].clear()
    r.extra_vortex=null
    r.erase("beacon")
    r.erase("way_out")
    r.erase("sheet")
    for shot in g.shots.duplicate():
        if not shot.good:g.shots.erase(shot)
    # His captains lose heart.
    for e in g.enemies:
        if e.id==foe.id or e.hp<=0:continue
        e.escape_course=g.player.p.direction_to(e.p)
        e.until=r.time+9.
        e.erase("aim_at")
        e.erase("shock_at")
        e.rush=0.
    if not g.test and not g.ui.calm():g.chain_slow=1.1
    # Beasts without a wreck of their own keep their body for the scene.
    if foe.model.begins_with("beast") and g.views.has(foe.id) and not g.views[foe.id].has("deep"):
        var view=g.views[foe.id]
        g.views.erase(foe.id)
        view.wake.queue_free()
        view.mirror.queue_free()
        drop_body()
        body={"node":view.node,"at":view.node.position,"yaw":view.node.rotation.y,"scale":view.node.scale}

func drop_body():
    if body.has("node") and is_instance_valid(body.node):body.node.queue_free()
    body={}

func fall_tick(g,_dt):
    var f=g.r.fall
    var t=g.r.time-f.born
    g.grant("shield",.5)
    var beats=[0.,.35,.7,1.05,1.35,1.75,2.3] if f.zone not in [11,13,15] else [0.,.5,1.,1.5,2.,3.3,4.]
    while f.beat<beats.size() and t>=beats[f.beat]:
        var last_one=f.beat==5
        var at=f.p+Vector2.from_angle(f.beat*2.4+f.dir)*(0. if last_one else 1.5)*f.size
        var own=g.Farewell.ruler(g,f,at,last_one)
        if last_one:
            g.battery.wave(g,f.p,5.)
            g.signal_wave(f.p,11.,["ffce7a","9be8ff","d79bff","c8f2ff","ff9a4a","a9ffd8","7ff0ff","c78bff","ffd98a","ff9fc0","9cc8ff","fff0c0","ffd98a","e9fff6","5f7ede","ffe0a0"][f.zone])
            g.feel.shake=maxf(g.feel.shake,.9)
            g.strike=maxf(g.strike,.35)
            for j in (0 if own else 6):
                var spoke=Vector2.from_angle(j*TAU/6.+.3)
                g.effect(f.p+spoke*3.,"splash")
                g.surface.stamp(f.p+spoke*2.6,spoke,5.,4.,3.,1.)
        if not own:g.effect(at,"wreck" if last_one and f.zone in [0,4,12] else ("burst" if f.zone in [0,4,5,12] and f.beat%2==0 else "splash"))
        f.beat+=1

# ---- pictures

func stand(g,key,model,p,s,h,angle=0.):
    g.visual_extra(key,model,p,s,h,angle)
    var node=g.extras[key]
    node.scale=s if s is Vector3 else Vector3.ONE*s
    return node

# Skin of the jellyfish for the loose things of this sea: it keeps its own light at night.
func living(g,kind):
    if not g.models.daylight.has(kind):g.models.daylight[kind]=g.abyss.Titan.skin(kind)
    return g.models.daylight[kind]

# The tide is a blue model. In the abyss it takes the colour of that sea.
func dyed(g,node,key,tone):
    if not g.models.daylight.has(key):
        g.models.daylight[key]=g.models.paint.duplicate()
        g.models.daylight[key].set_shader_parameter("dye",Vector3(tone.r,tone.g,tone.b))
    node.material_override=g.models.daylight[key]

func draw(g):
    var r=g.r
    if g.mode in ["home","result"] or not r.has("fury"):
        if g.mode=="home":drop_body()
        if not r.has("fall"):return
    if r.has("fall"):draw_fall(g)
    sky.draw(g)
    jar.draw(g)
    map.draw(g)
    g.rime.draw(g)
    for e in g.enemies:
        if not e.boss or not g.views.has(e.id):continue
        var node=g.views[e.id].node
        var sunk=e.get("sunk",0.)
        if sunk>0.:node.position.y-=sunk*4.4*e.size
        elif sunk<0.:
            node.position.y-=sunk*7.
            node.scale=Vector3.ONE*e.size*(1.-.2*sunk)
        elif not e.get("egg",false) and not g.views[e.id].has("deep"):node.scale=Vector3.ONE*e.size
        if e.get("open_until",0.)>r.time and e.ice<=0.:node.rotation.x+=.24*sin(g.clock*5.)
        if e.get("fade",0.)>0.:node.visible=e.fade<.5 or fposmod(g.clock*9.,1.)<.12
        smoke(g,e)
    water(g)
    var n=0
    for s in r.sea.fields:
        n+=1
        if s.p.distance_squared_to(g.player.p)>560.:continue
        if s.kind=="ink" and not s.has("spread"):
            s.spread=true
            g.artillery.pyre.shows.inkpool(s)
        if s.kind=="floe":g.rime.afloat(g,"floe%d"%n,"berg",int(s.seed*9.)%3,s.p,s.radius*.98,s.seed,r.time-s.born,s.until-r.time)
    n=0
    swell.rings(g)
    for s in r.sea.walls:
        # One body of water with one way through it: swell.gd. The gap is drawn where sea_tick lets a ship pass.
        var at=wall_at(s,r.time)
        var axis=Vector2.from_angle(s.dir)
        n+=1
        var rise=smoothstep(s.born,s.go,r.time)*smoothstep(0.,.6,s.until-r.time)
        swell.wave(g,"tide%d"%n,at,s.dir,{"high":2.1,"curl":.75,"half":s.half+.6,"gap":s.gap,"open":s.open,"rise":rise})
        if r.time>s.go and int(g.clock*14.)!=int(s.get("foam",0.)*14.):
            s.foam=g.clock
            for i in range(-4,5):
                if absf(i*3.-s.gap)>s.open+1.:g.surface.stamp(at-axis*1.2-axis.orthogonal()*i*3.,axis,2.6,3.2,2.,.5)
    n=0
    for s in r.sea.lanes:
        n+=1
        var axis=Vector2.from_angle(s.dir)
        var t=r.time-s.end
        if s.has("fin"):
            var at=s.p+axis*s.span*g.feel.omen.dash(s,r.time)
            stand(g,"fin%d"%n,"atlas_fin",at,1.9,-.15-g.feel.omen.dive(s,r.time),s.dir)
            if int(g.clock*20.)!=int(s.get("foam",0.)*20.):
                s.foam=g.clock
                g.surface.stamp(at-axis*.8,axis,2.2,1.3,2.,.9)
        elif s.has("coil") and t>-.75:
            var up=smoothstep(-.75,0.,t)*(1.-smoothstep(.1,.45,t))
            for i in 3:
                var node=stand(g,"coil%d_%d"%[n,i],"king_coil%d"%i,s.p+axis*(3.6+i*6.2),.92,-3.4+3.3*smoothstep(0.,1.,clampf(up*1.25-.12*i,0.,1.)),s.dir)
                node.rotation.x=.10*sin(g.clock*2.2+i*1.7)*up
                if not g.models.daylight.has("coil"):
                    g.models.daylight.coil=ShaderMaterial.new()
                    g.models.daylight.coil.shader=preload("res://abyss_coil.gdshader")
                    g.models.daylight.coil.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
                g.models.daylight.coil.set_shader_parameter("clock",g.clock)
                node.material_override=g.models.daylight.coil
        elif s.has("arm") and t>-.95:
            for i in 2:g.abyss.slam(g,"slam%d_%d"%[n,i],s.p+axis*(.4+i*8.6),s.dir,t)
        elif s.has("sting") and t>-.55:
            var up=smoothstep(-.55,-.05,t)*(1.-smoothstep(.12,.45,t))
            var node=stand(g,"sting%d"%n,"titan_jelly_arm",s.p+axis*2.4,Vector3((s.span-2.4)/12.,1.,1.),-.75+.8*up,s.dir)
            node.rotation.z=.10*(1.-smoothstep(-.3,0.,t))
            node.material_override=living(g,"jelly")
        elif s.has("wide") and s.get("after","") in ["ice","ink"] and t>-.16 and not s.has("blown"):
            s.blown=true
            var shows=g.artillery.pyre.shows
            shows.breath(g,s,s.after,shows.mouth(g,s.p))
        elif s.get("after","")=="fire" and t<0. and t>-1.15:
            # Burning feathers fall along the lane before it goes up.
            if g.clock>=s.get("moult",0.) and s.p.distance_squared_to(g.player.p)<800.:
                s.moult=g.clock+(.07 if g.d.quality else .16)
                var spot=s.p+axis*s.span*randf()+axis.orthogonal()*randf_range(-1.,1.)*s.half
                g.artillery.pyre.shows.feather(g.to3(spot,4.6))
        elif s.has("ghost"):
            stand(g,"spook%d"%n,"tier_ghost_4",s.p+axis*s.span*g.feel.omen.dash(s,r.time,.7),.78*smoothstep(s.born,s.born+.35,r.time)*smoothstep(s.end+.45,s.end+.25,r.time)+.01,-.05,s.dir)
    n=0
    for z in r.zones:
        if not (z.has("keg") or z.has("burn") or z.has("spike") or z.has("star") or z.has("rock") or z.has("young")) or z.p.distance_squared_to(g.player.p)>560.:continue
        n+=1
        var born=z.get("born",r.time)
        var u=clampf(inverse_lerp(born,z.end,r.time),0.,1.)
        if z.has("keg"):
            stand(g,"keg%d"%n,"deep47_mine",z.p,.85,2.8*sin(PI*minf(1.,u*2.2))*float(u<.455)+.1,g.clock*2.+n)
        elif z.has("burn"):
            var at=z.p-Vector2(4.,2.)*(1.-u)
            g.foes.molten(g,"meteor%d"%n,at,.62,9.*(1.-u),n)
        elif z.has("star"):
            # Down a long slant, tail first to last.
            var s=clampf((z.end-r.time)/.8,0.,1.)
            if s<1.:
                var slant=Vector3(-.42,1.,-.30).normalized()
                g.artillery.pyre.shows.star(g,g.to3(z.p,.2)+slant*24.*s,slant,1.,Color("ffcf6a"),n)
        elif z.has("rock"):
            var s=clampf(1.-(z.end-r.time)/z.fly,0.,1.)
            if s>0.:
                var node=stand(g,"rock%d"%n,"titan_rock",z.from.lerp(z.p,s),1.25,4.2*(1.-s)+6.*sin(PI*s),n*1.3)
                node.rotation=Vector3(g.clock*5.+n,n*1.3,g.clock*4.)
                node.material_override=living(g,"turtle")
                # Earth and splinters stream off it
                if not g.models.daylight.has("king_dust"):
                    g.models.daylight.king_dust=ShaderMaterial.new()
                    g.models.daylight.king_dust.shader=preload("res://king_dust.gdshader")
                    g.models.daylight.king_dust.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
                for k in (4 if g.d.quality>=2 else 2):
                    var b=s-.055*(k+1)
                    if b<=.02:continue
                    var place=z.from.lerp(z.p,b)+Vector2.from_angle(k*2.4+n)*.16*k
                    var high=4.2*(1.-b)+6.*sin(PI*b)-.10*k*k
                    var puff=stand(g,"rockdust%d_%d"%[n,k],"king_dust",place,.42+.19*k,high,n+k)
                    puff.material_override=g.models.daylight.king_dust
                    if k<2:
                        var bit=stand(g,"rockbit%d_%d"%[n,k],"titan_rock",place+Vector2.from_angle(n*1.9+k*3.)*.55,.20+.07*((n+k)%3),high-.35,g.clock*6.+k)
                        bit.material_override=living(g,"turtle")
        elif z.has("young"):
            var swell_=smoothstep(z.lock,z.end,r.time)
            var node=stand(g,"young%d"%n,"titan_jelly_mini",z.p,(1.05+.85*swell_)*(1.+.07*sin(g.clock*(6.+14.*swell_)+n)),.62+.14*sin(g.clock*2.6+n*1.9),g.clock*.6+n)
            node.material_override=living(g,"jelly")
        else:
            # Points break the surface first, the rest shoots up at the blow.
            g.rime.strike(g,"spike%d_%d"%[int(z.p.x*50.),int(z.p.y*50.)],z,r.time-z.end,n)
    if r.has("beacon"):
        # The lamp hangs over a buoy, so it reads from across the screen.
        stand(g,"lamp_buoy","house5",r.beacon,.62,.02+.06*sin(g.clock*2.))

# From the second act on he burns in one place, in the last act in two.
func smoke(g,e):
    if g.clock<e.get("ember_at",0.) or e.get("sunk",0.)!=0. or e.get("fade",0.)>.2:return
    e.ember_at=g.clock+.5
    for i in mini(2,act_of(e)-1):
        var at=e.p+Vector2.from_angle(e.dir)*[-1.5,1.2][i]*e.size
        if e.model.begins_with("beast"):g.surface.stamp(at,Vector2.from_angle(e.dir+1.57),1.6,1.3,2.,.7)
        g.effect(at+Vector2(randf()-.5,randf()-.5)*.6,"hit")
        g.effects[-1].merge({"contact":true,"spit":not e.model.begins_with("beast"),"surface":4 if e.model.begins_with("beast") else g.battery.OAK,"axis":Vector2.from_angle(randf()*TAU),"h":1.1*e.size})

func draw_fall(g):
    var f=g.r.fall
    var t=g.r.time-f.born
    if g.mode in ["result","victory"]:t=maxf(t,FALL)
    if f.zone==11:sky.draw_fall(g,f,t)
    jar.draw_fall(g,f,t)
    map.draw_fall(g,f,t)
    if body.has("node") and is_instance_valid(body.node):
        var node=body.node
        var u=clampf(t/FALL,0.,1.)
        node.show()
        match f.zone:
            1:
                # Belly up, then down by the head.
                node.rotation=Vector3(PI*smoothstep(.1,.45,u),body.yaw,.8*smoothstep(.62,1.,u))
                node.position=body.at+Vector3(0.,(2.9*smoothstep(.08,.45,u)+.8*sin(PI*minf(1.,u*2.4))-6.5*smoothstep(.66,1.,u))*f.size,0.)
            3:
                # Frozen to the core. It breaks on the last blow.
                node.material_override.set_shader_parameter("frost",smoothstep(0.,.25,u))
                node.position=body.at+Vector3(.06*sin(t*70.)*float(u>.3),0.,0.)
                node.scale=body.scale*(1. if t<1.75 else 0.001)
            4:
                node.position=body.at+Vector3(0.,7.*u*u,0.)
                node.rotation=Vector3(0.,body.yaw+u*u*9.,0.)
                node.scale=body.scale*maxf(.001,1.-smoothstep(.45,.56,u))
            _:
                # The abyss takes its own back.
                node.rotation=Vector3(.3*sin(t*5.),body.yaw+t*t*.9,-1.1*smoothstep(.2,.9,u))
                node.position=body.at-Vector3(0.,7.*smoothstep(.35,1.,u),0.)
        if t>=FALL:drop_body()
    if f.zone==3 and t>1.75 and t<4.:
        for i in 7:
            var way=Vector2.from_angle(i*TAU/7.+.4)
            var s=t-1.75
            var node=g.rime.put(g,"shard%d"%i,"shard",i%3,f.p+way*(1.+3.4*(1.-exp(-s*1.6))),2.6*s-2.4*s*s+.4,1.5,i*1.3)
            node.rotation.x=s*4.
