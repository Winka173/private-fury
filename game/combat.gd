extends Node3D

const Book=preload("res://logbook.gd")
var LIMIT=54.
const OUTER_COUNT=16
var outer_start=0
const PITCH=48.
const NAMES=["Đại bác","Sấm sét","Hỏa tiễn","Thủy lôi","Băng hà","Vòi rồng","Sóng thần","Hộ vệ","Thuốc súng","Buồm gió","Nam châm","Học giả","Vá buồm","Dầu loang","Mưa rào","Giáp thép"]
const DESC=["Pháo mạn và tên tự ngắm","Sét nối nhiều tàu","Nổ lan, đốt dầu","Thả mìn sau lái","Đóng băng mục tiêu","Hút tàu và mìn","Đẩy xa cả bầy","Hộ vệ tự đánh sườn","Tăng mọi sát thương","Tăng tốc lướt","Hút đồ xa hơn","Nhận thêm XP","Hồi máu định kỳ","Vệt dầu gây cháy","Khuếch đại sét","Giảm sát thương"]
const EVO=["Pháo thiên thạch","Lưới lôi đình","Mưa sao băng","Bãi mìn vô cực","Đông cứng","Mắt thiên tai","Đại hồng thủy","Hạm đội ma"]
const PARTNER=[8,14,13,5,6,2,4,12]
const LOOT=["XP","Sửa tàu","Hút đồ","Bom","Khiên","Cuồng nộ","Băng","Rương"]
const EVENTS=["Cứu thương nhân","Tìm kho báu","Phá phong ấn","Chiếm pháo đài","Hộ tống","Đền nước","Chợ nổi","Thư mật","Hải trình bí mật","Xác tàu","Tháp tín hiệu","Di tích chìm"]
const SECRET=["Mũi đâm rồng","Bất khả xâm phạm","Hỏa thần","Bầy hải âu","Lằn ranh sinh tử"]
const PATHS=["Bọt độc","Băng","Sét","Thủy lôi","Dầu"]
const SHELL_SPEED=15.5
const SALVO_FLIGHT=.82
var archery=preload("res://archery.gd").new()
var battery=preload("res://battery.gd").new()
var bastions=preload("res://bastions.gd").new()
var flotilla=preload("res://flotilla.gd").new()
var squadron=preload('res://squadron.gd').new()
var book=Book.new()
var d
var r={}
var player
var enemies=[]
var shots=[]
var effects=[]
var islands=[]
var mode=""
var notice=""
var remaining=0.
var hit_screen=0.
var steer=Vector2.ZERO
var vortex=Vector2.ZERO
var funnel=0.
var sfx=[]
var storm=0.
var clock=0.
var zoom=1.
var radar=false
var sound=true
var last_save=0.
var result=[]
var route=0
var diff=0
var hunt=false
var tab="Cảng"
var index=0
var placement=false
var rng=RandomNumberGenerator.new()
var map_seed=-1

func phase(id):
    mode=id
    steer=Vector2.ZERO
    if id!="home" and id!="result":persist()

func persist():
    if mode in ["home","result",""]:
        book.save()
    else:
        r.merge({"mode":mode,"player":player,"enemies":enemies,"shots":shots,"vortex":vortex,"funnel":funnel,"rng":rng.state},true)
        book.save(r)
    last_save=0.

func effect(p,kind,label=""):
    if kind=="hit":
        for fx in effects:
            if fx.kind=="hit" and fx.t<.45 and fx.p.distance_to(p)<2.25:
                if fx.label.is_valid_int() and label.is_valid_int():label=str(int(fx.label)+int(label))
                fx.label=""
    effects.append({"p":p,"kind":kind,"t":0.,"label":label,"seed":randf()*7.})
    if effects.size()>96:
        var disposable=effects.find_custom(func(f):return f.kind not in ["wreck","blast"] and f.t>.36)
        effects.remove_at(maxi(0,disposable))

func world(v):
    return Vector2(v.x,v.y/sin(deg_to_rad(PITCH)))

func constrain(p:Vector2,r:float):
    var limit=Vector2.ONE*LIMIT
    p=p.clamp(-limit,limit)
    for isle in islands:
        if absf(isle[0]-p.x)>isle[2]+r+2. or absf(isle[1]-p.y)>isle[2]+r+3.:continue
        var center=Vector2(isle[0],isle[1])
        var diff=p-center
        if diff.length()<isle[2]+r:
            p=center+(diff.normalized() if diff.length()>.01 else Vector2.RIGHT)*(isle[2]+r)
        if isle[3] in ["port","village","lagoon"]:
            var tip=center+Vector2(0,isle[2]+1.55)
            if p.distance_to(tip)<r+1.38:p=tip+(p-tip).normalized()*(r+1.38)
    return p.clamp(-limit,limit)

# Test the bow, midships and transom separately so turning doesn't clip a pier.
func navigate(boat,p):
    var axis=Vector2.from_angle(boat.dir)*boat.size*boat.get("keel",1.)
    for i in [0.,-2.36,2.28]:
        var tip=axis*i
        var radius=(1.38 if i==0. else 1.03)*boat.size
        var q=constrain(p+tip,radius)
        p=q-tip
    return p.clamp(-Vector2.ONE*LIMIT,Vector2.ONE*LIMIT)

func say(msg):
    notice=msg
    remaining=1.65


func boat(p,angle,model,s,hp,role):
    r.uid+=1
    return {"id":r.uid,"p":p,"dir":angle,"model":model,"size":s,"hp":hp,"max":hp,"role":role,"v":Vector2.ZERO,"flash":0.,"reload":rng.randf_range(1.5,3.5),"phase":rng.randf()*TAU,"stage":0,"ice":0.,"rush":0.,"burn":0.,"boss":false}

func duration(n,quick):
    return 165+n/10*14 if quick else min(600,180+60*n)

func begin(n,quick=false,level=0,tutorial=false):
    if n<0 or n>min(79,d.clear) or (quick and n/10>=d.clear/10):return
    if map_seed<0:rng.randomize()
    else:rng.seed=map_seed+n
    var zone=int(n/10.)
    var stats=book.stats()
    r={"n":n,"zone":zone,"diff":level,"hunt":quick,"intro":tutorial,"limit":25 if tutorial else duration(n,quick),"uid":0,
    "time":0.,"gold":0,"safe":0,"kills":0,"xp":0,"level":1,"lv":[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],"power":[],"branch":{},"ban":[],"redraw":3,"seal":2,"hold":[],"held":false,"cards":[],"bonus":0,
    "stats":stats,"syn":book.synergy(),"ambush":35.,"spawn":2.,"boss":false,"won":false,"revived":false,"endless":false,"extra":0.,"block":0,"curse":0,"bank":0,"bankkills":0,
    "loot":[],"trail":[],"mines":[],"zones":[],"links":[],"timer":{},"reload":[],"path":0,"straight":0.,"rams":0,"clean":0.,"firekills":0,"assists":0,"secrets":[],
    "event":{},"next":26.,"events":0,"eventcap":rng.randi_range(2,4),"done":0,"fort":null,"pact":-1,"mini":false,"companion":Vector2.ZERO,"start":false,"layout":"" if tutorial else str(rng.randi_range(1,6)),"wind":0.,"turn":0. if tutorial else rng.randf()*TAU,"scale":1. if tutorial else rng.randf_range(.85,1.12)}
    for i in 16:
        r.power.append(1.)
        r.reload.append(0.)
    if d.hull==7 or d.relic==2 or r.syn[5]>0:r.lv[7]=1
    player=boat(Vector2(0,1.4),-.348,"wood" if d.hull==8 else "ship"+str(d.hull),.89 if d.hull==8 else .81,roundi(660*(1+stats[1]*.01)),0)
    enemies=[]
    shots=[]
    funnel=0.
    chart()
    initialize_voyage()
    prepare_ordnance()
    begin_track()
    flotilla.outfit(self)
    spawn(0,constrain(Vector2(9,-2),1.3))
    spawn(1,constrain(Vector2(-6,8),1.3))
    drop(Vector2(-5,-2),7)
    drop(Vector2(5,5),0)
    phase("play")

func resume_run():
    r=book.pending
    prepare_ordnance()
    if not r.has("syn"):r.syn=book.synergy()
    if not r.has("ambush"):r.ambush=r.time+20.
    player=r.player
    r.merge({"legend":[],"clues":0,"tracks":[],"chains":[],"loops":0,"zones_next":r.time+15.,"flow":Vector2.ZERO,"curse_id":-1,"hazards":[],"badges":[],"signals":[],"extra_vortex":null,"embers":[],"wave_echo":null,"fog":false,"choice":-1,"elite":false,"crew_saved":false,"evo":[],"minor":0})
    enemies=r.enemies
    for e in enemies:e.erase("arrows")
    shots=r.shots
    funnel=r.funnel
    vortex=r.vortex
    rng.state=r.rng
    route=r.n
    hunt=r.hunt
    diff=r.diff
    chart()
    flotilla.outfit(self)
    if not r.has("track"):begin_track()
    elif not r.track.has("extent"):
        r.track.extent=LIMIT
        r.track.land=islands.map(func(a):return Vector3(a[0],a[1],a[2]))
    phase("pause" if r.mode=="play" else r.mode)

func manual_steer():return Vector2.ZERO

# Keep the original navigation channels. A separate seed fills the four outer seas
# without touching the RNG stream used for shots, card draws or enemy waves.
func extend_chart():
    outer_start=islands.size()
    var layout_rng=RandomNumberGenerator.new()
    layout_rng.seed=8417+r.n*131+int(r.turn*6001.)+int(r.layout)*71
    for i in OUTER_COUNT:
        var kind=(i+r.n)%5
        var radius=[2.45,3.25,5.9,2.45,5.1][kind]*r.scale
        for attempt in 35:
            var candidate=Vector2(-42.+(i%4)*21.+layout_rng.randf_range(-4.,4.),layout_rng.randf_range(40.,47.)).rotated((i/4)*PI*.5)
            var free=true
            for other in islands:
                if candidate.distance_to(Vector2(other[0],other[1]))<radius+other[2]+5.6:
                    free=false
                    break
            if free:
                islands.append([candidate.x,candidate.y,radius*pow(.92,max(0,r.block-2)),["palm","arch","village","palm","lagoon"][kind]])
                break

func chart():
    islands=JSON.parse_string(FileAccess.get_file_as_string("res://art/isles"+r.layout+".json"))
    for a in islands:
        var q=Vector2(a[0],a[1]).rotated(r.turn)*r.scale
        a[0]=q.x
        a[1]=q.y
        a[2]*=r.scale*pow(.92,max(0,r.block-2))
    extend_chart()
    bastions.chart(self)
    remaining=0.
    radar=false
    effects.clear()
    hit_screen=0.
    zoom=1.15
    storm=0.

func level(id):
    return r.lv[id]

func evolved(id):
    return d.clear>=5 and level(id)>=8 and level(PARTNER[id])>0

func buff(key):
    return r.timer.get(key,0.)>r.time

func grant(key,t):
    r.timer[key]=max(r.timer.get(key,0.),r.time+t)

func draw_cards():
    if r.hold and r.hold[0] in [8,9,10,11,12,13,14,15] and not level(r.hold[0]) and r.lv.slice(8).count(0)<=2:
        r.hold=[]
        r.held=false
    var pool=[]
    for i in 16:
        var a=0 if i<4 else (4 if i<8 else 8)
        if i in r.ban or level(i)>=8 or (i==7 and d.clear<6):continue
        if a==8 and not level(i) and r.lv.slice(8).count(0)<=2:continue
        if not r.hold.is_empty() and r.hold[0]==i:continue
        for j in (4 if level(i) else 1):pool.append(i)
    r.cards=[] if r.hold.is_empty() else [r.hold]
    while r.cards.size()<3:
        var id=16+r.cards.size() if pool.is_empty() else pool[rng.randi()%pool.size()]
        while id in pool:pool.erase(id)
        r.cards.append([id,int(pow(rng.randf(),3.)*5.99)])
    phase("cards")

