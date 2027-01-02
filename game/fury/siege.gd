extends "res://bastions.gd"
# The siege: one great fortress, torn down part by part (tools/fort.py builds it, art/fort.json tells where things stand).
# It takes the place of bastions.gd for that voyage, so the old walls of the coast know nothing about it.
# A part is an ordinary target in g.enemies with "fort" set: one bar, hurt by anything, no side and no moment that matters.
# Only one part stands in g.enemies at a time. Every attack lays its mark first (shapes of fury/kings.gd, circles of combat.gd).
const NAMES=["Thành Đá Vàng","Thành Băng Giá","Thành Hắc Hỏa"]
const STORY=["Ba mươi khẩu pháo canh cửa vịnh","Tường đá ướp trong băng trăm năm","Lò rèn của biển lửa chưa bao giờ tắt"]
const GATES=[20,50,80]      # stages won before each one opens
const LEVELS=[22,50,80]
const SEAS=[1,3,4]
const GEMS=[10,15,25]       # the first time
const SPOILS=[90,150,240]   # gold, every time
const TIME=240.
const ENTER=4.4             # the entrance: haze, name card, then the guns
const END=7.6               # from the last spark to the victory screen
const AT=Vector2(0.,-12.)   # where the quay before the gate lies
const LIFE=[86.,205.,110.]
const FIERCE=[2.8,2.6,2.5]   # how hard every blow lands here
# key, name, target point, half size of what shells meet, how far the target follows the ship along the wall, height, share of LIFE
const PARTS=[
    {"key":"tw","name":"Tháp súng cối","p":Vector2(-11.6,2.9),"box":Rect2(-13.7,.8,4.2,4.2),"slide":0.,"h":3.9,"hp":.8,"act":0},
    {"key":"te","name":"Tháp đại pháo","p":Vector2(11.6,2.9),"box":Rect2(9.5,.8,4.2,4.2),"slide":0.,"h":3.9,"hp":.8,"act":0},
    {"key":"lw","name":"Lũy pháo phía tây","p":Vector2(-7.2,-1.1),"box":Rect2(-11.2,-2.8,7.9,2.),"slide":3.2,"h":2.1,"hp":1.,"act":1},
    {"key":"rw","name":"Lũy pháo phía đông","p":Vector2(7.2,-1.1),"box":Rect2(3.3,-2.8,7.9,2.),"slide":3.2,"h":2.1,"hp":1.,"act":1},
    {"key":"gt","name":"Cổng thành","p":Vector2(0.,-.6),"box":Rect2(-3.7,-2.6,7.4,2.9),"slide":1.9,"h":2.6,"hp":1.1,"act":2},
    {"key":"kp","name":"Thành chính","p":Vector2(0.,-2.4),"box":Rect2(-5.6,-12.,11.2,4.8),"slide":2.2,"h":7.6,"hp":1.45,"act":3},
    {"key":"mg","name":"Kho thuốc súng","p":Vector2(0.,-2.4),"box":Rect2(-5.2,-11.,10.4,4.2),"slide":2.2,"h":5.2,"hp":.38,"act":3}]
const ACTS=["Phá hai tháp canh","Phá hai lũy pháo","Phá cổng thành","Phá thành chính"]
# What the fortress answers with while a part stands. Everything here leaves a way out.
const SCRIPTS=[["mortars","culverin","boom"],["culverin","fork","boom"],["sweep","sally","sweep","mortars_wall"],["sweep","kegs","sweep","crossfire"],
    ["kegs","boom","sally","kegs","fork_gate"],["rain","crossfire","sally","mortars_keep","fork_keep"],["debris","shock","debris"]]
const HINTS={"mortars":"Rời các vòng đỏ","culverin":"Lái ngang khỏi vệt đỏ","boom":"Xích sắp nổi lên  ·  Tránh vệt đỏ","sweep":"Loạt pháo quét ngang  ·  Lái ngược chiều quét",
    "kegs":"Thùng lửa lăn ra  ·  Luồn giữa các vệt","rain":"Thoát qua khe hở","shock":"Lọt qua khe hở"}
const GUESTS=[["gun","miner","raid"],["whaler","gun","mortar"],["mortar","ray","miner"]]
const REST=[2.1,1.75,1.45]
const Shade=preload("res://fort.gdshader")
var air=preload("res://fury/siege_air.gd").new()
static var plans={}
var id=0
var deck=null        # root node of the fortress
var bits={}          # piece -> {node, home, state}
var mats={}          # family -> material
var guns={}          # multimesh of the wall guns and two great guns
var guard=null
var men=[]
var stones=null      # five shapes of broken stone
var chips=[]
var logs=null
var cost=0      # microseconds of the last step, the longest and the sum, for tools/siege_test.gd
var peak=0
var spent=0
var steps=0

static func plan(n):
    if plans.is_empty():plans=JSON.parse_string(FileAccess.get_file_as_string("res://art/fort.json"))
    return plans[str(n)]
static func is_kind(kind):return str(kind).begins_with("fort")
func on(g):return is_kind(g.run_type) and g.mode!="home"
static func open(story,n):return story!=null and story.cleared>=GATES[n]
func here(p):return AT+p
func war(g):return g.r.get("siege",{})
func part(g):return PARTS[mini(war(g).at,PARTS.size()-1)]
func target_of(g):
    for e in g.enemies:
        if e.has("fort") and e.hp>0:return e
    return null

# --- the coast: nothing of the old walls ---------------------------------------
func chart(g):
    g.r.sites=[]

func shores(g):
    id=clampi(str(g.run_type).to_int(),0,2)
    g.islands.clear()
    g.islands.append([AT.x,AT.y,.4,"fort"])

func update(_g,_dt):pass
func target(_g,_origin,_reach):return null
func splash(_g,_point,_radius,_power):pass
func damage(_g,_site,_power,_point,_axis):pass

# The arms of the bay close it on three sides. The open sea to the south is as far as a captain goes before he turns his back on a fight.
func hold(g,p,room):
    var south=AT.y+27.-room
    if p.y>south and g.player!=null and g.r.get("start",false) and p.distance_to(g.player.p)<4. and g.r.time>g.r.get("turn_told",-9.):
        g.r.turn_told=g.r.time+9.
        g.say("Quay lại  ·  Pháo đài ở phía bắc")
    p.y=minf(p.y,south)
    # Behind the walls there is rock.
    if p.y<AT.y-.4 and absf(p.x)<25.:p.y=AT.y+.6+room
    return p

# Patrols come round the arms of the bay, never over the land.
func way_in(g,p):
    var side=1. if p.x>g.player.p.x else -1.
    if absf(g.player.p.x+side*15.)>25.:side=-side
    return g.constrain(Vector2(g.player.p.x+side*15.,clampf(p.y,AT.y+8.,AT.y+24.)),1.6)

