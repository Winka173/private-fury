extends RefCounted
# A fixed voice pool. Positions are mapped to the listener's viewport, including flybys.
# Older names, with the level their callers were tuned to: [sound, reference dB].
const CLIPS={"groan":["creak",-19.],"horn":["charge",-15.],"bow":["bow",-15.],"stick":["arrow",-10.],"wood":["wood",-8.],"snap":["snap",-9.],
    "metal":["iron",-9.],"ram":["ram",-7.],"report":["gun0",-8.],"light":["gun0",-13.5],
    "air":["flyby",-14.],"bass":["thump",-8.],"wash":["splash",-12.],"break":["boom",-8.]}
var bank=preload("res://fury/sounds.gd").new()
var foley=preload("res://fury/foley.gd").new()
var notes=[]
var voices=[]
var echoes=[]
var flights={}
var cooldowns={}
var dip=0.
var last=-1.

func setup(g):
    g.add_child(bank)
    bank.setup(g)
    foley.bank=bank
    g.score.bank=bank
    g.score.foley=foley
    for j in 28:
        var a=AudioStreamPlayer2D.new()
        a.max_distance=5600.
        a.panning_strength=1.72
        g.add_child(a)
        voices.append(a)
        notes.append({"key":"","prio":0,"at":0.})

func clear():
    for v in voices:v.stop()
    cooldowns.clear()
    echoes.clear()
    flights.clear()
    foley.reset()
    bank.gaps.clear()
    dip=0.

func pan(g,v,p):
    var bounds=g.get_viewport().get_visible_rect().size
    v.position=bounds*Vector2(.5+.44*clampf((p.x-g.player.p.x)/14.,-1.,1.),.5)

func ready_at(g,key,delay):
    if cooldowns.get(key,-1.)>g.clock:return false
    cooldowns[key]=g.clock+delay
    return true

func emit(g,key,p,db,pitch=1.,gate=.06):
    var level=0.
    var name_of=key
    if CLIPS.has(key):
        name_of=CLIPS[key][0]
        level=db-CLIPS[key][1]
    if not ready_at(g,key,gate):return
    return at(g,name_of,p,clampf(level,-14.,5.),pitch)

# A sound at a place. Distance takes level, then the bright part of it.
func at(g,key,p,level=0.,pitch=1.):
    if not g.d.sound or bank.asleep:return
    key=bank.real(key)
    var distance=p.distance_to(g.player.p)
    if distance>27. or not bank.BANK.has(key):return
    var i=bank.choose(voices,notes,key)
    if i<0:return
    var row=bank.BANK[key]
    var v=voices[i]
    flights.erase(i)
    v.stop()
    v.stream=bank.take(key)
    v.bus="Far" if distance>11. and row[3]=="Effects" and row[4]<9 else row[3]
    v.volume_db=row[1]+level-.5*distance
    v.pitch_scale=clampf(pitch*(1.+randf_range(-row[2],row[2])),.4,2.5)
    pan(g,v,p)
    v.play()
    return v

# Which gun spoke: the shot carries only its weight.
const HEFT=[1.,.48,.93,1.32]
func report(g,fx):
    var p=fx.p
    var strong=not fx.get("enemy",false) and not fx.get("escort",false)
    var power=fx.get("weight",1.)
    var pitch=clampf(1.14-.17*g.player.size-.04*(power-1.),.84,1.12)
    if strong:
        var gun=0
        if fx.has("gun"):gun=fx.gun
        else:
            for j in 4:
                if absf(HEFT[j]-power)<absf(HEFT[gun]-power):gun=j
        var grade=int(g.dock.grade[gun]) if g.get("dock")!=null else 0
        # The first gun of a volley carries the weight, the rest rattle after it.
        var leading=ready_at(g,"front",.30)
        # The heaviest gun is never lost in a volley.
        at(g,"gun%d"%gun,p,0. if leading or gun==7 else -5.,pitch)
        if leading:
            if grade>0:at(g,"gem%d"%mini(grade,3),p,0.)
            at(g,"thump",p,-3. if gun in [0,2,3,4] else (1. if gun==7 else -8.),pitch*(.8 if gun==7 else 1.))
            dip=maxf(dip,.55 if gun==7 else (.35 if gun in [0,2,3,4] else .2))
            var coast=22.
            for island in g.islands:
                var offset=Vector2(island[0],island[1])-p
                coast=minf(coast,maxf(1.,offset.length()-island[2]))
            if ready_at(g,"echo",.9):echoes.append([g.clock+.093+coast*.019,p+fx.axis*minf(8.,coast),-6.-.4*coast,pitch*.9])
    else:
        var distance=p.distance_to(g.player.p)
        if distance>10.:
            if echoes.size()<15:echoes.append([g.clock+distance/62.,p,0.,1.])
        elif ready_at(g,"foe",.09):at(g,"gun1" if fx.get("escort",false) else "gun0",p,-5.,1.12*fx.get("pitch",1.))
    g.surface.stamp(p+fx.axis*.29,fx.axis,1.68*minf(power,1.2),.97,5.,.46 if strong else .27)