func choose(i):
    var card=r.cards[i]
    if card==r.hold:r.hold=[]
    if card[0]>=16:r.bonus+=5+card[1]*2
    else:
        r.lv[card[0]]+=1
        r.power[card[0]]+=card[1]*.085
        register_cards()
        if card[0]<8 and level(card[0])==4 and d.clear>=5:
            r.branch_id=card[0]
            phase("branch")
            return
    phase("play")

func need():
    return 12+3*r.level+max(0,r.level-22)*4

func near(p,range_max):
    var target=null
    for e in enemies:
        var dist=p.distance_to(e.p)
        if e.hp>0 and not e.has("yielded") and dist<range_max:
            target=e
            range_max=dist
    return target

func heal(hp):
    if r.pact==1:return
    if r.curse_id==3:hp=ceili(hp*.45)
    if r.diff:hp=max(1,roundi(hp*[1.,.78,.6][r.diff]/(1.+r.zone*.08*r.diff)))
    var restored=mini(player.max-player.hp,hp)
    if restored<=0:return
    player.hp+=restored
    if player.has("flood"):player.flood=maxf(.0,player.flood-restored*1.4/player.max)
    effect(player.p,"heal","+"+str(restored))

func secret(id):
    if id in r.secrets:return
    r.secrets.append(id)
    if not id in d.secrets:d.secrets.append(id)
    say("Tuyệt kỹ  •  "+SECRET[id])
    match id:
        0:r.stats[3]+=18
        1:grant("shield",20.)
        2:r.power[2]*=2
        3:r.power[7]*=2
        4:heal(roundi(player.max*.65))
    r.bonus+=15


# Keep exact placements for the opening tableau, trials and scripted scenes.
# Runtime reinforcements enter across the camera boundary. No random draws:
# layout and weapon rolls stay independent of aspect ratio.
func sea_aspect():
    return 16./9.

func horizon_bounds(padding=1.):
    var half=Vector2(sea_aspect(),1./sin(deg_to_rad(PITCH)))*12./zoom
    var center=player.p-Vector2(0,1.4)
    # A tall mast can project back onto the screen below its southern edge.
    return Rect2(center-half,half*2.).grow_individual(3.85*padding,4.2*padding,3.85*padding,7.4*padding)

func approach_point(p,scale_factor):
    var screen=horizon_bounds(scale_factor)
    var origin=player.p
    var bearing=origin.direction_to(p)
    if bearing==Vector2.ZERO:bearing=Vector2.UP
    var best=p
    var score=INF
    for j in 32:
        var angle=ceilf(j*.5)*TAU/32.*(1 if j%2 else -1)
        var hd=bearing.rotated(angle)
        var edge=Vector2(screen.end.x if hd.x>=0 else screen.position.x,screen.end.y if hd.y>=0 else screen.position.y)
        var dist=(edge-origin).abs()/hd.abs().max(Vector2(.0001,.0001))
        var q=origin+hd*(minf(dist.x,dist.y)+.65)
        var land=constrain(q,2.2*scale_factor)
        if screen.has_point(land) or land.distance_to(q)>3.:continue
        if constrain(land,2.2*scale_factor).distance_to(land)>.05:continue
        if constrain(land,1.4).distance_to(land)>.05:continue
        var cost=land.distance_to(origin)+absf(angle)*10.+land.distance_to(q)
        for other in enemies:
            var gap=land.distance_to(other.p)
            if gap<3.8:cost+=(3.8-gap)*22.
        if cost<score:
            best=land
            score=cost
        if j>=8 and score<36.:break
    return best

func deploy(role,p,boss=false):
    var ocean_creature=(king_id() not in [0,5,12] and r.block<10) if boss else role in [7,9]
    if ocean_creature:
        var creature=spawn(role,p,boss)
        creature.surfaced_at=r.time
        effect(p,"splash")
        return creature
    var entry=approach_point(p,1.24 if boss else (.94 if role==8 else .8))
    var ship=spawn(role,entry,boss)
    ship.approaching=true
    ship.v=entry.direction_to(player.p)*3.4
    return ship

func offshore(radius=15.):
    var p=player.p
    for i in 12:
        p=constrain(player.p+Vector2.from_angle(rng.randf()*TAU)*radius,1.6)
        if p.distance_to(player.p)>radius*.68:break
    return p

# Which ruler waits at the end of this stage. One sea has two, see fury/coral.gd.
func king_id():return int(r.zone)
# A ruler that gets up once more, see fury/skysea.gd.
func spared(_e):return false

func spawn(role,p,boss=false):
    var model=["scarlet","galley","galley","scarlet","admiral","galley","scarlet","beast0","admiral","beast1"][role]
    var hp=[70,48,48,74,148,71,108,88,395,105][role]
    var size=.51 if role<4 else .62
    if role==8:size=.8
    if boss:
        hp=(950+min(5500,r.limit*6))*(1.4 if r.hunt else 1.)
        model=["admiral","beast0","beast1","beast2","beast3","admiral","beast4","beast5","beast7","beast6","beast8","beast9","admiral","beast10","beast11","beast12"][king_id()]
        if r.block>=10:model=player.model
        # A ruler stands far larger than anything else afloat. The ghost ship charges twice in a breath and stays at the size
        # that can still be dodged. The beasts grew from 1.08: kings.girth() moves their attacks out by the extra body.
        size=1.4 if model.begins_with("beast") else (1.85 if king_id()==12 else (1.6 if r.zone==0 else 1.3))
    var scale_hp=(1.+.046*r.n+.55*r.diff)*(1.+.28*r.block)*(1. if boss else .84+1.15*min(1.,r.time/max(180.,r.limit)))
    var buildup=clamp((r.time-75.)/350.,0.,1.)
    scale_hp*=1.+buildup*(.32+.54*r.diff+.09*r.zone)
    if boss:scale_hp*=1.+buildup*(.62+.46*r.diff+.17*r.zone)
    # Larger ships already have a long base lifetime. Give the small hulls the
    # largest share so they can actually finish a turn and return fire.
    if boss:scale_hp*=1.22
    elif role not in [7,9]:
        scale_hp*=[3.25,3.95,2.55,2.9,2.38,2.65,2.48,1.,1.85][role]
        if r.intro:scale_hp*=.81
    var e=boat(p,(player.p-p).angle(),model,size,ceili(hp*scale_hp),role)
    e.boss=boss
    if boss:
        if sfx.size()>5 and not sfx[5].playing:sfx[5].play()
        e.zone=king_id()
        if r.n%10==9:e.hp=ceili(e.hp*1.32)
        if r.hunt:e.hp=ceili(e.hp*(1.-.14*r.clues))
        e.max=e.hp
    enemies.append(e)
    return e

func drop(p,id):
    if id==0:
        for x in r.loot:
            if x.id==0 and (p.distance_to(x.p)<1.85 or r.loot.size()>65):
                x.count+=1
                return
    if r.loot.size()>=90:r.loot.pop_front()
    r.loot.append({"id":id,"p":p,"count":1,"dropped":r.time if r.start else -1.})

const Farewell=preload("res://fury/farewell.gd")
# The gun whose ball is landing: only the picture of the hit asks.
var striker=-1

func impact(ship,point,axis,element):
    var local=(point-ship.p).rotated(-ship.dir)/ship.size
    ship.strike_point=local
    ship.impact_at=r.time
    ship.impulse=axis
    effects[-1].axis=axis
    effects[-1].element=element
    effects[-1].arm=striker
    striker=-1
    effects[-1].contact=true
    if ship.model.begins_with("beast"):effects[-1].surface=4
    effects[-1].h=ship.size*(1.25 if ship.model.begins_with("beast") else .82)
    effects[-1].lethal=ship.hp<=0
    var height=ship.get("entry_h",effects[-1].h)
    ship.erase("entry_h")
    effects[-1].h=height
    effects[-1].critical=ship.get("crit",false)
    ship.cut=battery.mark(ship,point,height)
    var surface=battery.material_at(ship,ship.cut)
    effects[-1].surface=surface
    effects[-1].ship_id=ship.id
    effects[-1].anchor=ship.cut
    if surface==battery.SPAR:
        ship.spar_at=r.time
        ship.spar_x=ship.cut.x
    if surface in [battery.CANVAS,battery.SPAR] and not ship.has("tear"):
        ship.tear=ship.cut
        ship.tear_at=r.time
    if surface==battery.CANVAS:ship.torn=true
    if surface in [battery.WATERLINE,battery.OAK,battery.IRON] and ship.cut.y<.86:
        ship.flood=clampf(ship.get("flood",0.)+(.21 if surface==battery.WATERLINE else .09),0.,1.)
        ship.ballast=lerpf(ship.get("ballast",0.),signf(ship.cut.z),.41)
        ship.trim_bias=lerpf(ship.get("trim_bias",0.),clampf(ship.cut.x/2.4,-1.,1.),.39)
    if surface==battery.GLASS:ship.glass_broken=true
    if ship.has("lost_port") and not ship.has("dismounted"):
        ship.dismounted=true
        effects[-1].eject=ship.lost_port
        effects[-1].ship_dir=ship.dir
        effects[-1].scale=ship.size
        effects[-1].pivot=ship.p

func damage(amount,point=null,axis=Vector2.ZERO,arrow=false):
    if buff("shield") or buff("dodge") or buff("hurt"):return
    if not arrow:grant("hurt",.48)
    r.clean=0.
    if r.n<3 and r.diff==0 and not r.hunt:amount*=[.6,.76,.9][r.n]
    if r.n<7 and r.diff>0:amount*=.85
    amount*=1.+.18*r.diff+.03*r.zone+.055*r.zone*r.diff+.12*r.block
    var hit=max(1,roundi(amount*100./(100+r.stats[2]+level(15)*9*r.power[15])))
    player.hp=max(0,player.hp-hit)
    if arrow:
        player.flash=maxf(player.flash,.035)
        archery.land(self,player,point,axis)
        effect(point,"hit","−"+str(hit))
        return
    player.flash=.21
    hit_screen=.4
    r.pressure+=min(.48,float(hit)/player.max*2.2)
    effect(player.p if point==null else point,"hit","−"+str(hit))
    if point!=null:impact(player,point,axis,-1)
    if sfx:sfx[2].play()