# --- a siege begins ------------------------------------------------------------
func begin(g):
    var r=g.r
    r.siege={"at":0,"down":[],"next":INF,"step":0,"todo":[],"stand":r.time,"seen":{},"rollers":[],"chain":{},"wake":0.,"fallen":{}}
    r.limit=TIME
    r.prize_at=INF
    r.next_wave=INF
    r.sea_at=INF
    r.level_foe=LEVELS[id]
    r.fierce=FIERCE[id]
    g.player.p=here(Vector2(0.,18.5))
    g.player.dir=-.35
    g.enemies.clear()
    g.dock.goals.see("fort%d"%id)

func muster(g):
    var r=g.r
    var spec=part(g)
    var e=g.boat(here(spec.p),PI*.5,"beast_fort",1.4,roundi(LIFE[id]*spec.hp*pow(1.35,g.rank_foe())),0)
    e.merge({"fort":r.siege.at,"level":g.level_foe(),"manifest":r.siege.at%4,"until_fall":false,"born":r.time})
    g.enemies.append(e)
    r.siege.life=e.max
    return e

# Same place, same shape, whatever the ship's tricks try to do to it.
func anchor(g,e):
    var spec=PARTS[e.fort]
    var x=clampf(g.player.p.x-AT.x,spec.p.x-spec.slide,spec.p.x+spec.slide)
    e.p=here(Vector2(x,spec.p.y))
    e.v=Vector2.ZERO
    e.ice=0.
    e.burn=0.
    e.rush=0.
    for key in ["swell","poison","snare","jolt"]:e.erase(key)

func collision(e,from,step):
    var box=PARTS[e.fort].box
    box.position+=AT
    if box.has_point(from):return 0.
    var best=2.
    var a=box.position
    var b=box.end
    for side in [[a,Vector2(b.x,a.y)],[Vector2(b.x,a.y),b],[b,Vector2(a.x,b.y)],[Vector2(a.x,b.y),a]]:
        var hit=Geometry2D.segment_intersects_segment(from,from+step,side[0],side[1])
        if hit!=null:best=minf(best,from.distance_to(hit)/maxf(.0001,step.length()))
    return best

# How far a shell flies before it meets the stone: the keep stands behind the point the gunners lay on.
func carry(e,muzzle,axis):
    var far=collision(e,muzzle,axis*40.)
    return maxf(1.,far*40.+.5) if far<=1. else maxf(1.,muzzle.distance_to(e.p))
func height(e):return PARTS[e.fort].h

func strike(g,e,amount,point,axis,h):
    if e.hp<=0 or g.r.has("fall"):return
    if g.r.get("mate",-1)==3:amount*=1.08
    # No trick of a ship takes more than an eighth of a wall in one blow.
    amount=minf(amount,e.max*.125)
    var spec=PARTS[e.fort]
    var spot=e.p if point==null else point
    var before=float(e.hp)/e.max
    e.hp-=ceili(amount)
    g.r.dealt=g.r.get("dealt",0)+ceili(amount)
    e.flash=.16
    e.struck=Vector3(spot.x,maxf(.8,h if h>0. else spec.h*.8),spot.y)
    g.effect(spot,"hit",str(ceili(amount)))
    var fx=g.effects[-1]
    fx.merge({"h":maxf(.8,h if h>0. else spec.h*randf_range(.55,1.15)),"contact":true,"surface":3,"axis":axis if axis!=Vector2.ZERO else Vector2.UP},true)
    g.powder.emit(g,"snap" if int(e.hp)%2 else "metal",spot,-9.,.7,.12)
    var now=float(e.hp)/e.max
    if e.hp<=0:topple(g,e)
    else:wear(g,spec.key,before,now)

# --- what the eye sees of the damage: pieces go at set shares of the bar -------
const LOSSES={"tw":[],"te":[[.5,["te_d"]]],"lw":[[.75,["lw_3"]],[.5,["lw_2"]],[.25,["lw_1"]]],"rw":[[.75,["rw_3"]],[.5,["rw_2"]],[.25,["rw_1"]]],
    "gt":[[.5,["gt_d","gt_e"]]],"kp":[[.66,["kt_a"]],[.33,["kt_b"]]],"mg":[]}
func wear(g,key,before,now):
    for row in LOSSES[key]:
        if before>row[0] and now<=row[0]:
            for name_of in row[1]:throw(g,name_of,0.)
            blast(g,home_of(row[1][0]),1.)
            g.feel.shake=maxf(g.feel.shake,.35)

func home_of(name_of):
    var q=plan(id).parts[name_of]
    return Vector3(AT.x+q[0],q[1],AT.y+q[2])

# A blast at a height, with stones.
func blast(g,at,force,kind="burst"):
    g.effect(Vector2(at.x,at.z),kind)
    g.effects[-1].merge({"h":at.y,"element":0},true)
    for i in int(5*force):
        var way=Vector3(randf_range(-1.,1.),randf_range(.7,1.7),randf_range(-.15,1.3))
        chips.append({"p":at+way*.5,"v":way*randf_range(3.5,7.)*(.7+.3*force),"w":Vector3(randf(),randf(),randf()).normalized(),"s":randf_range(.55,1.25),"age":0.,"fast":randf_range(3.,9.)})
    while chips.size()>64:chips.pop_front()
    g.powder.at(g,"boom" if force>1. else "wood_big",Vector2(at.x,at.z).lerp(g.player.p,.5),0.,.85 if force>1. else .7)

# A piece leaves its place for good.
func throw(g,name_of,delay,push=Vector3.ZERO):
    if not bits.has(name_of) or bits[name_of].has("go"):return
    var b=bits[name_of]
    b.go=g.r.time+delay
    b.v=push if push!=Vector3.ZERO else Vector3(randf_range(-1.,1.)+signf(b.home.x)*.6,randf_range(.3,1.4),randf_range(1.2,2.8))
    b.w=Vector3(randf_range(.5,1.1),randf_range(-.4,.4),randf_range(-.8,.8)-signf(b.home.x)*.3)
    for man in men:
        if man.key==name_of and not man.has("go"):
            man.go=b.go+randf()*.2
            man.v=Vector3(randf_range(-2.,2.),randf_range(5.,8.),randf_range(2.,5.))
    for gun in guns.get("list",[]):
        if gun.piece==name_of:gun.off=b.go