func contact(g,ship,p):
    var dist=p.distance_to(g.player.p)
    var big=ship.hp<=0 or ship.get("crit",false)
    if dist>24.:return
    if ship.model.begins_with("beast"):
        emit(g,"wash",p,-5.,.88,.09)
    else:
        var surface=g.effects[-1].get("surface",0)
        match surface:
            5:emit(g,"snap",p,-7.,1.31,.092)
            6:emit(g,"metal",p,-7.,1.03,.082)
            7:emit(g,"metal",p,-11.,1.66,.061)
            8:emit(g,"wash",p,-11.,1.12,.106)
            9:emit(g,"snap",p,-7.,.78,.083)
        var variant=sin(g.clock*43.+p.x)*.09
        at(g,"wood_big" if big else "wood",p,-6. if surface==5 else 0.,1.+variant)
        emit(g,"snap",p,-11. if big else -15.,1.17,.22)
        if surface==10:emit(g,"ram",p,-12.,.91)
        if surface==11:emit(g,"metal",p,-11.,.72)
    if big or ship.id==g.player.id:
        emit(g,"bass",p,-7.,.79,.14)
        dip=maxf(dip,.84)

func update(g,dt):
    if g.clock<last:clear()
    last=g.clock
    dip=move_toward(dip,0.,dt*1.87)
    foley.update(g,dt)
    if g.mode!="play":return
    var strain=absf(g.player.get("yaw",0.))*minf(g.player.v.length()*.17,1.)
    if strain>1.1 and ready_at(g,"tension",3.8):
        emit(g,"snap",g.player.p-Vector2.from_angle(g.player.dir)*1.8,-24.,.69,.34)
    if g.player.get("flood",0.)>.31 and ready_at(g,"beams",6.3):
        emit(g,"groan",g.player.p,-18.,.89,.8)
    for echo in echoes.duplicate():
        if echo[0]>g.clock:continue
        echoes.erase(echo)
        at(g,"gun_far",echo[1],echo[2],echo[3])
    if g.r.has("ram_at") and g.r.time>=g.r.ram_at:
        g.r.erase("ram_at")
        emit(g,"ram",g.player.p,-18.,.95)
        emit(g,"metal",g.player.p,-28.,.73)
    for s in g.shots:
        if s.has("arrow") or s.get("whistle",false) or s.get("age",0.)<.116:continue
        if not s.good and s.p.distance_to(g.player.p)>4.:continue
        if s.good and not s.get("heavy",false):continue
        s.whistle=true
        var a=emit(g,"air",s.p,-21. if s.good else -13.,.83 if s.good else 1.16,.18)
        if a:flights[voices.find(a)]=[s,a.pitch_scale]
    for i in flights.keys():
        if not voices[i].playing:flights.erase(i)
        else:
            var shell=flights[i][0]
            var radial=(shell.v-g.player.v).dot(shell.p.direction_to(g.player.p))
            var ratio=clampf(74./(74.-clampf(radial,-23.,23.)),.77,1.26)
            voices[i].pitch_scale=lerpf(voices[i].pitch_scale,flights[i][1]*ratio,1.-exp(-dt*21.))
            if shell.life>0. and not shell.good:
                var proximity=1.-smoothstep(.2,5.,shell.p.distance_to(g.player.p))
                voices[i].volume_db=-22.+14.*proximity
            if shell.life<=0.:voices[i].volume_db=maxf(-60.,voices[i].volume_db-dt*111.)
            pan(g,voices[i],shell.p)