func hit(e,amount,element=-1,point=null,axis=Vector2.ZERO,height=-1.,arrow=false):
    if e.hp<=0:return
    if e.role==7 and buff("dive"+str(e.id)):return
    if e.boss:
        if 5 in r.legend and e.stage>=2:amount*=1.5
        if 18 in d.team:amount*=1.18
        if e.get("sunk",0.)>.5 or e.get("fade",0.)>.5:return
        if e.get("open_until",0.)>r.time:amount*=1.8
        elif e.get("weak_until",0)>r.time and abs(angle_difference(e.weak_angle,e.p.direction_to(player.p).angle()))<1.04:amount*=1.8
        if buff("boss_guard"+str(e.id)):return
        if not e.has("parts") and e.stage<3 and e.hp<=e.max*[.7,.4,.15][e.stage]:return

        amount*=1.+.05*d.build[8]
        if e.get("zone",r.zone)==5 and not buff("light"):amount*=.48
        if e.ice>0 or (e.p-player.p).normalized().dot(Vector2.from_angle(e.dir))>.65:amount*=1.38
    if d.hull==6 and e.model.begins_with("beast"):amount*=1.6
    if r.syn[3] and rng.randf()<.07*r.syn[3]:chill(e,1.3)
    var cookoff=not arrow and point!=null and e.burn>.0 and r.time-e.get("ignited",r.time)>1.35 and e.hp<e.max*.52 and not e.boss and not e.get("cooked",false) and rng.randf()<.21
    if cookoff:
        e.cooked=true
        amount*=1.45
    if element==0:
        if e.burn<=0.:e.ignited=r.time
        e.burn=3.
        if level(13):amount*=1.45
    if e.ice>0 and element==-1:amount*=2.3 if 21 in d.team else 1.6
    e.crit=rng.randf()<min(.6,.05+r.stats[4]*.01)
    if e.crit:amount*=1.85
    if e.boss and r.n>=6:
        # Keep each phase attack visible even with a full set of evolved weapons.
        if r.time>=e.get("budget_time",0.):
            e.budget_time=r.time+1.
            var cap=.16-.015*r.diff-.003*r.zone
            if r.diff<2 and not r.hunt and not r.endless:
                cap-=smoothstep(1.,6.,r.zone)*(.077 if r.diff==0 else .045)
            if e.get("open_until",0.)>r.time:cap*=1.5
            e.budget=e.max*cap
        amount=min(amount,e.budget)
        if amount<=0:return
        e.budget-=ceili(amount)
    if e.boss and not e.has("parts") and e.stage<3:amount=min(amount,e.hp-floor(e.max*[.7,.4,.15][e.stage]))
    r.dealt=r.get("dealt",0)+mini(e.hp,ceili(amount))
    e.hp-=ceili(amount)
    if e.hp<=e.max*.43 and not e.has("ignited"):e.ignited=r.time
    e.flash=maxf(e.flash,.034 if arrow else (.18 if point!=null else .043))
    effect(e.p if point==null else point,"hit",str(ceili(amount)))
    if arrow:archery.land(self,e,point,axis)
    elif point!=null:
        if height>=0.:e.entry_h=height
        impact(e,point,axis,element)
    if element==1 and point!=null:r.links.append([point,e.p,r.time+.24,e.size,e.dir])
    if cookoff:
        effect(e.p,"burst")
        battery.wave(self,e.p,1.2)
        for victim in enemies.duplicate():
            if victim.id!=e.id and victim.hp>0 and victim.p.distance_squared_to(e.p)<14.:hit(victim,minf(amount*.42,e.max*.28),0)
    if e.hp>0:return
    if e.boss and spared(e):return
    if e.boss and e.get("zone",r.zone)==4 and not e.get("egg",false):
        e.egg=true
        e.hp=e.max*.18
        e.ice=12.
        say("Trứng lửa • Phá trong 6 giây!")
        return
    r.kills+=1
    if 2 in d.team and r.kills%12==0:heal(24)
    if 2 in r.legend and r.kills%25==0:grant("shield",2.5)
    if element==0:
        r.firekills+=1
        if r.firekills>=100:secret(2)
    if d.hull==4 or d.relic==5 or r.syn[2]>0:heal(3+r.syn[2])
    if e.boss and e.model=="beast1":
        for guard in enemies:
            if guard.get("guardian47",-1)==e.id and guard.hp>0:
                guard.hp=0
                retire_guard(guard)
        for hazard in r.hazards.duplicate():
            if hazard.size()>3 and hazard[3]==e.id:r.hazards.erase(hazard)
    record_sink(e,element)
    if sfx and (e.get("detonated",false) or e.model.begins_with("beast")) and not sfx[2].playing:sfx[2].play()
    drop(e.p,0)
    if rng.randf()<.17-.024*r.diff-.004*r.zone*r.diff or e.role==8:drop(e.p,7 if e.role==8 else rng.randi_range(1,7))
    if e.boss and player.hp<.05*player.max:secret(4)
    if e.role==8 and not e.boss and d.clear>=8 and r.pact<0:r.offer=true

func area(p,radius,power,element=-1):
    bastions.splash(self,p,radius,power)
    for e in enemies:
        if e.p.distance_to(p)<radius:hit(e,power,element)
    effect(p,"blast")
    effects[-1].element=element

func salvage(dt):
    var attract=3.9+level(10)*.89*r.power[10]+d.build[5]*.6
    for x in r.loot.duplicate():
        var dist=player.p.distance_to(x.p)
        if d.clear>=6 and x.p.distance_to(r.companion)<1.7:x.towed=true
        if dist<attract or buff("pull") or x.get("towed",false):x.p=x.p.move_toward(player.p,dt*18)
        if x.p.distance_to(player.p)>1.45:continue
        r.loot.erase(x)
        if x.id>0:
            effect(player.p,"heal",LOOT[x.id])
            if sfx.size()>3 and not sfx[3].playing:sfx[3].play()
        match x.id:
            0,7:
                if x.id==7:
                    if 1 in d.team:r.gold+=5
                    if 13 in d.team:r.xp+=12
                var count=x.count*(3 if x.id==7 else 1)
                r.xp+=count*((9 if x.id==0 else 7)+level(11)*r.power[11]+d.build[7]*.5)
                r.gold+=count*(3+d.build[4]+int(d.hull==3)*3+r.syn[1]*2)
            1:heal(80)
            2:grant("pull",4)
            3:area(player.p,13,145)
            4:grant("shield",5)
            5:grant("fury",10)
            6:grant("freeze",5)


# Project the segment into the ship's local waterline ellipse. At coarse physics
# steps the closest ship on the swept path must win, even if the endpoint misses.
func collision_time(ship,from,step,incoming=false):
    if ship.p.distance_squared_to(from)>pow(step.length()+3.4*ship.size+.32,2.):return 2.
    if not incoming and not ship.has("kind") and not ship.model.begins_with("beast"):return battery.contact(ship,from,step)
    var shape=Vector2(2.94,1.09)*ship.size+Vector2.ONE*.17
    if incoming:shape=Vector2(1.74*ship.get("keel",1.),.93)*ship.size+Vector2.ONE*.15
    if ship.has("kind"):shape=Vector2.ONE*1.65*ship.size
    elif ship.model.begins_with("beast"):shape=Vector2.ONE*(ship.size*2.1+.26)
    var local=(from-ship.p).rotated(-ship.dir)/shape
    var v=step.rotated(-ship.dir)/shape
    var c=local.length_squared()-1.
    if c<=0.:return 0.
    var dot=local.dot(v)
    var l=v.length_squared()
    var delta=dot*dot-l*c
    if delta<0. or dot>=0. or l<.000001:return 2.
    var t=(-dot-sqrt(delta))/l
    return t if t<=1. else 2.

# Solve the intercept time at constant target velocity, bounded by shell range.
func lead(p,target,speed,offset=Vector2.ZERO):
    var gap=target.p+offset-p
    var velocity=Vector2.ZERO if target.ice>0. or buff("freeze") else target.v
    var a=maxf(.1,speed*speed-velocity.length_squared())
    var b=gap.dot(velocity)
    var t=clampf((b+sqrt(b*b+a*gap.length_squared()))/a,0.,23./speed)
    return (gap+velocity*t).normalized()

func fire(p,dir,good,power,element=-1,speed=SHELL_SPEED,escort=null,port_point=null):
    var shot={"p":p,"v":dir*speed,"good":good,"life":23./speed if good else 3.,"damage":power,"type":element,"pierced":[],"age":0.}
    shots.append(shot)
    var enemy_height=1.
    var main=good and escort==null and p.distance_to(player.p)<1.4
    if main or escort:
        var gunner=player if main else escort
        var local=dir.rotated(-gunner.dir)
        var along=1./max(.01,(local/Vector2(2.83,1.24)).length())
        shot.muzzle=gunner.p+dir*along*gunner.size
        if port_point!=null:
            shot.p=port_point
            shot.muzzle=port_point
            p=port_point
        shot.heavy=main
        if main and port_point!=null:
            shot.counted=true
            r.fired=r.get("fired",0)+1
        shot.start=p
    if not good:
        for enemy in enemies:
            if p!=enemy.p or enemy.model.begins_with("beast"):continue
            var local=dir.rotated(-enemy.dir)
            var along=1./max(.01,(local/Vector2(2.77,1.18)).length())
            shot.muzzle=p+dir*along*enemy.size if port_point==null else port_point
            if port_point!=null:shot.p=port_point
            shot.start=shot.p
            effect(shot.muzzle,"gun")
            effects[-1].axis=dir
            effects[-1].enemy=true
            effects[-1].pitch=.82 if enemy.boss else 1.34-enemy.size*.47
            enemy_height=enemy.size
            enemy.fired_at=r.time
            break
    if not good and port_point!=null:
        battery.trajectory(self,shot,.92*enemy_height,.59*player.size,clampf(port_point.distance_to(player.p)+.6,1.1,18.))
    if escort:
        shot.p=shot.muzzle
        shot.start=shot.p
        var target=null
        for foe in enemies:
            if foe.id==escort.get("target",0):
                target=foe
                break
        var distance=shot.p.distance_to(target.p) if target else 15.
        battery.trajectory(self,shot,.49,.47,clampf(distance,1.,20.))
    if good:
        effect(shot.get("muzzle",p+dir),"gun")
        effects[-1].axis=dir
        effects[-1].element=element
        if main:player.fired_at=r.time
        elif not escort:effects[-1].enemy=true
        elif escort:
            escort.fired_at=r.time
            effects[-1].escort=true
            effects[-1].h=.42

func rig_contact(_ship,_shot,_origin,_step):
    return 2.

func projectiles(dt):
    for shot in shots.duplicate():
        # Ship to ship, not at the player: fury/sides.gd flies these.
        if shot.has("duel"):continue
        if shot.has("mortar"):
            shot.life-=dt
            shot.age+=dt
            shot.p=shot.start.lerp(shot.end_at,minf(1.,shot.age/shot.mortar))
            if shot.life<=0:
                area(shot.end_at,3.,shot.damage)
                effect(shot.end_at,"burst" if near(shot.end_at,3.) else "spout")
                shots.erase(shot)
            continue
        shot.life-=dt
        if shot.life==0.:shot.life=-.000001
        shot.age=shot.get("age",0.)+dt
        var origin=shot.p
        var step=shot.v*dt
        if shot.life<=0. and not shot.has("arrow"):
            step=shot.end_at-origin if shot.has("end_at") else step+shot.v*shot.life
        shot.p=origin+step
        if shot.has("arrow"):
            var u=shot.start.distance_to(shot.p)/shot.flight
            if u>1. and lerpf(shot.h0,shot.h1,u)+4.*shot.lift*u*(1.-u)<=0.:
                shot.life=-.001
        if shot.good:
            var contacts=[]
            for e in enemies:
                if e.hp<=0 or e.has("yielded") or e.id in shot.pierced or (e.role==7 and buff("dive"+str(e.id))):continue
                var t=collision_time(e,origin,step)
                if shot.has("end_at") and not e.model.begins_with("beast") and e.p.distance_to(origin)<step.length()+4.*e.size:
                    var z=battery.altitude(shot,shot.start.distance_to(origin+step*minf(1.,t)))
                    if shot.get("high_arc",false) or z>1.14*e.size:
                        var rig=rig_contact(e,shot,origin,step)
                        if rig<=1.:t=rig
                        elif z>1.14*e.size:continue
                if t<=1.:contacts.append([t,e])
            for site in r.sites:
                if shot.has("arrow"):break
                if not bastions.available(self,site) or site.id in shot.pierced:continue
                var t=collision_time(site,origin,step)
                if t<=1.:contacts.append([t,site])
            if contacts.size()>1:contacts.sort_custom(func(a,b):return a[0]<b[0])
            for pair in contacts:
                var e=pair[1]
                if e.hp<=0:continue
                if shot.get("counted",false):
                    shot.counted=false
                    r.connected=r.get("connected",0)+1
                if e.has("kind"):
                    bastions.damage(self,e,shot.damage,origin+step*pair[0],shot.v.normalized())
                    if shot.type==2:
                        shot.pierced.append(e.id)
                        continue
                    shot.life=0.
                    break
                var entry=origin+step*pair[0]
                var axis=shot.v.normalized()
                striker=shot.get("gun",0)
                hit(e,shot.damage,shot.type,entry,axis,maxf(.035,battery.altitude(shot,entry.distance_to(shot.start))) if shot.has("arc_length") else -1.,shot.has("arrow"))
                if shot.get("hook",false):e.drag_until=r.time+1.5
                if shot.get("double",false) and not shot.pierced:
                    shot.pierced.append(e.id)
                    continue
                if shot.type==1:
                    for more in enemies:
                        if more.id!=e.id and more.p.distance_to(e.p)<5.:
                            r.links.append([e.p,more.p,r.time+.18])
                            hit(more,shot.damage*.48)
                if shot.type==2:
                    if not e.model.begins_with("beast"):
                        var exit=battery.exit_point(e,entry,axis)
                        effect(exit,"breach")
                        effects[-1].axis=-axis
                        effects[-1].h=e.size*.68
                        effects[-1].element=2
                        if e.has("scars"):
                            var local=(exit-e.p).rotated(-e.dir)/e.size
                            if e.scars.size()>=5:e.scars.pop_front()
                            e.scars.append(Vector3(local.x,.68,local.y))
                    shot.pierced.append(e.id)
                    continue
                shot.life=0.
                break
        else:
            var t=collision_time(player,origin,step,true)
            if t<=1.:
                if not shot.has("arrow") and buff("dodge") and not shot.pierced:gain_charge(14.)
                var contact=origin+step*t
                var incoming=shot.v.normalized()
                # The forgiving player hitbox sits inside the ship. Project the effect back
                # to the visible plating without changing hit eligibility or arrow behavior.
                if (player.model!="wood" or player.has("keel")) and not shot.has("arrow"):
                    var chord=incoming*player.size*7.
                    var face=battery.contact(player,contact-chord,chord)
                    if face<=1.:contact+=chord*(face-1.)
                if shot.has("end_at"):player.entry_h=clampf(battery.altitude(shot,contact.distance_to(shot.start)),.12,player.size*1.13)
                damage(shot.damage,contact,incoming,shot.has("arrow"))
                player.erase("entry_h")
                shot.life=0.
            elif not shot.has("arrow") and shot.p.distance_to(player.p)<1.72 and not shot.pierced:
                shot.pierced.append(0)
                r.xp+=1
                gain_charge(9.,"graze")
                if r.get("fury",false) and call("has_reflector",shot):
                    fire(shot.p,-shot.v.normalized(),true,shot.damage,-1,13.)
                    shot.life=0.
                if not buff("graze") and not r.intro:
                    grant("graze",2.)
                    effect(player.p,"heal","Lướt đạn")
        if shot.life<=0.:
            if shot.life<0. and shot.p.distance_squared_to(player.p)<1100.:
                if shot.has("arrow"):
                    effect(shot.p,"skim")
                    effects[-1].feather=true
                elif shot.get("rock",false):
                    effect(shot.p,"hit")
                    effects[-1].merge({"h":battery.height(shot),"surface":3,"contact":true,"axis":shot.v.normalized()})
                else:
                    effect(shot.p,"spout")
                    effects[-1].merge({"axis":shot.v.normalized(),"steep":shot.get("slope",.52),"caliber":1. if shot.get("heavy",false) else .77})
            shots.erase(shot)
    for link in r.links.duplicate():
        if link[2]<r.time:r.links.erase(link)
    for z in r.zones.duplicate():
        if z.end>r.time:continue
        if z.p.distance_to(player.p)<z.radius:
            damage(z.hit*(.8 if 15 in d.team else 1.))
            if z.ice:grant("slow",2.)
        effect(z.p,"spout")
        effects[-1].axis=Vector2.from_angle(z.get("angle47",z.p.x+z.p.y))
        effects[-1].lash=z.get("arm47",false)
        effects[-1].steep=1.46
        effects[-1].caliber=clampf(z.radius*.54,1.07,1.53)
        if z.has("look"):effects[-1].merge({"look":z.look,"much":clampf(z.radius*.62,.8,1.4)})
        r.zones.erase(z)