# The bar is empty: this part comes down, once.
func topple(g,e):
    var r=g.r
    var key=PARTS[e.fort].key
    if r.siege.fallen.has(key):return
    r.siege.fallen[key]=r.time
    r.siege.down.append(key)
    e.hp=0
    g.enemies.erase(e)
    r.siege.stand=r.time
    # A ruin that was still to appear appears now.
    for job in r.siege.todo:if job.size()>3:show_piece(job[3])
    r.siege.todo.clear()
    # What it had begun dies with it, except shells already in the air.
    if key!="mg":g.say(PARTS[e.fort].name+"  ·  Đã sụp đổ")
    g.feel.shake=maxf(g.feel.shake,.75)
    g.battery.wave(g,here(PARTS[e.fort].p),3.)
    match key:
        "tw","te":
            var x=-1. if key=="tw" else 1.
            throw(g,key+"_d",0.,Vector3(x*.5,3.,2.5))
            throw(g,key+"_c",.10,Vector3(x*-.9,1.6,3.))
            throw(g,key+"_b",.42,Vector3(x*.6,.3,1.8))
            throw(g,key+"_a",.80,Vector3(0.,-.5,.6))
            for i in 5:later(r,.16*i,func():blast(g,home_of(key+"_b")+Vector3(randf_range(-1.6,1.6),2.-i*.9,1.6),1.4,"blast" if i%2==0 else "burst"))
            raise_(r,key+"_r",.75)
        "lw","rw":
            for k in 4:throw(g,key+"_%d"%(3-k),.14*k)
            for k in 4:later(r,.14*k,func():blast(g,home_of(key+"_%d"%(3-k))+Vector3(0.,1.,.8),1.3,"blast" if k%2==0 else "burst"))
            raise_(r,key+"_r",.5)
        "gt":
            for name_of in ["gt_d","gt_e"]:throw(g,name_of,0.,Vector3(0.,2.5,6.))
            throw(g,"gt_c",.1,Vector3(0.,1.5,3.))
            throw(g,"gt_a",.34,Vector3(-1.2,.5,2.2))
            throw(g,"gt_b",.55,Vector3(1.2,.5,2.2))
            for i in 6:later(r,.13*i,func():blast(g,Vector3(AT.x+randf_range(-2.8,2.8),1.+.8*i,AT.y+.4),1.6,"blast" if i%2==0 else "burst"))
            raise_(r,"gt_r",.6)
            r.siege.rollers.clear()
        "kp":
            throw(g,"kp_d",.1,Vector3(1.2,2.2,2.6))
            for name_of in ["kt_a","kt_b"]:throw(g,name_of,.3)
            for i in 6:later(r,.12*i,func():blast(g,Vector3(AT.x+randf_range(-2.4,2.4),4.6+1.3*i,AT.y-7.2),1.7,"blast" if i%2==0 else "burst"))
            raise_(r,"kp_h",.25)
        "mg":
            fall(g)
            return
    if not g.test and not g.ui.calm():g.chain_slow=maxf(g.chain_slow,.7)
    if not g.ui.calm():g.ui.buzz(60)
    # The breach gives something back: two crates on the water and hands to patch the hull.
    for i in 2:
        var at=g.constrain(here(Vector2(clampf(PARTS[e.fort].p.x,-8.,8.)+(i*2-1)*1.7,7.2+i)),1.45)
        r.loot.append({"id":7,"p":at,"count":1,"dropped":r.time,"gun":(r.siege.at+i)%4,"plans":3})
    g.heal(roundi(g.player.max*.08))
    r.gold+=18+6*id
    r.siege.at+=1
    r.siege.step=0
    r.siege.next=r.time+3.4
    r.siege.wake=r.time+1.7
    if PARTS[r.siege.at].act!=PARTS[e.fort].act:r.siege.act_at=r.time+1.2

func later(r,delay,what):r.siege.todo.append([r.time+delay,what,true])
func raise_(r,name_of,delay):r.siege.todo.append([r.time+delay,func():show_piece(name_of),true,name_of])
func show_piece(name_of):
    if bits.has(name_of) and is_instance_valid(bits[name_of].node):bits[name_of].node.visible=true

# --- one step of the siege -----------------------------------------------------
func tick(g,dt):
    var began=Time.get_ticks_usec()
    var r=g.r
    var s=r.siege
    for job in s.todo.duplicate():
        if r.time<job[0]:continue
        s.todo.erase(job)
        job[1].call()
    if r.has("fall"):
        fall_tick(g)
        return
    if not s.has("shown") and r.time>.35:
        s.shown=true
        g.boss_age=0.
    if s.at==0 and s.next==INF and r.time>=ENTER:
        s.next=r.time+.9
        s.wake=r.time
        s.act_at=r.time
    var e=target_of(g)
    if e==null and r.time>=s.wake and r.time>=ENTER and s.at<PARTS.size():e=muster(g)
    if e:anchor(g,e)
    if r.time>=s.next:
        var script=SCRIPTS[s.at]
        var name_of=script[s.step%script.size()]
        s.step+=1
        s.next=r.time+perform(g,name_of)+REST[id]
    roll_kegs(g,dt)
    chain_tick(g)
    if r.time>=s.get("patrol",14.) and s.at<6:
        s.patrol=r.time+[26.,23.,20.][id]
        sally(g)
    cost=Time.get_ticks_usec()-began
    peak=maxi(peak,cost)
    spent+=cost
    steps+=1

func perform(g,name_of):
    var s=g.r.siege
    if HINTS.has(name_of) and not s.seen.has(name_of):g.say(HINTS[name_of])
    s.seen[name_of]=s.seen.get(name_of,0)+1
    s.cast=g.r.time
    return call(name_of,g)

func ahead(g,t):return g.player.p+g.player.v*t
func pace():return [1.14,1.10,1.06][id]

# Circles on the water, shells high in the air.
func lob(g,from,at,size,delay,power):
    g.danger(at,size,delay,power)
    g.r.zones[-1].merge({"lob":Vector3(from.x,from.y,from.z),"born":g.r.time})

func fire_sign(g,from,way,heavy=true):
    g.effect(Vector2(from.x,from.z),"gun")
    g.effects[-1].merge({"axis":way,"h":from.y,"enemy":true,"weight":1.5 if heavy else 1.,"pitch":.7},true)

func volley_of(g,from,count,lead):
    var t=1.75*pace()
    var course=Vector2.from_angle(g.player.v.angle() if g.player.v.length()>1. else g.player.dir)
    lob(g,from,ahead(g,lead),2.,t,25)
    for i in count-1:
        var k=i+1
        lob(g,from,ahead(g,lead)+course*[3.9,-1.2,6.6,2.2,-3.6][i]+course.orthogonal()*[1.1,3.6,-2.4,-4.2,-1.8][i],1.85,t+.26*k,25)
    fire_sign(g,from,Vector2.DOWN)
    g.powder.at(g,"thump",Vector2(from.x,from.z).lerp(g.player.p,.4),2.,.75)
    return t+.26*count

func mortars(g):return volley_of(g,home_of("tw_c")+Vector3(0.,1.9,.6),4+int(id>0),.7) if standing(g,"tw") else culverin(g)
func mortars_wall(g):return volley_of(g,Vector3(AT.x+(-7. if part(g).key=="lw" else 7.),4.4,AT.y-2.),4,.8)
func mortars_keep(g):return volley_of(g,Vector3(AT.x,12.,AT.y-9.6),5+int(id==2),.7)
func standing(g,key):return not g.r.siege.fallen.has(key)

