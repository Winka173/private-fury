extends RefCounted
# A fixed voice pool. Positions are mapped to the listener's viewport, including flybys.
const CLIPS={"groan":preload("res://art/wreck.wav"),"horn":preload("res://art/warning.wav"),"bow":preload("res://art/bow36.wav"),"stick":preload("res://art/stick36.wav"),"wood":preload("res://art/timber33.wav"),"snap":preload("res://art/rope36.wav"),
    "metal":preload("res://art/iron36.wav"),"ram":preload("res://art/ram36.wav"),
    "report":preload("res://art/broadside34.wav"),"light":preload("res://art/cannon.wav"),
    "air":preload("res://art/fly36.wav"),"bass":preload("res://art/boom36.wav"),
    "wash":preload("res://art/sea_hit36.wav"),"break":preload("res://art/rupture34.wav")}
var voices=[]
var echoes=[]
var flights={}
var cooldowns={}
var cursor=0
var dip=0.
var last=-1.

func setup(g):
    for j in 28:
        var a=AudioStreamPlayer2D.new()
        a.max_distance=5600.
        a.panning_strength=1.72
        g.add_child(a)
        voices.append(a)

func clear():
    for v in voices:v.stop()
    cooldowns.clear()
    echoes.clear()
    flights.clear()
    dip=0.

func pan(g,v,p):
    var bounds=g.get_viewport().get_visible_rect().size
    v.position=bounds*Vector2(.5+.44*clampf((p.x-g.player.p.x)/14.,-1.,1.),.5)

func ready_at(g,key,delay):
    if cooldowns.get(key,-1.)>g.clock:return false
    cooldowns[key]=g.clock+delay
    return true

func emit(g,key,p,db,pitch=1.,gate=.06):
    if not g.d.sound:return
    var distance=p.distance_to(g.player.p)
    if distance>27. or not ready_at(g,key,gate):return
    var v=voices[cursor]
    flights.erase(cursor)
    cursor=(cursor+1)%voices.size()
    v.stop()
    v.stream=CLIPS[key]
    v.volume_db=db-.56*distance
    v.pitch_scale=pitch*(1.+.037*sin(g.clock*21.))
    pan(g,v,p)
    v.play()
    return v

func report(g,fx):
    var p=fx.p
    var strong=not fx.get("enemy",false) and not fx.get("escort",false)
    var power=fx.get("weight",1.)
    var pitch=clampf(1.14-.19*g.player.size-.061*(power-1.)+.016*(g.d.hull%4),.79,1.14)
    if strong:
        var leading=ready_at(g,"front",.31)
        if fx.get("last_gun",false) and not leading:
            emit(g,"ram",p,-16.,.83,.08)
            emit(g,"bass",p,-13.8,pitch*.92,.17)
        emit(g,"report" if leading else "light",p,(-8. if leading else -13.6),pitch*1.055,.038)
        if leading:
            emit(g,"bass",p,-10.,pitch,.26)
            dip=maxf(dip,.43)
            emit(g,"ram",p,-17.,1.43,.24)
            emit(g,"metal",p,-19.5,.98,.19)
            var coast=22.
            for island in g.islands:
                var offset=Vector2(island[0],island[1])-p
                coast=minf(coast,maxf(1.,offset.length()-island[2]))
            echoes.append([g.clock+.093+coast*.019,p+fx.axis*minf(8.,coast),-.48*coast-17.5,pitch*.82])
    else:
        var distance=p.distance_to(g.player.p)
        if distance>10.:
            if echoes.size()<15:echoes.append([g.clock+distance/62.,p,-14.6,.83])
        else:emit(g,"light",p,-15.,1.27 if fx.get("escort",false) else fx.get("pitch",1.11),.095)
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
        emit(g,"wood",p,-5.6 if big else (-14. if surface==5 else -7.),(.89 if big else 1.08)+variant,.083)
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
    g.sfx[0].volume_db=14.-8.*dip
    if g.mode!="play":return
    var strain=absf(g.player.get("yaw",0.))*minf(g.player.v.length()*.17,1.)
    if strain>1.1 and ready_at(g,"tension",3.8):
        emit(g,"snap",g.player.p-Vector2.from_angle(g.player.dir)*1.8,-24.,.69,.34)
    if g.player.get("flood",0.)>.31 and ready_at(g,"beams",6.3):
        emit(g,"groan",g.player.p,-18.,.89,.8)
    for echo in echoes.duplicate():
        if echo[0]>g.clock:continue
        echoes.erase(echo)
        emit(g,"light",echo[1],echo[2],echo[3],.059)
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
                voices[i].volume_db=-24.+14.*proximity
            if shell.life<=0.:voices[i].volume_db=maxf(-60.,voices[i].volume_db-dt*111.)
            pan(g,voices[i],shell.p)