# Ordnance belongs to the run so delayed shells survive pause and reload.
func prepare_ordnance():
    r.merge({"charge":65.,"barrage":[],"streak":0,"last_sink":-9.,"salvos":0,"record_streak":0,"chain_until":0.,"charge_cue":0.,"salvo_lock":0.,"relief":0.,"next_relief":22.,"pressure":0.,"convoys":0})

func gain_charge(amount,source=""):
    if r.intro or r.charge>=100. or r.time<r.salvo_lock:return
    r.charge=min(100.,r.charge+amount)
    if r.charge>=100.:
        r.charge_cue=r.time+1.8
        if sfx.size()>9:sfx[9].play()

func can_salvo():
    return mode=="play" and r.start and not r.intro and r.charge>=100. and not r.barrage

func unleash(point=null):
    if not can_salvo():return false
    if point==null:
        var target=near(player.p,19.)
        if not target:target=bastions.target(self,player.p,19.)
        if not target:
            say("Chưa có mục tiêu trong tầm")
            return false
        point=target.p+target.v*(SALVO_FLIGHT+.39)
    var dir=player.p.direction_to(point)
    if not dir:dir=Vector2.from_angle(player.dir)
    var aim=player.p+(point-player.p).limit_length(19.)
    r.salvos+=1
    r.charge=0.
    r.salvo_lock=r.time+1.75
    if sfx.size()>6:sfx[6].play()
    var start=player.p+dir*1.15
    for j in 9:
        var lane=(j%3)-1
        var land=aim+dir.orthogonal()*lane*2.2+dir*(int(j/3)-1)*1.7
        if j!=4:
            land+=Vector2.from_angle(TAU*battery.random_unit(self))*(.14+.41*battery.random_unit(self))
        r.barrage.append([start+dir.orthogonal()*lane*.61,land,r.time+int(j/3)*.53+(j%3)*.11])
    return true

func landing(e,point,axis):
    var local=(point-e.p).rotated(-e.dir)/e.size
    var x=clampf(local.x,-3.04,3.1)
    var z=clampf(local.y,-battery.width(x),battery.width(x))
    var deck=Vector2(x,z)
    return Vector3(deck.x,.84+.48*smoothstep(1.86,3.12,absf(x)),deck.y)

func bombard(dt):
    gain_charge(dt*1.6)
    for shell in r.barrage.duplicate():
        var age=r.time-shell[2]
        if age>=0 and shell.size()==3:
            var axis=player.p.direction_to(shell[1])
            var local=axis.rotated(-player.dir)
            var point=battery.port(2+int(shell[2]*14.)%4,signf(local.y)) if absf(local.y)>.55 else Vector2(3.06*signf(local.x),0.)
            shell[0]=player.p+point.rotated(player.dir)*player.size
            effect(shell[0],"gun")
            effects[-1].axis=axis
            player.fired_at=r.time
            shell.append(true)
        if age<SALVO_FLIGHT:continue
        r.barrage.erase(shell)
        var impact=shell[1]
        salvo_landed(impact)
        var connected=bastions.target(self,impact,3.82)!=null
        bastions.splash(self,impact,2.8,(42.+r.zone*6)*strength())
        for e in enemies:
            if e.hp<=0 or e.p.distance_to(impact)>2.8:continue
            connected=true
            var axis=shell[0].direction_to(impact)
            var cut=landing(e,impact,axis)
            var point=e.p+Vector2(cut.x,cut.z).rotated(e.dir)*e.size
            hit(e,(42.+r.zone*6)*strength(),-1,point,axis,cut.y*e.size)
            if not e.boss and e.hp>0:e.swell=impact.direction_to(e.p)*1.28
        effect(impact,"burst" if connected else "spout")
        if not connected:
            effects[-1].axis=shell[0].direction_to(impact)
            effects[-1].caliber=1.18
            effects[-1].steep=-battery.salvo_slope(shell[0].distance_to(impact),1.)
    if r.streak>0 and r.time-r.last_sink>2.8:r.streak=0

func retire_guard(_foe):pass
func salvo_landed(_impact):pass

func record_sink(foe,element):
    if foe.boss:r.track.boss=foe.p
    var cell=Vector2i((foe.p+Vector2.ONE*32.)/4.)
    r.track.sinks[cell]=r.track.sinks.get(cell,0)+1
    battery.wave(self,foe.p,3.4 if foe.boss or foe.has("magazine") else 1.35)
    # A sinking ship goes in a chain: its powder cooks off as the hull breaks.
    # Living things have endings of their own: fury/farewell.gd.
    if foe.model.begins_with("beast") and not foe.boss:Farewell.beast(self,foe)
    for k in (0 if foe.model.begins_with("beast") else (3 if foe.boss or foe.size>.6 else 2)):
        effect(foe.p+Vector2.from_angle(foe.dir+k*2.4)*foe.size*(.7+.55*k),"blast" if k==0 else "burst")
        effects[-1].t=-.12-.26*k
    r.streak=r.streak+1 if r.time-r.last_sink<=2.8 else 1
    r.last_sink=r.time
    r.pressure+=.06
    r.record_streak=max(r.record_streak,r.streak)
    gain_charge(4. if r.streak<3 else 6.)
    if r.streak in [3,5,8] or (r.streak>=10 and r.streak%5==0):
        r.chain_until=r.time+1.25
        grant("pull",.7)
    if foe.get("bullion",0.)>r.time:
        var prize=45+5*r.zone
        r.gold+=prize
        r.track["treasure"]=foe.p
        effect(foe.p,"heal","Kho báu   +%d vàng"%prize)
    # Only the active convoy causes chain damage. Later deck explosions are visual.
    if foe.get("magazine",0.)>r.time:
        foe.detonated=true
        foe.magazine=0.
        r.convoys+=1
        r.gold+=24
        gain_charge(18.)
        signal_wave(foe.p,6.,"ffa451")
        effect(foe.p,"wreck")
        effects[-1].t=-.44
        effects[-1].element=element
        say("Nổ kho thuốc súng   /   +24 vàng")
        for other in enemies.duplicate():
            if other!=foe and not other.boss and other.p.distance_to(foe.p)<6.:
                hit(other,foe.max*1.8,0)
    elif foe.model.begins_with("beast"):
        effect(foe.p,"splash")
        effects[-1].merge({"t":-.22,"look":""},true)

func strength():
    return (1.+.01*(r.stats[0]+r.bonus))*(1.+level(8)*.09*r.power[8])