# One long ball down a marked lane, from the roofed tower.
func lance(g,from,aim,t,power=27):
    var root=Vector2(from.x,from.z)
    var s=g.kings.lane(g,root,root.direction_to(aim).angle(),33.,1.0,t,power)
    later(g.r,t-.05,func():
        fire_sign(g,from,Vector2.from_angle(s.dir))
        g.r.siege.balls=g.r.siege.get("balls",[])+[[from,root+Vector2.from_angle(s.dir)*33.,g.r.time]]
        g.powder.at(g,"broadside",root.lerp(g.player.p,.5),0.,.8))
    return s

func muzzle(key):return home_of("te_c")+Vector3(0.,.6,.8) if key=="te" else (Vector3(AT.x,3.6,AT.y-.6) if key=="gt" else Vector3(AT.x,11.6,AT.y-9.))
func culverin(g):
    var t=1.5*pace()
    lance(g,muzzle("te"),ahead(g,t*.55),t)
    later(g.r,.95,func():lance(g,muzzle("te"),ahead(g,t*.9),t))
    return t+1.2

# Three lanes at once with clear water between them.
func spread(g,key):
    var from=muzzle(key)
    # A tenth longer than it was: turning hard no longer lets a shell pass through the ship.
    var t=1.8*pace()
    var root=Vector2(from.x,from.z)
    var aim=ahead(g,t*.5)
    var way=root.direction_to(aim)
    for i in 3:lance(g,from,root+way.rotated((i-1)*maxf(.30,4.6/maxf(8.,root.distance_to(aim))))*20.,t+.10*i,25)
    return t+.5
func fork(g):return spread(g,"te")
func fork_gate(g):return spread(g,"gt")
func fork_keep(g):return spread(g,"kp")

# The guns of a wall speak one after another: a beat of red wedges that walks across the bay. Where it has passed it is safe.
func sweep(g):
    var left=part(g).key=="lw"
    var root=here(Vector2(-7.2 if left else 7.2,-1.2))
    var t=1.55*pace()
    var aim=root.direction_to(ahead(g,1.)).angle()
    var turn=1. if g.r.siege.step%2 else -1.
    var many=7
    for i in many:
        var angle=aim+turn*(i-(many-1)*.62)*.215
        g.kings.fan(g,root,angle,26.,.108,t+.32*i,25)
        later(g.r,t+.32*i-.04,func():
            for k in 2:
                var x=root.x+(k*2-1)*1.9+.9*sin(i*2.1)
                fire_sign(g,Vector3(x,1.95,AT.y-.6),Vector2.from_angle(angle),false)
            g.r.siege.balls=g.r.siege.get("balls",[])+[[Vector3(root.x,1.95,AT.y-.6),root+Vector2.from_angle(angle)*24.,g.r.time]]
            g.powder.at(g,"gun0",root.lerp(g.player.p,.5),0.,.9))
    g.powder.at(g,"ports",root.lerp(g.player.p,.5),2.,.8)
    return t+.32*many

# Two walls of fire with the middle of the bay left open, or the other way about.
func crossfire(g):
    # A tenth longer than it was: turning hard no longer lets a shell pass through the ship.
    var t=1.95*pace()
    var keep=part(g).key=="kp"
    var root=here(Vector2(0.,-7. if keep else -1.2))
    var aim=root.direction_to(ahead(g,.8)).angle()
    for side in [-1.,1.]:g.kings.fan(g,root,aim+side*.52,32. if keep else 26.,.25,t,26)
    g.kings.fan(g,root,aim,32. if keep else 26.,.14,t+1.25,26)
    for i in 3:later(g.r,t-.05+(1.25 if i==2 else 0.),func():
        fire_sign(g,Vector3(root.x+[-2.5,2.5,0.][i],9.6 if keep else 1.95,root.y+.6),Vector2.from_angle(aim+[-.5,.5,0.][i]))
        g.powder.at(g,"broadside",root.lerp(g.player.p,.5),0.,.85))
    return t+1.6

# Burning barrels out of the gate. Each has its own lane, drawn until it has gone by.
func kegs(g):
    var mouth=here(Vector2(0.,.2))
    var aim=mouth.direction_to(ahead(g,1.9)).angle()
    var many=3+id
    for i in many:
        var angle=clampf(aim+(i-(many-1)*.5)*.34,.25,PI-.25)
        g.r.siege.rollers.append({"p":mouth,"dir":angle,"go":g.r.time+1.35*pace()+.22*absf(i-(many-1)*.5),"born":g.r.time,"far":0.,"key":"roller%d_%d"%[g.r.siege.seen.kegs,i]})
    g.r.siege.door=g.r.time
    g.powder.at(g,"scrape",mouth.lerp(g.player.p,.5),2.,.7)
    return 3.4

const KEG_SPEED=6.6
const KEG_REACH=27.
func roll_kegs(g,dt):
    for k in g.r.siege.rollers.duplicate():
        if g.r.time<k.go:continue
        k.far+=KEG_SPEED*dt
        k.p=here(Vector2(0.,.2))+Vector2.from_angle(k.dir)*k.far
        var end=k.far>=KEG_REACH
        if k.p.distance_to(g.player.p)<1.25+.6*g.player.size:
            end=true
            g.damage(26.,k.p,Vector2.from_angle(k.dir))
        if not end:continue
        g.r.siege.rollers.erase(k)
        g.effect(k.p,"burst")
        g.effects[-1].element=0
        g.kings.field(g,k.p,1.5,"fire",2.6,8.)
        g.powder.at(g,"boom",k.p,-4.,1.2)

# The harbour boom: a chain lies under a marked line, then it is hauled up. It stays a while, and whoever runs into it is held.
func boom(g):
    var t=1.7*pace()
    var from=here(Vector2(-10.4 if g.player.p.x<AT.x else 10.4,5.4))
    var aim=ahead(g,t*.75)
    var s=g.kings.lane(g,from,from.direction_to(aim).angle(),25.,.95,t,20,{"chain":true})
    g.r.siege.chain={"p":from,"dir":s.dir,"span":25.,"up":g.r.time+t,"until":g.r.time+t+4.2}
    g.powder.at(g,"rope",from.lerp(g.player.p,.5),4.,.6)
    return t+1.2

func chain_tick(g):
    var c=g.r.siege.chain
    if c.is_empty():return
    if g.r.time>c.until:
        g.r.siege.chain={}
        return
    if g.r.time<c.up+.3 or c.has("held"):return
    var q=(g.player.p-c.p).rotated(-c.dir)
    if q.x>0. and q.x<c.span and absf(q.y)<.8:
        c.held=true
        g.damage(14.)
        g.grant("slow",1.2)
        g.effect(g.player.p,"heal","Vướng xích!")
        g.powder.at(g,"iron_big",g.player.p,2.,.8)

# Everything the keep can throw, in a ring with one way out.
func rain(g):
    var at=ahead(g,.5)
    var t=2.0*pace()
    g.kings.circle(g,at,4.6,8,1.8,t,.05,26,{"lob":Vector3(AT.x,12.,AT.y-9.6),"born":g.r.time})
    lob(g,Vector3(AT.x,12.,AT.y-9.6),at,2.3,t+.9,26)
    fire_sign(g,Vector3(AT.x,12.,AT.y-9.),Vector2.DOWN)
    g.powder.at(g,"broadside",here(Vector2(0.,-4.)).lerp(g.player.p,.6),0.,.7)
    return t+1.2