func weapons(dt):
    flotilla.update(self,dt)
    var target=near(player.p,12. if r.fog or buff("mist") else (21. if 23 in d.team else 18.))
    battery.advance(self)
    var artillery_target=battery.lock(self,12. if r.fog or buff("mist") else (21. if 23 in d.team else 18.))
    archery.volley(self,player,artillery_target,dt)
    var wall=bastions.target(self,player.p,12. if r.fog or buff("mist") else 14.4)
    if wall and (not artillery_target or (wall.warning>=0. and player.p.distance_to(artillery_target.p)>7.) or player.p.distance_to(wall.p)<player.p.distance_to(artillery_target.p)):
        artillery_target=wall
    var power=strength()
    var magic=power*(1.+r.stats[5]*.01)*(2.5 if r.pact==0 else 1.)
    if not buff("repair") and (level(12) or d.relic==4):
        grant("repair",5.)
        # Passive repairs slow near full HP in later standard voyages. Pickups
        # and dock repairs keep their full value. Never penalize a damaged hull.
        var repair_rate=1.
        if r.diff==0 and not r.intro and not r.endless and not r.hunt:
            repair_rate-=.7*smoothstep(1.,5.,r.zone)*smoothstep(.61,.88,float(player.hp)/player.max)
        heal(roundi((4+3*level(12))*r.power[12]*repair_rate))
    if r.fort!=null and r.timer.has("counter") and not buff("counter"):
        r.timer.erase("counter")
        for i in 3:deploy(2,offshore(10.))
    if r.fort!=null and not buff("fort"):
        var foe=near(r.fort,18.)
        if foe:
            grant("fort",1.)
            fire(r.fort,lead(r.fort,foe,SHELL_SPEED),true,80*power)
    var ship_target=target
    for i in 7:
        target=artillery_target if i==0 else ship_target
        var lv=level(i)
        if not lv:continue
        r.reload[i]-=dt*(2 if buff("fury") else 1)*(1.+r.syn[4]*.09)
        if r.reload[i]>0 or not target or (i==0 and r.get("battery",[])):continue
        var branch=r.branch.get(i,-1)
        var mult=(1.+.25*(lv-1))*r.power[i]*(1.8 if evolved(i) else 1.)
        var amount=mult*(power if i<4 else magic)
        r.reload[i]=[3.6,3.3,3.6,2.5,5.5,7.5,6.][i]/(1.+lv*.0625)
        var dir=lead(player.p,target,SHELL_SPEED)
        match i:
            0:
                if 0 in r.legend and not buff("legacy"):
                    grant("legacy",3.)
                    fire(player.p,dir,true,95*amount,2)
                battery.plan(self,target,69*amount,branch)
            1:
                var p=player.p
                var chain=0
                if branch==0:hit(target,40*amount,1)
                for e in [target]+enemies:
                    if e.p==p or e.p.distance_to(p)>19:continue
                    r.links.append([p,e.p,r.time+.23])
                    hit(e,51*amount*(1.+level(14)*.16*r.power[14]+storm*.45),branch)
                    p=e.p
                    chain+=1
                    if chain>=lv+2+(3 if branch==1 else 0):break
                if branch==2:r.reload[i]*=max(.4,1.-chain*.1)
            2:
                area(target.p,4.+lv*.25,(130 if branch==1 else 65)*amount,0)
                if branch==0 or evolved(2):
                    for side in [-1,1]:area(target.p+dir.orthogonal()*side*4.5,3.5,45*amount,0)
                if branch==2:r.embers.append([target.p,r.time+4.,r.time+.35,26*amount])
            3:
                for side in ([-1,1] if branch==0 else [0]):r.mines.append([player.p+dir.orthogonal()*side*1.5,r.time+15.,100*amount])
            4:
                if branch==1:grant("shield",1.25)
                var reach=16. if branch==2 else 11.
                signal_wave(player.p,reach,"68ceff")
                for e in enemies:
                    if e.p.distance_to(player.p)<reach:
                        chill(e,(1.6+lv*.17+(1.35 if branch==0 else 0.))*(1.3 if 9 in d.team else 1.))
                        hit(e,27*amount)
            5:
                vortex=target.p
                funnel=5.2 if branch==1 else 3.7
                r.funnel_age=0.
                if branch==0:r.extra_vortex=[player.p-dir*4.,r.time+3.7,false,r.time]
            6:
                signal_wave(player.p,10.,"a7ffea")
                if branch==0:r.wave_echo=[player.p,r.time+.7,60*amount]
                if branch==1:
                    for shot in shots.duplicate():
                        if not shot.good and shot.p.distance_to(player.p)<10:shots.erase(shot)
                for e in enemies:
                    if e.p.distance_to(player.p)<10.:
                        e.p=constrain(e.p+player.p.direction_to(e.p)*(4. if branch==2 else 2.),1.)
                        hit(e,amount*(95 if level(4) else 54)*(1.65 if branch==2 else 1.))
                effect(player.p,"splash")
    if funnel>0.:
        var pulse=not buff("funnel")
        if pulse:grant("funnel",.4)
        var wide=branch_of(5)==1
        for e in enemies:
            if e.p.distance_to(vortex)<(7. if wide else 5.):
                entrain(e,vortex,dt,1.11 if wide else .69)
                if not pulse:continue
                if branch_of(5)==2 or combo(6):
                    r.links.append([vortex,e.p,r.time+.21])
                    hit(e,magic*15,1)
                hit(e,magic*(9+level(5)*3)*(1.65 if level(2) else 1.)*(1.8 if evolved(5) else 1.),0 if level(2) else -1)
    for mine in r.mines.duplicate():
        if funnel>0:mine[0]=mine[0].move_toward(vortex,dt*5.)
        if branch_of(3)==1:
            var foe=near(mine[0],12.)
            if foe:mine[0]=mine[0].move_toward(foe.p,dt*7.)
        if near(mine[0],2.3) or mine[1]<r.time:
            if branch_of(3)==2:
                for e in enemies:
                    if e.p.distance_to(mine[0])<5.:chill(e,2.)
            area(mine[0],4.6,mine[2])
            r.mines.erase(mine)

func entrain(foe,center,dt,pull):
    var offset=foe.p-center
    var spin=1.52 if not foe.boss else .69
    foe.p=constrain(center+offset.rotated(spin*dt)*exp(-pull*dt),foe.size*1.48)

# Accelerate the rudder and brake before the heading closes. Release leaves
# a small residual yaw, while a hard reversal keeps its chosen direction.
func turn_ship(ship,goal,dt,limit,accel):
    var yaw=ship.get("yaw",0.)
    var diff=angle_difference(ship.dir,goal)
    if abs(diff)>3.03 and abs(yaw)>.2:diff=abs(diff)*sign(yaw)
    var target=sign(diff)*min(limit,sqrt(2.*accel*abs(diff)))
    var next=move_toward(yaw,target,accel*dt)
    var step=.5*(yaw+next)*dt
    if step*diff>0. and abs(step)>=abs(diff):
        ship.dir=goal
        next=0.
    else:ship.dir=wrapf(ship.dir+step,-PI,PI)
    ship.yaw=next

func helm(dt):
    var move=steer
    var keys=manual_steer()
    if keys.length()>0:move=keys.limit_length()
    if move.length()>.09:
        r.start=true
        var goal=world(move).angle()
        var turn=abs(angle_difference(player.dir,goal))
        if turn>1.55 and not buff("turn"):
            grant("dodge",.43)
            grant("turn",1.7 if 22 in d.team else 3.)
            if 3 in r.legend:grant("fury",1.4)
            if 8 in d.team:grant("pull",1.)
            if 10 in d.team:grant("dash",1.25)
            effect(player.p,"heal","Né!")
        r.straight=r.straight+dt if turn<.18 else 0.
        # A ship answers the helm in about a third of a second and needs room to come about.
        var rate=player.get("turn_rate",1.6 if d.hull==8 else 1.5)-min(.16,player.v.length()*.019)
        turn_ship(player,goal,dt,rate,5.2)
    else:
        r.straight=0.
        player.yaw=player.get("yaw",0.)*exp(-dt*8.5)
        player.dir=wrapf(player.dir+player.yaw*dt,-PI,PI)
    var dir=Vector2.from_angle(player.dir)
    var speed=5.7*(1.+r.stats[3]*.01+level(9)*.05*r.power[9])*(1.32 if r.straight>2 else 1.)*(.5 if buff("slow") else 1.)
    if buff("dash"):speed*=1.5
    var drift=.73
    if r.has("fury"):
        # Wind in the sails: a good eighth faster before it, a shade slower against it.
        r.wind=(PI*.5 if r.zone==1 else r.turn)+.85*sin(r.time*.043)
        var help=dir.dot(Vector2.from_angle(r.wind))
        speed*=1.+(.13*help if help>0. else .05*help)
        r.breeze=lerpf(r.get("breeze",0.),help,1.-exp(-dt*3.))
        if buff("pod"):speed*=1.18
        drift=0.
    else:r.wind=sin(r.time*.076)*PI
    speed*=1.-.17*clampf(abs(player.yaw)/2.4,0.,1.)
    player.v=player.v.lerp((dir*speed+Vector2.from_angle(r.wind)*drift)*move.length(),1-exp(-dt*(4.3 if move.length()>.09 else 3.15)))
    player.p=navigate(player,player.p+player.v*dt)
    if not r.start:return
    if r.trail.size()>0 and r.trail[0][1]<r.time:r.trail.pop_front()
    if player.v.length()>3. and not buff("trail"):
        grant("trail",.16)
        r.path=4 if level(13) else (1 if level(4) else (2 if level(1) else (3 if level(3) else 0)))
        r.trail.append([player.p,r.time+(9.5 if 16 in d.team else 7.5),player.v.length()])
        for i in max(0,r.trail.size()-12):
            if buff("loop") or r.trail[i][0].distance_to(player.p)>1.65:continue
            var poly=PackedVector2Array()
            for j in range(i,r.trail.size()):poly.append(r.trail[j][0])
            if r.has("fury"):call("closed_loop",poly)
            else:
                for e in enemies:
                    if Geometry2D.is_point_in_polygon(e.p,poly):hit(e,350*strength())
            say("Khép vòng" if r.has("fury") else "Khép vòng  •  "+PATHS[r.path])
            r.loops+=1
            gain_charge(25.,"loop")
            grant("loop",5.)
            r.trail.clear()
            break
    if r.has("fury"):return
    if not buff("path"):
        grant("path",.65)
        for e in enemies:
            for mark in r.trail:
                if e.p.distance_to(mark[0])<1.45:
                    if r.path==1:chill(e,.45)
                    hit(e,[9,6,16,22,14][r.path]*strength(),0 if r.path==4 else -1)
                    break


func danger(p,radius,delay,power,ice=false):
    r.zones.append({"p":p,"radius":radius,"end":r.time+delay,"hit":power,"ice":ice})

func boss_move(e,dir):
    var count=e.stage+1
    e.cast47=r.time
    boss_telegraph(e,dir)
    match e.get("zone",r.zone):
        0:
            # Signal a crossing manoeuvre instead of swapping world transforms.
            var guard=null
            var gap=12.
            for ally in enemies:
                if ally.boss or ally.hp<=0 or ally.has("bullion") or ally.role in [7,9]:continue
                var dist=e.p.distance_to(ally.p)
                if dist<gap:
                    guard=ally
                    gap=dist
            if guard:
                var abeam=e.p.direction_to(guard.p).orthogonal()*2.4
                e.cross_to=guard.p+abeam
                guard.cross_to=e.p-abeam
                e.cross_end=r.time+2.7
                guard.cross_end=e.cross_end
            for j in count:danger(player.p+player.v*.33*j,2.5,1.55,45)
        1:
            e.rush=1.4
            e.dir=dir.angle()
            danger(player.p,3.,1.25,55 if player.hp<player.max*.55 else 36)
        2:
            if enemies.size()<16 and enemies.filter(func(o):return o.role==9).size()<2:
                var guard=deploy(9,offshore(6.))
                guard.guardian47=e.id
            for j in count+2:
                var angle=TAU*j/(count+2)
                var point=player.p+Vector2.from_angle(angle)*4.
                danger(point,2.,1.72+j*.127,46)
                r.zones[-1].merge({"arm47":true,"angle47":angle+PI})
        3:
            for j in count+1:danger(player.p+player.v*j*.46,3.,1.6,37,true)
        4:
            for j in count+2:danger(player.p+Vector2.from_angle(rng.randf()*TAU)*rng.randf()*6.,2.45,1.63,53)
        5:
            if not buff("light"):
                r.beacon=constrain(player.p+dir*5.,1.)
                say("Chạm ánh đèn để phá màn sương")
        6:
            player.v+=dir*12.
            danger(player.p+dir*3.,4.,1.47,60)
        7:
            for j in 8:danger(e.p+Vector2.from_angle(j*PI/4.)*(10.-count),2.85,1.69,48)
            danger(e.p,4.,1.7,80)
    if r.block>=10:
        if level(4)>0:danger(player.p,3.,1.8,55,true)
        if level(7)>0 and enemies.size()<17:deploy(2,offshore(9.))
        for i in 8:
            if level(i)>0:fire(e.p,dir.rotated((i-3)*.14),false,25+level(i)*3,i,7.)
        if level(5)>0:danger(player.p,5,2,85)
    var total=6+count*2
    # Reuse the same volley. Two lanes converge ahead of a steady course.
    var crossing=e.stage>0 and r.zone>=2 and r.diff<2 and not r.endless
    var flight=clampf(e.p.distance_to(player.p)/6.4,.38,1.24)
    var ahead=e.p.direction_to(player.p+player.v*flight)
    for j in total:
        var ray=dir.rotated(TAU*j/total+.14)
        var speed=4.6
        if crossing and (j==1 or j==total-1):
            ray=ahead.rotated((.115 if j==1 else -.115)*(1.25 if e.stage==1 else 1.))
            speed=6.4
        fire(e.p,ray,false,26+5*count,-1,speed)

func chill(e,duration):
    if e.boss:
        # A phoenix egg uses ice as its six-second hatch timer.
        if e.get("egg",false) and not e.get("reborn",false):return
        if e.ice>0. or r.time<e.get("thaw_until",0.):return
        duration=minf(duration,3.6)
    e.ice=maxf(e.ice,duration)

func hostile(e,dt):
    if e.hp<=0 or buff("freeze"):return
    if e.role==7 and e.has("dive_to"):
        var u=clampf(1.-(r.timer.get("dive"+str(e.id),r.time)-r.time)/.84,0.,1.)
        e.p=e.dive_from.lerp(e.dive_to,smoothstep(0.,1.,u))
        if u<1.:return
        e.erase("dive_to")
        e.surfaced_at=r.time
        effect(e.p,"splash")
    if e.role==7 and buff("dive"+str(e.id)):return
    if e.ice>0:
        e.ice-=dt*(2. if e.boss else 1.)
        if e.boss and e.ice<=0.:e.thaw_until=r.time+1.85
        if e.ice<=0 and e.get("egg",false) and not e.get("reborn",false):
            e.hp=e.max*.44
            e.reborn=true
        return
    if e.burn>0:
        e.burn-=dt
        if int(e.burn*2)!=int((e.burn+dt)*2):hit(e,6*strength())
        if e.hp<=0:return
    var delta=player.p-e.p
    var distance=delta.length()
    var dir=delta.normalized()
    var side=1 if sin(e.phase)>0 else -1
    if e.boss:
        if not e.has("parts") and e.stage<3 and e.hp<=e.max*[.7,.4,.15][e.stage]:
            e.stage+=1
            e.phase_at=r.time
            grant("boss_guard"+str(e.id),1.8)
            e.reload=.25
            say(Book.BOSSES[r.zone]+"  •  Pha "+str(e.stage+1))
            if e.get("zone",r.zone)==0:deploy(4,offshore(8.))
    var ram=e.role in [2,7] or e.rush>0
    # A great beast circles from the edge of its body, not from its middle.
    var girth=2.1*(e.size-1.08) if e.boss and e.model.begins_with("beast") else 0.
    var wish=dir if ram else dir.rotated(side*clamp((12.+girth-distance)*.245,0.,2.52))
    if not ram:wish=formation(e,dir,distance,side,wish)
    if e.role in [0,4,8] and not ram and distance>4.+girth and distance<8.8+girth:
        wish=dir.orthogonal()*side+dir*clampf((distance-6.-girth)*.28,-.42,.42)
    if not ram and not e.boss and not e.has("bullion") and not r.intro:
        if e.hp<e.max*.24 and not e.has("withdraw_until") and distance<7.:
            e.withdraw_until=r.time+2.65
        if e.get("withdraw_until",0.)>r.time:
            wish=-dir*.88+dir.orthogonal()*.63*side
        elif e.role in [0,4] and distance>8.8 and distance<13. and e.reload<1.45:
            wish=wish.lerp(dir.orthogonal()*side+.17*dir,.64)
        elif e.role==1 and distance>7. and distance<14.:
            var stern=player.p-Vector2.from_angle(player.dir)*4.45
            wish=wish.lerp(e.p.direction_to(stern+dir.orthogonal()*side*3.2),.58)
    if not ram and not e.boss:wish=squadron.steer(self,e,wish)
    if r.has("fury"):wish=call("captain",e,dir,distance,side,wish)
    if e.get("approaching",false):
        if horizon_bounds(0.).has_point(e.p):e.approaching=false
        else:wish=dir
    if e.get("cross_end",0.)>r.time and e.p.distance_to(e.cross_to)>1.:
        wish=e.p.direction_to(e.cross_to)
    if e.has("bullion") and not e.get("approaching",false):
        var away=e.p.normalized()
        wish=(-dir*.68+dir.orthogonal()*side*.75).normalized()
        if maxf(absf(e.p.x),absf(e.p.y))>LIMIT-7.:wish=(-away+away.orthogonal()*side).normalized()
    if e.has("escape_course"):wish=e.escape_course
    if e.get("devour",0)>r.time and player.p.distance_to(e.maw)<8.:
        player.p=navigate(player,player.p.move_toward(e.maw,dt*2.7))
    for i in islands:
        var away=e.p-Vector2(i[0],i[1])
        if e.boss and e.model in WIDE:
            var clearance=away.length()-i[2]
            if clearance<7.:
                wish+=away.normalized()*(1.-smoothstep(3.6,7.,clearance))*1.64
        elif away.length()<i[2]+2.5 and away.dot(wish)<0:wish=away.normalized().rotated(side*1.43)
    for other in enemies:
        if e.id==other.id:continue
        var apart=e.p-other.p
        var gap=(e.size+other.size)*2.25
        if apart.length()<gap:wish+=apart.normalized()
        elif apart.length()<gap+3. and not ram:
            var near=apart+(e.v-other.v)*.72
            if near.length()<gap:wish+=near.normalized()*.56
    if e.get("fend",0.)>r.time and e.rush<=0. and not e.has("shock_at"):wish=wish.normalized()*.5+e.fend_axis*1.3
    if e.has("shock_at"):wish=Vector2.from_angle(e.strike_dir)
    turn_ship(e,wish.angle(),dt,(4. if e.has("shock_at") else .55) if e.rush>0 or e.has("shock_at") else (.95 if e.boss else e.get("helm",1.3)),4.8)
    var speed=2.42 if not ram else 4.15
    if e.rush>0:speed=9.
    if e.role==4:speed=1.7
    if e.has("pace"):speed=e.pace
    if e.has("bullion"):speed=3.4
    if e.has("shock_at"):speed=.8
    if e.get("drag_until",0.)>r.time:speed*=.4
    if e.get("still_until",0.)>r.time:speed*=.1
    if e.get("approaching",false):speed=maxf(speed,7.6 if r.has("fury") else 4.8)
    if e.has("escape_course"):speed=6.2
    if e.get("cross_end",0.)>r.time:speed=maxf(speed,3.65)
    if e.boss:speed=lerpf(speed,10.,smoothstep(15.,25.,distance))
    # A ruling ship is a heavy thing: it comes on slowly. Its charge keeps its old pace.
    if e.boss and not e.model.begins_with("beast") and e.rush<=0 and not e.has("shock_at"):speed*=.7
    if e.boss and e.model=="beast7" and e.rush<=0.:speed*=.72
    if r.curse_id==1:speed*=1.4
    if e.boss and r.block>=4:speed*=1.42
    if not e.model.begins_with("beast") and not ram:speed*=1.-.32*smoothstep(.48,.93,1.-float(e.hp)/e.max)
    speed*=1.+.08*r.diff
    e.v=e.v.lerp(Vector2.from_angle(e.dir)*speed,1.-exp(-dt*(14. if e.rush>0 else 7.)))
    e.rush-=dt
    # Fury voyages have solid hulls and settle contact in fury/hulls.gd.
    if distance<1.63+e.size and not r.has("fury"):
        if player.v.length()>4.2 and not buff("ram"):
            grant("ram",1.)
            grant("dodge",.35)
            hit(e,(235 if 0 in r.secrets else 88)*strength()*(1.7 if 6 in d.team else 1.))
            r.rams+=1
            if r.rams>=30:secret(0)
        else:damage(32)
        e.v-=dir*8.
    e.p=constrain(e.p+e.v*dt,e.size*(3.48 if e.boss and e.model in WIDE else 1.48))
    if e.has("bullion") or e.has("escape_course") or e.get("approaching",false):return
    if not r.intro and not r.has("fury"):archery.volley(self,e,player,dt)
    if e.get("next_gun",0.)<=r.time and e.get("uncork",0)>0 and distance<18.:
        e.uncork-=1
        e.next_gun=r.time+.164
        var gun=battery.port(battery.ORDER[e.uncork],signf(dir.rotated(-e.dir).y))
        var muzzle=e.p+gun.rotated(e.dir)*e.size
        var heading=Vector2.from_angle(e.aim_dir) if e.has("aim_dir") else muzzle.direction_to(player.p+player.v*.46)
        var aim=heading.rotated((e.uncork-(e.broad_count-1)*.5)*.21+.096*(battery.random_unit(self)-.5))
        fire(e.p,aim,false,call("shell_power") if r.has("fury") else 18+r.diff*7+r.zone*2,-1,6.,null,muzzle)
    e.reload-=dt
    if distance>17. or e.reload>0:return
    if r.has("fury") and not call("cleared_to_fire",e,dir,distance):return
    e.reload=rng.randf_range(3.7,5.5)-.46*e.stage-.38*r.diff
    if not e.boss and battery.complement(self,e).x>0:e.reload+=1.2
    if r.has("fury"):e.reload*=.98 if r.stop<3 else (.70 if r.stop<10 else .74)
    if e.boss:
        boss_move(e,dir)
        if not r.has("fury"):
            e.broad_count=battery.complement(self,e).x
            e.uncork=e.broad_count
            e.next_gun=r.time+.56
    else:
        match e.role:
            2,7:
                if e.role==2 and r.has("fury"):
                    call("wind_charge",e,1.)
                    return
                if e.role==7:
                    grant("dive"+str(e.id),.84)
                    e.dive_from=e.p
                    e.dive_to=constrain(player.p-dir*3.5,1.)
                    effect(e.p,"skim")
                e.rush=.94
                danger(player.p,1.98,1.,32)
            3,9:
                danger(player.p+player.v*.42,2.6,1.53,39)
                if e.role==9:
                    e.cast47=r.time
                    r.zones[-1].merge({"arm47":true,"angle47":dir.angle()})
            5:
                for ally in enemies:
                    if ally.hp>0 and e.p.distance_to(ally.p)<8.:ally.hp=min(ally.max,ally.hp+25)
                effect(e.p,"heal","+25")
            6:
                if enemies.size()<16:deploy(1,e.p+dir*2)
            _:
                e.broad_count=battery.complement(self,e).x+int(r.has("fury") and r.stop>9)
                e.uncork=e.broad_count
                e.next_gun=e.get("aim_at",r.time)

func event_at(id,p):
    r.event={"id":id,"p":p,"end":r.time+48.,"hold":0.,"stage":0,"defenders":[],"dest":offshore(13.)}
    say(objective(id)+"  •  Theo dấu vàng")

func contact():
    var options=[0,2,3,4,5,6,7,9,10]
    var available=[]
    for id in options:
        if not id in r.chains:available.append(id)
    if available.is_empty():
        r.chains.clear()
        available=options
    var id=available[rng.randi()%available.size()]
    r.chains.append(id)
    event_at(id,offshore(11.))

func encounter(dt):
    if r.has("beacon") and r.beacon.distance_to(player.p)<2.:
        grant("light",12.)
        r.timer.erase("mist")
        r.erase("beacon")
    if r.event.is_empty():
        if r.hunt:return
        if r.endless and r.time>=r.next:
            contact()
            r.next=r.time+90.
        elif r.time>=r.next and r.events<r.eventcap and not r.boss:
            contact()
            r.events+=1
            r.next+=r.limit*.74/r.eventcap
        return
    var ev=r.event
    ev.merge({"stage":0,"defenders":[],"dest":Vector2.ZERO})
    if r.time>ev.end:
        say("Đã bỏ lỡ  •  "+EVENTS[ev.id])
        r.event={}
        return
    if ev.defenders:
        for e in enemies:
            if e.id in ev.defenders and e.hp>0:return
        ev.defenders.clear()
        ev.stage=9
    if player.p.distance_to(ev.p)>3.3 and ev.stage!=9:
        if ev.id==3:ev.hold=max(0.,ev.hold-dt*.5)
        return
    ev.hold+=dt
    match ev.id:
        0:
            event_at(1,offshore(12.))
            grant("pull",2.)
            return
        1,3,10:
            if ev.id==3 and ev.hold<4:return
            if ev.stage==0:
                ev.stage=1
                for j in 3:ev.defenders.append(deploy(2 if j<2 else 3,offshore(8.)).id)
                say("Đánh lui đội canh giữ!")
                return
            if ev.id==3:
                r.fort=ev.p
                grant("counter",6.)
            if ev.id==10:grant("fury",17.)
        2:
            if ev.stage<2:
                ev.stage+=1
                ev.p=offshore(8.)
                ev.end+=12.
                deploy(9,offshore(7.))
                say("Đã phá %d / 3 phong ấn"%ev.stage)
                return
            if ev.stage==2:
                ev.stage=3
                var tentacle=deploy(9,offshore(6.))
                tentacle.size=.96
                tentacle.hp*=3
                tentacle.max=tentacle.hp
                ev.defenders.append(tentacle.id)
                say("Hạ xúc tu Kraken")
                return
        4:
            if ev.hold<9:
                ev.p=constrain(ev.p.move_toward(ev.dest,dt*1.85),1.)
                if ev.stage<int(ev.hold/3.)+1:
                    ev.stage+=1
                    deploy(2,offshore(7.))
                return
            heal(45)
        7:
            event_at(8,offshore(13.))
            return
        8:
            event_at(11,offshore(10.))
            grant("shield",3.)
            return
        11:
            r.gold+=80
            grant("pull",5.)
    r.event={}
    r.gold+=40+int(19 in d.team)*40
    r.done+=1
    if not ev.id in d.log:d.log.append(ev.id)
    if ev.id in [5,6,9]:
        r.shop=ev.id
        phase("shop")
    else:
        drop(player.p,7)
        say("Hoàn tất   •   "+EVENTS[ev.id])