# The magazine burns: pressure runs over the water in rings with two gaps.
func shock(g):
    var root=here(Vector2(0.,-4.4))
    var t=1.5*pace()
    var base=root.direction_to(ahead(g,1.2)).angle()+g.rng.randf_range(.25,.5)*(1. if g.rng.randf()<.5 else -1.)
    base=clampf(base,.5,PI-.5)
    var ring=g.kings.ring(g,root,base,.52,5.6,t,26,Color("ffb04a"))
    # A ring from the burning keep has further to run than one from a king.
    ring.until=ring.go+36./ring.speed
    ring.crest=true
    later(g.r,t,func():blast(g,Vector3(AT.x+randf_range(-1.5,1.5),6.,AT.y-7.),1.5,"blast"))
    return t+1.6
func debris(g):
    var from=Vector3(AT.x,7.,AT.y-7.5)
    var t=1.8*pace()
    for i in 5+id:lob(g,from,ahead(g,.6)+Vector2.from_angle(i*2.4+g.rng.randf())*[0.,3.9,4.6,6.4,6.,7.4,7.][i],1.8,t+.2*i,24)
    blast(g,from,1.5,"blast")
    return t+1.4

# A patrol. While the gate stands it swings open for them.
func sally(g):
    var s=g.r.siege
    var out=g.enemies.filter(func(e):return not e.has("fort") and e.hp>0).size()
    if out>=(1 if id==0 else 2):return .2
    var many=1+int(id>0 and s.at>=2 and out==0)
    for i in many:
        s.ships=s.get("ships",0)+1
        var kind=GUESTS[id][(s.ships-1)%3]
        var from=way_in(g,g.player.p+Vector2((i*2-1)*15.,g.rng.randf_range(0.,8.)))
        var e=g.foes.send(g,kind,from) if kind in g.foes.KINDS else g.deploy(1 if kind=="raid" else 0,from)
        if standing(g,"gt"):
            s.door=g.r.time
            e.p=g.constrain(here(Vector2((i*2-1)*1.5*float(many>1),2.6+1.2*i)),1.)
            e.dir=PI*.5
            e.v=Vector2(0.,3.4)
            e.approaching=false
            e.cross_end=g.r.time+1.6
            e.cross_to=e.p+Vector2((i*2-1)*3.,8.)
    if standing(g,"gt"):g.powder.at(g,"horn",here(Vector2.ZERO),0.)
    return .8

# --- the end: the magazine goes, and everything with it -------------------------
func fall(g):
    var r=g.r
    r.siege.at=PARTS.size()
    r.fall={"p":here(Vector2(0.,-5.)),"zone":0,"born":r.time,"until":r.time+END,"size":2.4,"dir":0.,"beat":0}
    r.siege.left=maxf(0.,r.limit-r.time)
    r.zones.clear()
    r.siege.rollers.clear()
    r.siege.chain={}
    if r.has("sea"):
        for key in r.sea:r.sea[key].clear()
    r.erase("way_out")
    for shot in g.shots.duplicate():
        if not shot.good:g.shots.erase(shot)
    for e in g.enemies:
        e.escape_course=g.player.p.direction_to(e.p)
        e.until=r.time+9.
        for key in ["aim_at","shock_at","spark_at","aim_until"]:e.erase(key)
    if not g.test and not g.ui.calm():g.chain_slow=1.3
    g.ui.buzz(120)

# seconds after the spark, what happens
const FINALE=[[0.,"spark"],[.5,"run"],[.75,"run"],[1.,"run"],[1.25,"run"],[1.5,"run"],[1.75,"wall"],[2.1,"wall"],[2.5,"core"],[2.62,"core"],[2.8,"down"],[3.1,"core"],[3.5,"core"],[4.,"run"],[4.5,"run"],[5.1,"run"],[5.8,"run"]]
func fall_tick(g):
    var f=g.r.fall
    var t=g.r.time-f.born
    g.grant("shield",.5)
    g.remaining=0.
    while f.beat<FINALE.size() and t>=FINALE[f.beat][0]:
        var what=FINALE[f.beat][1]
        var k=f.beat
        f.beat+=1
        g.feel.shake=maxf(g.feel.shake,{"spark":.5,"run":.35,"wall":.6,"core":1.1,"down":1.2}[what])
        match what:
            "spark":
                blast(g,Vector3(AT.x,5.4,AT.y-7.),2.,"wreck")
                g.strike=maxf(g.strike,.3)
            "run":
                # Fire runs along the stores between the walls, left and right in turn.
                var x=(-1. if k%2 else 1.)*(2.2+1.9*((k+1)/2%5))
                blast(g,Vector3(AT.x+x,3.6+randf(),AT.y-5.2-2.*float(k%3)),1.8,"blast" if k%3 else "wreck")
            "wall":
                var first=k%2==1
                throw(g,"in_a" if first else "in_b",0.,Vector3(0.,2.4,3.4))
                for i in 3:blast(g,Vector3(AT.x+(-1. if first else 1.)*(2.5+2.6*i),4.4,AT.y-4.6),1.5,"blast")
                if not first:show_piece("in_r")
            "core":
                blast(g,Vector3(AT.x+randf_range(-1.5,1.5),6.+randf()*5.,AT.y-8.6),3.,"wreck")
                g.battery.wave(g,here(Vector2(0.,3.)),6.)
                g.signal_wave(here(Vector2(0.,-4.)),17.,"ffce7a")
                g.strike=maxf(g.strike,.4)
                g.powder.at(g,"thunder",g.player.p,2.,.7)
            "down":
                throw(g,"kp_h",0.,Vector3(0.,3.,7.))
                throw(g,"kp_c",.0,Vector3(1.1,5.4,2.6))
                throw(g,"kp_b",.30,Vector3(-.8,1.2,1.5))
                throw(g,"kp_a",.75,Vector3(0.,-.6,.5))
                raise_(g.r,"kp_r",.9)
                g.dock.goals.see("fort%d"%id)
                g.powder.at(g,"cheer",g.player.p,3.)

# The victory picture: the ship lies before the burning ruin, wherever the last shot caught her.
func pose(g):
    g.player.p=here(Vector2(.6,7.6))
    g.player.v=Vector2.ZERO
    for e in g.enemies.duplicate():g.enemies.erase(e)

func lost_parts(g):return war(g).get("down",[]).size()