func trade(i):
    if i==1:
        if r.shop==5:
            grant("shield",14.)
            heal(60)
        elif r.shop==9:
            r.redraw+=1
            r.gold+=35
        elif r.gold>=30:
            r.gold-=30
            r.safe=min(r.safe,r.gold)
            heal(130)
    elif i==2:
        if r.shop==5:
            player.hp=max(1,player.hp-int(player.max*.22))
            r.bonus+=22
        elif r.shop==9:
            r.gold+=120
            for j in 3:deploy(7,offshore(7.))
        else:
            r.gold+=65
            deploy(8,offshore(9.))
    phase("play")

func schedule():
    if r.hunt and not r.boss and r.tracks:
        if r.tracks[0].distance_to(player.p)<2.7:
            r.tracks.pop_front()
            r.clues+=1
            r.gold+=36
            r.xp+=22
            grant("fury",10.)
            deploy(8,offshore(9.))
            say("Dấu vết %d / 3   •   Trùm giảm %d%% máu"%[r.clues,14*r.clues])
    if r.endless:
        r.extra=r.time-r.origin
        if r.curse_id==2:grant("mist",.5)
        if r.block>0 and not buff("curse"):
            grant("curse",max(8.,23.-r.block))
            grant("slow",2.8)
            danger(player.p,3.6,1.65,35+r.block*2,r.curse_id==5)
            if r.curse_id==4:
                for j in 4:danger(offshore(6.),3.,2.,46)
        if r.extra>=300*(r.block+1):
            r.block+=1
            r.curse+=1
            r.curse_id=(r.curse-1)%CURSES.size()
            r.gold+=250*r.block
            r.zone=(r.zone+1)%8
            for old in enemies.duplicate():
                if old.boss and enemies.size()>18:enemies.erase(old)
            for j in (2 if r.block>=2 else 1):deploy(8,offshore(12.),true)
            say("Lời nguyền %d   •   +%d vàng"%[r.block,250*r.block])
            if r.block>=3:
                for a in islands:a[2]*=.92
        if r.block>=6 and not buff("disaster"):
            grant("disaster",5.)
            danger(player.p,4,2.,78,true)
    elif r.time>=r.limit and not r.boss and not r.intro:
        r.boss=true
        r.tracks=[]
        deploy(8,offshore(11.),true)
        say(Book.BOSSES[r.zone])
    if r.intro:return
    if r.endless and r.block>=8 and not buff("fleet"):
        grant("fleet",35.)
        for j in 3:
            if enemies.size()<19:deploy(8,offshore())
        say("Hạm đội huyền thoại")
    for ship in enemies.duplicate():
        if ship.has("bullion") and r.time>=ship.bullion:
            ship.erase("bullion")
            if not ship.has("escape_course"):
                ship.escape_course=ship.p.direction_to(Vector2.ZERO)
                if ship.escape_course==Vector2.ZERO:ship.escape_course=Vector2.UP
                ship.approaching=false
        if ship.has("escape_course") and not horizon_bounds(1.1).has_point(ship.p):enemies.erase(ship)
    var easing=not r.endless and not r.boss and (r.time<r.relief or r.limit-r.time<9.)
    if r.time>=r.ambush and (not r.boss or r.endless) and not easing:
        for tag in r.timer.keys():
            if not buff(tag):r.timer.erase(tag)
        r.ambush=r.time+rng.randf_range(28.,41.)
        var p=offshore(12.)
        var side=player.p.direction_to(p).orthogonal()
        var cargo_run=r.n>=1 and not r.hunt and enemies.size()<=15 and r.time>=55. and r.get("last_cargo",-1)!=r.block and (r.endless or r.limit-r.time>46.)
        for j in range(-1,2):
            if enemies.size()<18:
                var e=deploy(3 if j==0 else 2,constrain(p+side*j*3.5,1.))
                e.reload=.7
                if j==0 and cargo_run:
                    r.last_cargo=r.block
                    e.bullion=r.time+45.
                    e.model="admiral"
                    e.size=.7
                    e.max=ceili(e.max*3.2)
                    e.hp=e.max
                    e.dir=e.p.direction_to(player.p).angle()
                    say("Tàu chở vàng   ·   Hạ trong 45 giây")
                elif j==0:
                    e.magazine=r.time+8.+maxf(0.,e.p.distance_to(player.p)-14.)/4.8
                    if not r.convoys:say("Bắn tàu chở thuốc súng để phá đội hình")
        if r.time>=90:
            for j in range(2+min(4,r.zone)):
                danger(player.p+side*j*2.2,1.95,1.8+.12*j,24+r.diff*5,r.zone==3)
    if d.relic==3 and not buff("relic_ice"):
        grant("relic_ice",14.)
        grant("freeze",1.5)
    if r.time>=r.limit*.52 and not r.mini:
        r.mini=true
        deploy(8,offshore(10.))
        say("Tinh anh xuất hiện")
    if not easing and r.time>=r.spawn and enemies.size()<min(19,7+r.zone+int(r.time/60.)) and (not r.boss or r.endless or enemies.size()<5):
        r.spawn=r.time+max(1.28,4.78-r.time*.006-r.diff*.34-r.curse*.16)*(0.63 if r.pact==2 else 1.)
        var pos=offshore()
        var role=rng.randi()%min(8,3+r.zone+int(r.time/60.))
        deploy(4 if r.block>=8 else role,pos)
        if r.time>50. and rng.randf()<.32:
            if r.zone>=2 and r.diff==0 and not r.hunt and not r.boss and not r.endless and r.time>140. and enemies.size()<8 and r.pressure<.62:
                # Split the existing escorts across two bearings instead of feeding
                # every ship to the same area attack. Leave an open escape route.
                var heading=player.p.direction_to(pos)
                for side in [-1,1]:
                    var flank=constrain(player.p+heading.rotated(side*1.84)*12.,1.6)
                    if flank.distance_to(player.p)<9.:flank=offshore(12.)
                    var escort=deploy(1 if side<0 else 0,flank)
                    escort.reload=1.6 if side<0 else 2.45
            else:
                for s in [-1,1]:deploy(1,constrain(pos+Vector2(2.7*s,-1),1.))
    var mark=min(3,int(r.time/180.))
    if mark>r.bank and not r.endless:
        r.bank=mark
        r.safe=r.gold
        say("Rương "+["","đồng","bạc","vàng"][mark]+"   •   Đã giữ "+str(r.safe)+" vàng")


func finish(won):
    if mode in ["result","victory"]:return
    sample_track(true)
    if r.intro:
        d.intro=true
        d.gold+=100
        d.gem+=10
        result=["Quà khởi hành   •   100 vàng   •   10 KC","Đổi hướng để né đạn và thu chiến lợi phẩm"]
    elif r.endless:
        var gold=r.gold if won else int(r.gold*.5)
        d.gold+=gold
        d.kills+=r.kills-r.bankkills
        book.log_run(r)
        d.record=max(d.record,int(r.extra))
        d.records.append(int(r.extra))
        d.records.sort()
        if d.records.size()>5:d.records.pop_front()
        d.gem+=r.block*5
        result=book.report(r,gold,r.block*5,0,0,"Kỷ lục Vô tận   •   %d giây"%d.record)
    else:result=book.settle(r,won)
    r.won=won
    if won and not r.hunt and not r.endless and not r.intro and d.clear>=10 and r.n%10==9:
        r.report=result
        phase("victory")
    else:
        phase("result")
        persist()

func endless():
    if mode!="victory":return
    r.endless=true
    r.won=false
    r.origin=r.time
    r.gold=0
    r.safe=0
    r.bankkills=r.kills
    begin_track()
    player.hp=player.max
    grant("shield",5.)
    shots.clear()
    r.zones.clear()
    phase("play")

func fight(dt):
    helm(dt)
    if not r.start:return
    for ship in enemies:battery.drift(self,ship,dt)
    r.time+=dt
    sample_track()
    r.clean+=dt
    if r.clean>=180:secret(1)
    funnel=max(0.,funnel-dt)
    if funnel>0.:r.funnel_age=r.get("funnel_age",.35)+dt
    storm=move_toward(storm,.92 if r.zone in [2,5,7] or r.block>=6 or level(14)>0 else .0,dt*.38)
    r.pressure=max(0.,r.pressure-dt*.038)
    if not r.intro and not r.endless and not r.boss and r.time>=r.next_relief:
        if r.pressure>=.94 or r.limit-r.time<=6.:
            r.relief=r.time+5.5
            r.next_relief=r.time+35.
            r.pressure=0.
    schedule()
    squadron.plan(self)
    weather(dt)
    bastions.update(self,dt)
    weapons(dt)
    for e in enemies.duplicate():hostile(e,dt)
    projectiles(dt)
    if not r.intro:bombard(dt)
    salvage(dt)
    var alive=false
    for e in enemies.duplicate():
        if e.hp<=0:enemies.erase(e)
        elif e.boss:alive=true
    if r.intro and r.time<8. and r.kills>=2 and not enemies:
        var target=deploy(1,offshore(11.))
        target.hp=target.max
    if player.hp<=0:
        if r.revived or r.intro:finish(r.intro)
        else:phase("revive")
    elif (r.boss and not alive and not r.endless) or (r.intro and (r.time>=25 or (r.time>=8. and not enemies and r.level>=2))):finish(true)
    elif r.get("offer",false):
        r.offer=false
        phase("pact")
    elif r.xp>=need():
        r.xp-=need()
        r.level+=1
        draw_cards()
    else:encounter(dt)


# Names and effects are indexed by the weapon slot, then the selected path.
const PATH_NAMES=[
    ["Đạn cháy","Đạn sét","Đạn xuyên hồn"],["Đánh kép","Cầu sét","Sét hồi lưu"],
    ["Loạt ba","Đầu đạn nặng","Mưa tàn lửa"],["Mìn kép","Mìn từ tính","Mìn băng"],
    ["Tê cóng","Kính băng","Bão tuyết"],["Hai tâm gió","Siêu bão","Bão điện"],
    ["Sóng đôi","Sóng hộ mệnh","Sóng nghiền"],["Song hạm","Tàu cứu thương","Tàu bắn tỉa"]]
const PATH_DESC=[
    ["Đốt cháy","Lan giữa các tàu","Xuyên nhiều mục tiêu"],["Giật thêm mục tiêu đầu","Nối thêm 3 tàu","Hồi nhanh theo chuỗi"],
    ["Nổ thêm hai bên","Sát thương gấp đôi","Thiêu đốt cả vùng"],["Thả hai bên mạn","Tự đuổi theo địch","Nổ đóng băng"],
    ["Đóng băng lâu hơn","Tạo lá chắn ngắn","Tăng bán kính"],["Thêm một vùng hút","Hút mạnh, kéo dài","Sét trong tâm bão"],
    ["Đánh thêm lần hai","Xóa đạn gần tàu","Đẩy xa và tăng lực"],["Thêm một tàu","Hồi máu mỗi loạt","Đạn xuyên mạnh"]]
const RECIPES=["Dầu lửa","Lôi vũ","Phá băng","Mìn xoáy","Sóng băng","Bão lửa","Vòng sấm","Đội cứu nạn"]
const CONDITIONS=[[13,2],[14,1],[4,0],[3,5],[6,4],[2,5],[1,5],[7,12]]
const SIGNS=["Đánh chéo mạn","Đánh hơi máu","Xúc tu trồi lên","Băng vỡ","Vòng lửa","Màn sương","Nghịch lưu","Nuốt chửng","Mai đảo","Lưới gai","Đuôi sao","Nhật thực","Hàng pháo đều","Chiếc nhíp","Bầy phác thảo","Thước và bút"]
# Rulers that lie broad on the water and keep further off the land.
const WIDE=["beast1","beast4","beast6","beast7","beast8","beast9","beast10","beast11","beast12"]
const CHAPTERS=["Pháo đài ven bờ","Đàn cá mập","Giông sét","Băng trôi","Mưa dung nham","Sương ma","Xoáy ngầm","Vết nứt"]
const CURSES=["Nước xiết","Bầy săn mồi","Sương ăn mòn","Lời nguyền máu","Tàn lửa","Băng đen"]
const LINKS=["Tín hiệu cầu cứu","Hải đồ thất lạc","Mảnh ấn","Cờ tiền đồn","Đoàn di tản","Lời thề","Phiên chợ"]
const RIDDLES=["Đâm 30 lần","Tránh sát thương 3 phút","Hạ 100 tàu bằng lửa","Hộ vệ bắn 75 loạt","Hạ trùm khi máu dưới 5%"]