func settle_up(g,story,won):
    var r=g.r
    var spent=int(r.time-(END if won else 0.))
    r.rank_score=lost_parts(g)*1000+(int(r.siege.get("left",0.))*10 if won else 0)
    if not won:
        r.gifts.append("Phá %d trên %d phần"%[lost_parts(g),PARTS.size()])
        return
    r.gold+=SPOILS[id]
    for i in r.blue.size():
        if i<4 or g.dock.available(0,i):r.blue[i]+=2+id
    if story.fort_best[id]==0:
        story.diamonds+=GEMS[id]
        r.gifts.append("+%d kim cương"%GEMS[id])
        g.dock.cycle.shards+=1+id
        r.gifts.append("%d mảnh thức tỉnh"%(1+id))
    if story.fort_best[id]==0 or spent<story.fort_best[id]:
        story.fort_best[id]=maxi(1,spent)
        r.gifts.append("Kỷ lục mới")

# --- pictures ------------------------------------------------------------------
func clear_out(g):
    for key in mats:g.models.daylight.erase("fort_"+key)
    mats.clear()
    bits.clear()
    men.clear()
    chips.clear()
    guns.clear()
    guard=null
    stones=null
    logs=null
    deck=null

func skin(g,key):
    if not mats.has(key):
        var mat=ShaderMaterial.new()
        mat.shader=Shade
        mat.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
        mat.set_shader_parameter("sources",g.models.sources)
        mats[key]=mat
        # Night, storm and lightning reach it with everything else that is lit this way.
        g.models.daylight["fort_"+key]=mat
    return mats[key]

func piece(g,mesh_of,family,at,casts=false):
    var node=MeshInstance3D.new()
    node.mesh=g.models.make_mesh(mesh_of)
    node.material_override=skin(g,family)
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.position=at
    deck.add_child(node)
    return node

func batch(g,mesh_of,many,tint=false):
    var mm=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_colors=tint
    mm.mesh=g.models.make_mesh(mesh_of)
    mm.instance_count=many
    mm.visible_instance_count=0
    var node=MultiMeshInstance3D.new()
    node.multimesh=mm
    node.material_override=skin(g,"crew")
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.custom_aabb=AABB(Vector3(-45,-6,-30),Vector3(90,40,75))
    deck.add_child(node)
    return mm

const FAMILY={"kt":"kp","in":"in"}
func build(g,index,item):
    if item[3]!="fort":return super.build(g,index,item)
    clear_out(g)
    deck=Node3D.new()
    g.props.append(deck)
    g.add_child(deck)
    deck.position=g.to3(AT)
    var book=plan(id)
    for key in book.parts:
        var q=book.parts[key]
        var kin="land" if key in ["land","west","east","town"] else key.substr(0,2)
        var node=piece(g,"fort%d_%s"%[id,key],FAMILY.get(kin,kin),Vector3(q[0],q[1],q[2]))
        bits[key]={"node":node,"home":Vector3(q[0],q[1],q[2])}
        if key.ends_with("_r") or key=="kp_h":node.visible=false
    guns.list=[]
    for q in book.guns:
        if q[0]=="tw":guns.mortar=piece(g,"fort_mortar","tw",Vector3(q[1],q[2],q[3]))
        elif q[0]=="te":guns.long=piece(g,"fort_long","te",Vector3(q[1],q[2],q[3]))
        else:guns.list.append({"piece":"%s_%d"%[q[0],nearest(book,q)],"p":Vector3(q[1],q[2],q[3]),"fired":-9.,"off":INF})
    # A bank of mist lies on the far water behind the rock: nothing is out there, and the peaks stand out against it.
    var far=MeshInstance3D.new()
    far.mesh=PlaneMesh.new()
    far.mesh.size=Vector2(150.,70.)
    far.position=Vector3(0.,.35,-48.)
    far.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mist=ShaderMaterial.new()
    mist.shader=Shader.new()
    mist.shader.code=MIST
    mist.set_shader_parameter("grain",preload("res://art/atlas_noise.png"))
    far.material_override=mist
    mats["sky"]=mist
    g.models.daylight["fort_sky"]=mist
    deck.add_child(far)
    guns.mesh=batch(g,"fort_gun",guns.list.size())
    guard=batch(g,"fort_guard",book.guards.size())
    for q in book.guards:
        var at=Vector3(q[1],q[2],q[3])
        men.append({"key":whose(book,q[0],at),"p":at,"home":at,"beat":randf()*TAU,"face":randf_range(-.5,.5)})
    stones=[]
    for k in 5:stones.append(batch(g,"fort_stone%d"%k,20,true))
    air.build(g,deck)
    logs=batch(g,"fort_boom",12)
    return deck

func nearest(book,q):
    var best=0
    for k in 4:
        if absf(book.parts["%s_%d"%[q[0],k]][0]-q[1])<absf(book.parts["%s_%d"%[q[0],best]][0]-q[1]):best=k
    return best
func whose(book,kin,at):
    var best=""
    var low=INF
    for key in book.parts:
        if not key.begins_with(kin) or key.ends_with("_r") or key=="kp_h":continue
        var q=book.parts[key]
        # A man stands on the piece under his feet: the highest one below him, near by.
        var far=Vector2(q[0]-at.x,q[2]-at.z).length()+absf(at.y-q[1])*.35
        if far<low:
            low=far
            best=key
    return best