func initialize_voyage():
    r.merge({"loops":0,"buoys":[],"zones_next":19.,"tide":10.,"chains":[],"flow":Vector2.ZERO,
        "curse_id":-1,"crew_next":6.,"hazards":[],"trigger":0.,"badges":[],"signals":[],"captured":0,
        "side":0,"extra_vortex":null,"embers":[],"wave_echo":null,"fog":false,"healed":false,
        "choice":-1,"elite":false,"crew_saved":false,"weak":[],"evo":[],"minor":0})
    r.legend=[]
    for x in d.bag:
        if x.tier==5 and x.id in d.wear:r.legend.append(x.slot)
    r.clues=0
    r.tracks=[]
    if r.hunt:
        for j in 3:
            var bearing=TAU*j/3.+r.turn
            r.tracks.append(constrain(Vector2.from_angle(bearing)*(12.+j*3.),1.5))
    if r.intro:return
    if 1 in r.legend:grant("shield",15.)
    if 4 in r.legend:r.redraw+=2
    if 0 in d.team:r.lv[0]=max(2,level(0))
    if 3 in d.team:r.lv[4]=max(1,level(4))
    if 5 in d.team:r.lv[1]=max(1,level(1))
    if 17 in d.team:r.lv[5]=max(1,level(5))
    if 4 in d.team:r.redraw+=1
    if 7 in d.team:r.seal+=1

func branch_of(id):
    return r.branch.get(id,-1)

func combo(i):
    return level(CONDITIONS[i][0])>0 and level(CONDITIONS[i][1])>0

func register_cards():
    for i in 8:
        if combo(i) and not i in r.badges:
            r.badges.append(i)
            if not i in d.combinations:d.combinations.append(i)
            say("Kết hợp  •  "+RECIPES[i])
        if evolved(i) and not i in r.evo:
            r.evo.append(i)
            if not i in d.evolutions:d.evolutions.append(i)
            say("Tiến hóa  •  "+EVO[i])

func ally_count():
    return min(3,1+int(r.pact==1 or evolved(7))+int(branch_of(7)==0))

func signal_wave(center,radius,color):
    r.signals.append([center,radius,color,r.time+.62])

func weather(dt):
    if r.intro:return
    for pulse in r.signals.duplicate():
        if pulse[3]<=r.time:r.signals.erase(pulse)
    r.flow=Vector2.ZERO
    var law=r.n%10
    r.fog=law==5 and fmod(r.time,33.)<12.
    if law==1:r.flow=Vector2.from_angle(r.time*.62)*1.65
    if law==7:r.flow=Vector2(1.9*sin(.27*r.time),1.5*cos(.27*r.time))
    if r.curse_id==0:r.flow+=Vector2.from_angle(r.wind)*1.65
    if law==8 and r.time>r.limit*.27 and not r.elite:
        r.elite=true
        deploy(8,offshore(9.))
    if r.diff and r.zone and r.time>=r.limit*.3 and not buff("sniper"):
        grant("sniper",max(7.,23.-r.zone-3*r.diff))
        var p=offshore(11.)
        var aim=p.direction_to(player.p+player.v*.57)
        for j in range(-r.diff,r.diff+1):fire(p,aim.rotated(.19*j),false,25+r.zone*3,-1,7.)
        danger(player.p+player.v*.43,2.+.16*r.zone,1.8,42+r.zone*3)
    if r.time>=r.zones_next:
        r.zones_next=r.time+max(11.,28.-r.zone*1.3-r.diff*3)
        var front=Vector2.from_angle(player.dir)
        if law==2 and enemies.size()<15:
            var p=offshore(12.)
            for j in [-1,1]:deploy(2,constrain(p+front.orthogonal()*j*3.,1.))
            deploy(3,p)
        if law==3 and enemies.size()<16:deploy(5,offshore(11.))
        if law==6 and enemies.size()<16:deploy(4,offshore(10.))
        if law==4:
            for j in [-1,0,1]:r.hazards.append([constrain(player.p+front*7.+front.orthogonal()*3*j,.6),r.time+13.])
        match r.zone:
            0:
                if r.n>0:danger(player.p+player.v*.6,2.45,2.,32)
            1:
                if enemies.size()<16:deploy(7,offshore(9.))
            2:
                for j in 3:danger(player.p+front*j*2.7,2.,1.4+j*.38,48)
            3:
                for j in [-1,1]:danger(player.p+front.orthogonal()*j*3,3.3,1.8,32,true)
            4:
                for j in 4:danger(offshore(5.),2.8,1.45+j*.34,55)
            5:grant("mist",9.)
            6:r.extra_vortex=[offshore(7.),r.time+5.,true,r.time]
            7:
                for j in range(-2,3):danger(player.p+front.orthogonal()*j*3.,1.91,1.9,62)
    if r.extra_vortex!=null:
        var whirl=r.extra_vortex
        if whirl[1]<=r.time:r.extra_vortex=null
        elif whirl[2]:
            if player.p.distance_to(whirl[0])<8.:
                r.flow+=player.p.direction_to(whirl[0]).rotated(-.53)*2.7
                if player.p.distance_to(whirl[0])<1.5:damage(28)
        else:
            var tick=not buff("twin")
            if tick:grant("twin",.45)
            for e in enemies:
                if e.p.distance_to(whirl[0])<5:
                    entrain(e,whirl[0],dt,.92)
                    if tick:hit(e,32*strength())
    for hazard in r.hazards.duplicate():
        hazard[0]+=Vector2.from_angle(r.wind)*dt*.62
        if player.p.distance_to(hazard[0])<1.85:
            danger(hazard[0],2.7,.7,58)
            if hazard.size()>2:r.zones[-1].merge({"arm47":true,"angle47":hazard[0].direction_to(player.p).angle()})
            r.hazards.erase(hazard)
        elif hazard[1]<=r.time:r.hazards.erase(hazard)
    if r.flow!=Vector2.ZERO:player.p=navigate(player,player.p+r.flow*dt)
    if r.wave_echo!=null and r.wave_echo[1]<=r.time:
        area(r.wave_echo[0],10.,r.wave_echo[2])
        signal_wave(r.wave_echo[0],10.,"99efff")
        r.wave_echo=null
    for ember in r.embers.duplicate():
        if ember[1]<=r.time:r.embers.erase(ember)
        elif ember[2]<=r.time:
            ember[2]+=1.
            for e in enemies:
                if e.p.distance_to(ember[0])<4.:hit(e,ember[3],0)
    if d.team:
        if 14 in d.team and player.hp<=player.max*.25 and not r.crew_saved:
            grant("shield",4.)
            r.crew_saved=true
        if 11 in d.team and not buff("crew_wave"):
            grant("crew_wave",15.)
            signal_wave(player.p,8.,"65f1ff")
            area(player.p,8.,48*strength())
        if 12 in d.team and not buff("crew_gun"):
            var foe=near(player.p,16.)
            if foe:
                grant("crew_gun",8.)
                for j in [-1,0,1]:fire(player.p,player.p.direction_to(foe.p).rotated(j*.14),true,24*strength())
        if 20 in d.team and not buff("crew_pull"):
            grant("crew_pull",22.)
            grant("pull",2.)

func formation(e,dir,distance,side,base):
    if e.boss:
        if e.get("zone",r.zone)==1 and player.hp<player.max*.6:return dir
        if e.get("zone",r.zone)==7 and distance>8:return dir
        return base
    if e.role==2 and distance>7 and e.rush<=0:
        return e.p.direction_to(player.p+player.v*.72+dir.orthogonal()*side*3.8)
    if e.role==5:
        var wounded=null
        var least=1.
        for ally in enemies:
            if ally.id!=e.id and ally.hp>0 and ally.hp/float(ally.max)<least:
                least=ally.hp/float(ally.max)
                wounded=ally
        if wounded:
            var anchor=wounded.p+player.p.direction_to(wounded.p)*4.
            return e.p.direction_to(anchor)
        return dir.rotated(side*1.72)
    if e.role==4 and distance>5.:
        var guarded=null
        for ally in enemies:
            if ally.boss or ally.role in [3,5,6]:
                guarded=ally
                break
        if guarded:return e.p.direction_to(guarded.p.lerp(player.p,.43))
    if e.role in [1,3,6] and distance<7.:return -dir.rotated(side*.45)
    if e.role==1 and distance>13.:return dir.rotated(side*.55)
    return base

func boss_telegraph(e,dir):
    var zone=e.get("zone",r.zone)
    var stage=e.stage
    var pivot=player.p
    e.weak_until=r.time+2.35
    e.weak_angle=dir.angle()+PI
    e.sign=SIGNS[zone]
    match zone:
        0:
            for k in [-1,1]:
                var p=e.p+dir.orthogonal()*k*2.
                for j in 3:fire(p,dir.rotated((j-1)*.075),false,28,-1,5.5)
        1:
            var aim=e.p.direction_to(pivot+player.v*.45)
            e.dir=aim.angle()
            e.rush=1.65
            for j in 4:danger(e.p+aim*(3.+3*j),1.45,.75+j*.31,41)
        2:
            var barbs=2+int(stage>=2)
            for j in barbs:
                var p=pivot+Vector2.from_angle(TAU*j/barbs+r.time)*6.
                r.hazards.append([p,r.time+3.7,true,e.id])
        3:
            for j in [-2,-1,1,2]:danger(pivot+dir.orthogonal()*j*2.8,1.62,1.65,43,true)
        4:
            r.embers.append([e.p,r.time+4.,r.time+1.,0.])
            for j in range(4+stage):
                var angle=TAU*j/(4+stage)+r.time
                fire(e.p,Vector2.from_angle(angle),false,47,0,7.)
        5:grant("mist",6.)
        6:r.extra_vortex=[constrain(pivot+dir*2.,1.),r.time+4.,true,r.time]
        7:
            e.maw=pivot
            e.devour=r.time+2.6
            danger(pivot,4.65,2.6,95)
    if r.block>=4:
        for k in [-1,1]:danger(pivot+dir.orthogonal()*4*k,2.8,2.1,65,true)

func objective(id):
    return ["Cứu thuyền","Theo hải đồ","Phá đủ ba ấn","Giữ vị trí 4 giây","Đi kèm 9 giây","Đền nước","Thương nhân","Nhặt thư mật","Dẫn đường","Xác tàu","Tháp tín hiệu","Khai quật"][id]




# Route samples are bounded even in an endless run. All archive data stays local.
func begin_track():
    var land=[]
    for a in islands:land.append(Vector3(a[0],a[1],a[2]))
    r.track={"extent":LIMIT,"types":islands.map(func(a):return a[3]),"land":land,"points":[player.p],"sinks":{},"elapsed":0.,"kills":0,
        "next":r.time+1.2,"step":1.2,"stage":r.n,"endless":r.endless,"hunt":r.hunt,"start":r.time}

func sample_track(final_sample=false):
    if r.intro:return
    var track=r.track
    if not final_sample and r.time<track.next:return
    track.next=r.time+track.step
    if final_sample:
        track.types=islands.map(func(a):return a[3])
        for site in r.sites:
            if site.index>=0 and site.index<track.types.size():
                track.types[site.index]=site.kind if site.hp>0 else "ruins"
    track.elapsed=r.time-track.start
    track.kills=r.kills-r.bankkills
    if track.points[-1].distance_squared_to(player.p)<.09:return
    if track.points.size()>=480:
        track.points=track.points.slice(0,480,2)
        track.step*=2.
    track.points.append(player.p)