const MIST="""
shader_type spatial;
render_mode unshaded,depth_draw_never,shadows_disabled;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float clock=0.;
uniform float night=0.;
uniform float amber=0.;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    float n=texture(grain,wp.xz*vec2(.011,.019)+vec2(clock*.004,0.)).g+.5*texture(grain,wp.xz*vec2(.022,.041)-vec2(clock*.006,0.)).a;
    float edge=smoothstep(0.,.20,1.-UV.y+.10*(n-.7));
    vec3 day=mix(vec3(.56,.70,.78),vec3(.80,.88,.92),clamp(n-.25,0.,1.));
    day=mix(day,vec3(.95,.72,.58),amber*.7);
    ALBEDO=mix(day,vec3(.10,.15,.25)*(.7+.5*n),night);
    ALPHA=edge*.96;
}
"""
const TONE=[Color("d8bd8e"),Color("a3b6ca"),Color("6a5c68")]
func animate(g):
    if deck==null or not is_instance_valid(deck) or not g.r.has("siege"):return
    var r=g.r
    var s=r.siege
    var live=target_of(g)
    var key=PARTS[live.fort].key if live else ""
    var fog=1.-smoothstep(.3,3.1,r.time) if r.start else 1.
    if g.mode=="result":fog=0.
    for kin in mats:
        var mat=mats[kin]
        var share=0.
        if live and (kin==key or key=="mg" and kin=="kp"):
            share=1.-float(live.hp)/live.max
            if key=="mg":share=1.
        elif kin=="in" or kin=="kp":share=.25*float(s.fallen.has("gt"))+.4*float(s.fallen.has("kp"))
        mat.set_shader_parameter("heat",share)
        mat.set_shader_parameter("flash",(live.flash*4.5 if live and g.d.flashes and (kin==key or key=="mg" and kin=="kp") else 0.))
        if live and live.has("struck"):mat.set_shader_parameter("struck",live.struck)
        mat.set_shader_parameter("called",(.5+.5*sin(g.clock*4.2))*smoothstep(0.,.5,r.time-live.born) if live and (kin==key or key=="mg" and kin=="kp") else 0.)
        mat.set_shader_parameter("haze",fog)
    air.pose(g,deck,fog)
    # Pieces on their way down.
    for name_of in bits:
        var b=bits[name_of]
        if not b.has("go") or not is_instance_valid(b.node):continue
        var t=r.time-b.go
        if t<0.:
            b.node.position=b.home+Vector3(.06*sin(g.clock*60.),0.,0.)
            continue
        if t>2.6:
            b.node.visible=false
            continue
        b.node.visible=true
        b.node.position=b.home+b.v*t-Vector3(0.,5.6*t*t,0.)
        b.node.rotation=b.w*t*(1.+.5*t)
        var low=b.node.position.y
        if low<.6 and not b.has("wet"):
            b.wet=true
            var at=AT+Vector2(b.node.position.x,b.node.position.z)
            if at.y>AT.y+1.:
                g.effect(at,"splash")
                g.surface.stamp(at,Vector2.DOWN,5.,4.,3.,1.)
            else:
                g.effect(at,"burst")
                g.effects[-1].merge({"h":1.2},true)
    # Weak phones move the crew and the guns every other frame.
    if not g.ui.desktop and g.tiers.level<2 and Engine.get_frames_drawn()%2:return
    # Great guns turn to the ship and kick.
    var fired=r.time-s.get("cast",-9.)
    if guns.has("mortar") and is_instance_valid(guns.mortar):
        settle(guns.mortar,"tw_c",g,fired)
        settle(guns.long,"te_c",g,fired)
    var n=0
    for gun in guns.list:
        if r.time>gun.off:continue
        for fx in g.effects:
            if fx.kind=="gun" and fx.t<.06 and absf(fx.p.x-AT.x-gun.p.x)<1.1 and fx.p.y<AT.y+1.:gun.fired=r.time
        guns.mesh.set_instance_transform(n,Transform3D(Basis.IDENTITY,gun.p-Vector3(0.,0.,.45*(1.-smoothstep(0.,.5,r.time-gun.fired)))))
        n+=1
    guns.mesh.visible_instance_count=n
    n=0
    for man in men:
        var p=man.home
        var turn=Basis(Vector3.UP,man.face+.35*sin(g.clock*.7+man.beat))
        if man.has("go") and r.time>man.go:
            var t=r.time-man.go
            p=man.home+man.v*t-Vector3(0.,7.*t*t,0.)
            if p.y<-.3 or t>2.5:
                if not man.has("wet") and p.z>.6:
                    man.wet=true
                    g.effect(AT+Vector2(p.x,p.z),"spout")
                continue
            turn=Basis.from_euler(Vector3(t*6.+man.beat,man.face,t*3.))
        else:
            # They hop when a gun of theirs has just spoken, and run in place when the wall is going.
            p.y+=absf(sin(g.clock*(9. if fired<1.2 else 2.2)+man.beat))*(.16 if fired<1.2 else .035)
        guard.set_instance_transform(n,Transform3D(turn.scaled(Vector3.ONE*1.12),p))
        n+=1
    guard.visible_instance_count=n
    var count=[0,0,0,0,0]
    var dt=clampf(r.time-s.get("drawn",r.time),0.,.1)
    s.drawn=r.time
    for c in chips.duplicate():
        c.age+=dt
        c.v.y-=12.*dt
        c.p+=c.v*dt
        if c.p.y<-.2 or c.age>3.:
            if c.p.y<-.2 and c.p.z>AT.y+.6 and randf()<.5:g.surface.stamp(Vector2(c.p.x,c.p.z),Vector2.DOWN,1.3,1.3,2.,.8)
            chips.erase(c)
            continue
        var k=int(c.s*977.)%5
        if count[k]<20:
            n=count[k]
            stones[k].set_instance_transform(n,Transform3D(Basis(c.w,c.age*c.fast).scaled(Vector3.ONE*c.s),c.p-deck.position))
            stones[k].set_instance_color(n,TONE[id]*1.25 if n%3 else TONE[id]*.7)
            count[k]+=1
    for k in 5:stones[k].visible_instance_count=count[k]
    n=0
    var c=s.chain
    if not c.is_empty():
        var rise=smoothstep(c.up-.25,c.up+.2,r.time)*(1.-smoothstep(c.until-.7,c.until,r.time))
        for i in 12:
            var q=c.p+Vector2.from_angle(c.dir)*(i+.5)*c.span/12.
            logs.set_instance_transform(i,Transform3D(Basis(Vector3.UP,-c.dir)*Basis(Vector3.RIGHT,.35*sin(g.clock*1.7+i)),g.to3(q-AT,-1.3+1.5*rise+.10*sin(g.clock*2.6+i))))
        n=12 if rise>.01 else 0
    logs.visible_instance_count=n

func settle(node,name_of,g,fired):
    var b=bits[name_of]
    if b.has("go"):
        var t=g.r.time-b.go
        node.visible=t<1.8
        if t>0.:node.position+=Vector3(0.,.05-.16*t,.04)
        return
    var home=node.get_meta("home",node.position)
    node.set_meta("home",home)
    var at=AT+Vector2(home.x,home.z)
    var goal=-(g.player.p-at).angle()+PI*.5
    node.rotation.y=lerp_angle(node.rotation.y,goal,.06)
    var kick=1.-smoothstep(0.,.6,fired)
    node.position=home-Vector3(0.,.12 if name_of=="tw_c" else 0.,.0)*kick-node.basis.z*(.0 if name_of=="tw_c" else .5)*kick

# Marks that kings.gd does not know: the lanes of the barrels.
func marks(g,feel):
    if not g.r.has("siege"):return
    for k in g.r.siege.rollers:
        var axis=Vector2.from_angle(k.dir)
        var ready=clampf(inverse_lerp(k.born,k.go,g.r.time),0.,1.)
        var rest=KEG_REACH-k.far
        if rest<1.:continue
        feel.put(k.p+axis*rest*.5,axis,Vector2(rest,2.3),Color(2.,ready,rest*.42,minf(1.,(g.r.time-k.born)*5.)),feel.RED)
    # A ring from the keep starts on land, where its own mark cannot be seen. The bay shows red on both sides of the way through.
    for s in g.r.get("sea",{}).get("rings",[]):
        var ready=clampf(inverse_lerp(s.born,s.go,g.r.time),0.,1.)
        var fade=minf(1.,ready*5.)*(1.-smoothstep(s.go+.6,s.go+1.6,g.r.time))
        if fade<=0.:continue
        for edge in [[s.dir+s.open,PI+.1],[-.1,s.dir-s.open]]:
            var half=(edge[1]-edge[0])*.5
            if half>.04:feel.put(s.p,Vector2.from_angle(edge[0]+half),Vector2.ONE*56.,Color(1.,ready,half,fade*.9),feel.RED)
        var way=Vector2.from_angle(s.dir)
        feel.put(s.p+way*15.,way,Vector2(18.,4.4),Color(2.,1.,5.,fade*.7),feel.MINT)
    var c=g.r.siege.chain
    if not c.is_empty() and g.r.time>c.up:
        feel.put(c.p+Vector2.from_angle(c.dir)*c.span*.5,Vector2.from_angle(c.dir),Vector2(c.span,1.9),Color(2.,1.,c.span*.42,.55*(1.-smoothstep(c.until-.5,c.until,g.r.time))),feel.RED)

func draw(g):
    if not g.r.has("siege") or g.mode not in ["play","pause","rescue"]:return
    for k in g.r.siege.rollers:
        if g.r.time<k.born+.3:continue
        g.visual_extra(k.key,"fort_keg",k.p,.95,.42+.10*absf(sin(k.far*1.3)),k.dir+PI*.5)
        g.extras[k.key].rotation.x=k.far*2.1
        g.extras[k.key].material_override=skin(g,"crew")

# Fire, smoke and everything in the air. Called while the other flames are laid out.
func particles(g,fx):
    if not g.r.has("siege"):return
    var r=g.r
    var s=r.siege
    var near_y=g.player.p.y-32.
    for z in r.zones:
        if not z.has("lob"):continue
        var u=clampf(inverse_lerp(z.born,z.end,r.time),0.,1.)
        if u<=0. or u>=1.:continue
        var from=z.lob
        var to=g.to3(z.p,0.)
        var high=12.*(1.-.3*id/2.)
        var p=from.lerp(to,u)+Vector3(0.,high*4.*u*(1.-u),0.)
        var v=(to-from)+Vector3(0.,high*4.*(1.-2.*u),0.)
        fx.ball_at(p,v.normalized(),v.length(),Color("ff8a3a"),2.1)
    for b in s.get("balls",[]).duplicate():
        var t=(r.time-b[2])/.26
        if t>1.:
            s.balls.erase(b)
            continue
        var p=b[0].lerp(g.to3(b[1],.2),t)
        fx.ball_at(p,(g.to3(b[1])-b[0]).normalized(),60.,Color("ffb35a"),2.3)
    if near_y>AT.y+6. or r.time<2.2:return
    # Braziers of what still stands, far fewer on weak phones.
    var n=0
    for q in plan(id).fire:
        n+=1
        if g.d.quality<2 and n%2:continue
        if q[0]!="land" and (s.fallen.has(q[0]) or q[0]=="in" and r.has("fall")):continue
        var p=Vector3(AT.x+q[1],q[2]+.1,AT.y+q[3])
        if absf(p.x-g.player.p.x)>16.:continue
        fx.fire.feed(900+n,p,.42*q[4],.55)
    var live=target_of(g)
    if live:
        var share=1.-float(live.hp)/live.max
        var spec=PARTS[live.fort]
        for i in 3:
            if share<.25+.25*i:continue
            var x=spec.p.x+[-.5,.55,0.][i]*(spec.box.size.x*.38)
            fx.fire.feed(940+i,Vector3(AT.x+x,spec.h*[1.25,1.05,1.45][i],AT.y+spec.box.end.y-.3),.95+.25*i,.85)
        if spec.key=="mg":
            for i in 3:fx.fire.feed(950+i,Vector3(AT.x-1.5+1.5*i,4.4+.9*(i%2),AT.y-6.9),1.25,1.)
    for key in s.fallen:
        var age=r.time-s.fallen[key]
        var power=maxf(.34,1.-age*.035)
        for spec in PARTS:
            if spec.key!=key or key=="mg":continue
            for i in 2:
                # Big and small, never in a row.
                var odd=fposmod(sin(i*12.9+spec.p.x*3.1+spec.act)*437.5,1.)
                var x=spec.p.x+([-.33,.27,.02][i]+.14*(odd-.5))*spec.box.size.x
                fx.fire.feed(960+spec.act*10+i+int(spec.p.x>0.)*4,Vector3(AT.x+x,1.1 if spec.act<3 else 5.2,AT.y+(spec.p.y+1.-2.6*odd if spec.act<3 else -7.9)),.75+1.1*odd,power*(.55+.45*odd))
    if r.has("fall"):
        var t=r.time-r.fall.born
        if t>1.:
            for i in 7:fx.fire.feed(1000+i,Vector3(AT.x-9.+3.*i,3.2+.8*(i%2),AT.y-5.4-2.*(i%3)),1.7,clampf((t-1.)*.6,0.,1.))
        if t>2.9:
            for i in 3:fx.fire.feed(1010+i,Vector3(AT.x-2.+2.*i,5.6,AT.y-9.6),2.6,1.)

# The lens: the whole fortress when it shows itself and when it goes. In between the frame is laid by the two things that must be
# seen: the tip of the keep just under the bars at the top, and the ship with clear water under her keel.
const TIP=Vector2(-11.2,19.2)   # where the flag of the keep stands: along the bay, and how high
const BARS=258.                 # what the bars take at the top, below the notch
func lens(g):
    var r=g.r
    if not r.has("siege") or g.mode=="result":return
    var flat=sin(deg_to_rad(g.PITCH))
    var tall=cos(deg_to_rad(g.PITCH))
    var top=.5-(g.ui.roof+BARS)/g.ui.bounds.y
    var p=g.player.p
    # Wide enough for a ship that lies at gun range; on a tall phone little more than usual.
    var span=(8.5-TIP.x)*flat+TIP.y*tall
    g.cam.size=clampf(span/(top+.25),g.cam.size*1.27,g.cam.size*1.46)
    var size=g.cam.size
    # Once the keep has lost its roofs the eye comes down with it.
    var high=TIP.y
    if r.siege.at>=6:high=lerpf(TIP.y,13.,smoothstep(0.,2.5,r.time-r.siege.stand))
    var north=AT.y+TIP.x+(top*size-high*tall)/flat
    # The ship never sinks below three quarters of the screen, whatever that costs at the top.
    north=maxf(north,p.y-.26*size/flat)
    var focus=Vector2(p.x+clampf((AT.x-p.x)*.28,-3.,3.),north)
    g.cam.position+=g.to3(focus-(p-Vector2(0.,1.4)))
    var look=0.
    var wide=1.
    var to=here(Vector2(0.,-1.))
    if r.start and r.time<ENTER:look=1.-smoothstep(2.5,ENTER-.2,r.time)
    if r.has("fall"):
        var t=r.time-r.fall.born
        look=smoothstep(0.,.9,t)
        wide=1.-.14*smoothstep(0.,1.2,t)+.10*smoothstep(2.6,3.2,t)
        to=here(Vector2(0.,-5.6))
    if look<=0. or g.ui.calm() and not r.has("fall"):return
    g.cam.position+=g.to3((to-focus)*look)
    g.cam.size*=lerpf(1.,(.91 if r.time<ENTER else wide*.87),look)
