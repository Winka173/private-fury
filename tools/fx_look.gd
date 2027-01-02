extends SceneTree
# Strips of every weapon, salvo, attack and death at 100%, from tools/audit.gd. Cases on the command line: see run().
# Quality review base: every thing on purpose, at 1440x2560, full frames or 100% cuts.
# S/godot --resolution 1440x2560 --path game --script ../tools/audit.gd -- sea isle ship salvo deck foe rank gun unique film
# OUT=folder (default F:/ship-work/audit_files/raw)   Z=0,5 seas   ONLY=words   TIERS=1,3,5   NIGHT=1   HULLS=0,4
var g
var out=""
var only=[]
const DT=1./30.
func _initialize():call_deferred("run")
func env(k,d=""):return OS.get_environment(k) if OS.get_environment(k)!="" else d
func numbers(k,d):return Array(env(k).split(",")).map(func(s):return int(s)) if env(k)!="" else d
func wanted(w):return only.is_empty() or str(w) in only

func step(n,steer=Vector2.ZERO,draw_each=1,dt=DT):
    for i in n:
        if g.mode=="pause":g.phase("play")
        g.steer=steer if steer is Vector2 else steer.call()
        g.player.hp=g.player.max
        if quiet:
            for k in ["next_wave","prize_at","sea_at","stream_at","mine_at","zones_next"]:g.r[k]=INF
            g.r.call_index=99
            g.r.calm=-1e9
        g._process(dt)
        if g.mode in ["result","home"]:return
        if i%draw_each==0:await process_frame
var quiet=true
func roll(s,steer=Vector2.ZERO):await step(ceili(s/DT),steer,3)

func shot():
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    return img
func full(label):
    (await shot()).save_jpg(out+label+".jpg",.93)
func spot(p,h=.5):
    return g.cam.unproject_position(g.to3(p,h))*Vector2(root.size)/Vector2(root.get_visible_rect().size)
# A cut of the real frame, no scaling, round a place on the sea.
func cut(label,p,size=Vector2i(900,900),h=.5):
    var img=await shot()
    save_cut(img,label,p,size,h)
func save_cut(img,label,p,size,h=.5):
    var at=Vector2i(spot(p,h))-size/2
    at=at.clamp(Vector2i.ZERO,img.get_size()-size)
    img.get_region(Rect2i(at,size)).save_jpg(out+label+".jpg",.93)

func depart(stop,hull=5,tier=3,guns=true):
    if g.mode!="home":g.home()
    if g.ui.stage.busy():g.ui.stage.close()
    g.dock.hull=hull
    g.dock.tiers[hull]=tier
    g.dock.levels[hull]=clampi(stop+1,1,g.dock.level_cap(hull))
    g.ui.signs.learned=(1<<30)-1
    g.sail(false,stop)
    g.r.start=true
    if g.ui.get("cover"):g.ui.cover=null
    quiet=true
    for i in 4:g.fight(.05)
    g.enemies.clear()
    g.r.loot.clear()
    if not guns:
        g.r.units=[]
        g.r.uniques=[]
func empty_sea():
    for k in g.islands.size():g.islands[k][0]=-900.-60.*k
    g.render_map()
func bare():g.ui.visible=false
func dressed():g.ui.visible=true


# N cuts of one place, side by side, no scaling. times are seconds from now.
func strip(label,where,times,size=Vector2i(700,700),h=.5,steer=Vector2(.05,-.5)):
    var sheet=Image.create(size.x*times.size(),size.y,false,Image.FORMAT_RGB8)
    var was=0.
    for i in times.size():
        await step(maxi(1,roundi((times[i]-was)/DT)),steer,2)
        was=times[i]
        var img=await shot()
        var p=where.call() if where is Callable else where
        var at=(Vector2i(spot(p,h))-size/2).clamp(Vector2i.ZERO,img.get_size()-size)
        sheet.blit_rect(img,Rect2i(at,size),Vector2i(size.x*i,0))
    sheet.save_jpg(out+label+".jpg",.92)

func calm_sea(stop,hull=5,tier=3):
    depart(stop,hull,tier)
    empty_sea()
    g.r.units=[]
    g.r.uniques=[]
    if env("BARE"):bare()

func still(p,role=0,hp=9000):
    var e=g.spawn(role,g.player.p+p)
    e.dir=-1.5
    e.reload=99.
    e.hp=hp
    e.max=hp
    return e

func gun_case():
    for gun in numbers("GUNS",range(8)):
        calm_sea(3)
        g.r.units=[gun,gun]
        g.r.cool=[0.,9.]
        g.r.period=[1.,1.]
        g.r.boost=[0,0]
        g.r.grades.fill(2)
        var e=still(Vector2(-4.4,-.6),1)
        await strip("gun%d"%gun,func():return g.player.p+Vector2(-2.2,-.2),[.03,.1,.2,.4,.6,.8,1.1] if gun!=7 else [1.05,1.12,1.2,1.35,1.6,2.1,2.7],Vector2i(800,700),.5,Vector2(0.,-1.))

func burst_case():
    for row in [["burst",.0],["blast",0.],["wreck",0.]]:
        calm_sea(3)
        await step(6)
        g.effect(g.player.p+Vector2(0.,-4.5),row[0])
        await strip("fire_"+row[0],g.player.p+Vector2(0.,-4.5),[.03,.1,.2,.33,.5,.8,1.2],Vector2i(700,700),1.)
    calm_sea(3)
    var e=still(Vector2(1.5,-4.5),1)
    await step(6)
    e.hp=1
    g.hit(e,999.)
    await strip("sink",g.player.p+Vector2(1.5,-4.5),[.06,.2,.4,.7,1.1,1.8,3.],Vector2i(800,800),1.)
    calm_sea(3)
    await step(6)
    g.damage(20.,g.player.p+Vector2(-.8,-.4),Vector2(1.,0.))
    await strip("hurt",func():return g.player.p,[.03,.07,.13,.3,.5,.9],Vector2i(700,700),1.)

func unique_case():
    for id in numbers("IDS",[0,1,6,7,9,10,11,13]):
        calm_sea(13)
        g.r.uniques=[id]
        g.r.ready={id:g.r.time+.3}
        still(Vector2(-3.4,-3.5),4)
        still(Vector2(-1.6,-6.5),1)
        still(Vector2(3.5,-4.5),0)
        await step(9)
        await strip("unique%02d"%id,func():return g.player.p+Vector2(-1.,-3.6),[.05,.2,.4,.65,1.,1.7,2.8],Vector2i(900,900))

func salvo_case():
    for h in numbers("HULLS",[0,5,8,10,11,12,13,15,16,21]):
        depart(3,h,4)
        empty_sea()
        g.r.units=[]
        for k in 4:
            var e=still([Vector2(-4,-6),Vector2(3.5,-7),Vector2(5,1),Vector2(-5,2)][k],[0,1,4,2][k],99999)
            e.dir=[.4,2.7,-.5,.5][k]
        await step(12)
        g.r.charge=100.
        g.unleash()
        await strip("salvo%02d"%h,func():return g.player.p+Vector2(0.,-1.2),[.1,.3,.55,.85,1.2,1.7,2.4],Vector2i(1100,1300),.5,Vector2(.2,-1.))

func sign_case():
    for row in [["mirror",{"axis":Vector2(.6,-.8)}],["dread",{}],["bite",{}],["wisp",{}],["scale",{}]]:
        calm_sea(3)
        await step(4)
        g.worn(row[0],g.player.p+Vector2(3.4,-2.5),1.,row[1])
        await strip("sign_"+row[0],g.player.p+Vector2(3.4,-2.5),[.06,.2,.45,.8],Vector2i(500,500),1.)
    # A bubble with a ship in it
    calm_sea(3)
    var e=still(Vector2(4.5,-2.),0)
    g.arms.box(g)
    g.arms.enfold(g,e,10.,e.p,Vector2.RIGHT)
    await strip("bubble",func():return e.p,[.3,.7,1.2,1.7],Vector2i(600,600),1.6)
    # The name of a salvo against whatever else is said
    depart(3,5,4)
    empty_sea()
    still(Vector2(-4.,-5.),0,99999)
    await step(8)
    g.r.charge=100.
    g.unleash()
    await step(6)
    g.say("Lướt né")
    await step(36)
    await full("title_hold")

func victory_case():
    var e=await lair(0)
    g.r.fall={"p":e.p,"zone":0,"born":g.r.time-9.,"until":g.r.time-5.,"size":1.,"dir":0.,"beat":9}
    g.finish(true)
    for i in 110:
        g._process(DT)
        if i%4==0:await process_frame
    for k in 5:
        for i in 4:g._process(DT)
        await full("victory%d"%k)

func case_bolt():
    calm_sea(23)
    await step(4)
    for k in 2:g.r.links.append([g.player.p+Vector2(-3.,-6.+3.*k),g.player.p+Vector2(3.,-4.+2.*k),g.r.time+.34])
    await strip("bolt",g.player.p+Vector2(0.,-4.),[.03,.07,.1,.14,.2,.27],Vector2i(900,700),1.)

# A ruler in the water, with health to spare. z: its place in kings.gd.
func lair(z):
    var hull=[0,1,2,3,4,10,7,15,17,16,18,15,5,5][z]
    g.test=true
    if g.mode!="home":g.home()
    g.dock.hull=hull
    g.dock.tiers[hull]=4
    g.sail(true,g.Coral.lair(z))
    g.r.start=true
    g.ui.signs.learned=(1<<30)-1
    g.r.time=239.9
    empty_sea()
    for k in ["prize_at","next_wave","sea_at","stream_at"]:g.r[k]=INF
    g.r.call_index=99
    g.r.units=[]
    g.r.uniques=[]
    for i in 90:
        g.steer=Vector2(.3,-.2)
        g._process(.05)
        g.player.hp=g.player.max
        if i%4==0:await process_frame
    for e in g.enemies:
        if e.boss:
            e.p=g.player.p+Vector2(1.2,-7.5)
            return e
    print("no ruler ",z)
    return null

func king_case():
    for row in [[2,"ink"],[3,"spikes"],[3,"breath"],[4,"wings"],[4,"embers"],[11,"gaze"],[10,"darts"],[10,"weave"]]:
        if env("KING")!="" and not (row[1] in env("KING").split(",")):continue
        var e=await lair(row[0])
        e.king.next=INF
        e.king.todo.clear()
        g.r.zones.clear()
        for key in g.kings.water(g):g.r.sea[key].clear()
        await step(10)
        g.kings.perform(g,e,row[1],e.p.direction_to(g.player.p))
        e.king.next=INF
        await strip("king_%s"%row[1],func():return g.player.p+Vector2(.4,-3.6),[.9,1.3,1.5,1.7,1.95,2.3,3.1],Vector2i(1200,1300),.5,Vector2(.05,-.15))

func fall_case():
    for z in numbers("FALLS",[1,2,3,4,5,6,7,8,9,10,11]):
        var e=await lair(z)
        e.king.next=INF
        e.king.todo.clear()
        for w in g.enemies.duplicate():
            if w.id!=e.id:g.enemies.erase(w)
        await step(24,Vector2(.05,-.1),4)
        e.egg=true
        e.reborn=true
        e.last=true
        e.ice=0.
        e.hp=1
        e.budget_time=INF
        e.budget=1e9
        g.r.timer.erase("boss_guard"+str(e.id))
        g.hit(e,1e6)
        var at=e.p
        if env("LATE")=="":g.r.fall.until+=9.
        await strip("fall%02d"%z,at,[.15,.6,1.1,1.6,1.85,2.3,2.9,3.5] if z!=11 else [.6,2.,2.9,3.3,3.8,4.5,5.2,6.2],Vector2i(1200,1200),1.,Vector2(.05,-.1))

func beast_case():
    for kind in env("KINDS","ray,flyer,croc,spitter,siren,eel,angler,comet,owl,arm").split(","):
        var stop=3
        for z in g.Coral.FOES.size():
            if kind in g.Coral.FOES[z]:stop=z*10+5
        if kind=="arm":stop=24
        calm_sea(stop)
        var e
        if kind=="arm":e=g.deploy(9,g.player.p+Vector2(2.5,-5.))
        else:
            e=g.foes.send(g,kind,g.player.p+Vector2(2.5,-5.))
            e.ambush_until=0.
            e.state="show"
            e.since=g.r.time
        e.approaching=false
        e.p=g.player.p+Vector2(2.5,-5.)
        e.next=INF
        await step(60,Vector2(.02,-.1))
        e.p=g.player.p+Vector2(3.4,-4.)
        await step(3)
        e.hp=1
        e.erase("veil")
        g.hit(e,999.)
        await strip("bye_%s"%kind,e.p,[.1,.25,.45,.8,1.3,1.8,2.6],Vector2i(800,800),.8,Vector2(0.,-.2))

func sea_case():
    # Lava crab's spit, the angler below, stars, vents, fire on the water, a crate, a bubble.
    calm_sea(45)
    var e=g.foes.send(g,"spitter",g.player.p+Vector2(1.,-6.))
    e.approaching=false
    e.p=g.player.p+Vector2(1.,-6.)
    e.ambush_until=0.
    e.next=g.r.time+.1
    await strip("crab",e.p,[1.3,1.6,1.8,2.,2.15,2.3,2.7],Vector2i(1100,1100),1.,Vector2(0.,-.1))
    calm_sea(75)
    e=g.foes.send(g,"angler",g.player.p+Vector2(1.,-6.))
    e.approaching=false
    e.p=g.player.p+Vector2(2.,-6.)
    e.ambush_until=0.
    await strip("angler",func():return e.p,[.3,.6,.9,1.2,1.5],Vector2i(800,800),.3,Vector2(0.,-.3))
    calm_sea(85)
    for i in 2:
        g.danger(g.player.p+Vector2(-2.+4.*i,-4.),2.5,1.3+.3*i,0)
        g.r.zones[-1].star=true
    await strip("star",g.player.p+Vector2(0.,-5.),[.8,.95,1.1,1.25,1.4,1.55,1.9],Vector2i(1100,1100),.5,Vector2(0.,-.1))
    calm_sea(44)
    g.r.calls=[{"id":"vent","p":g.player.p+Vector2(4.5,-3.),"born":g.r.time-5.,"until":g.r.time+20.,"next":g.r.time+.4,"got":0.,"act":"vent","seen":true}]
    await strip("vent",g.player.p+Vector2(4.5,-3.),[.4,1.2,1.9,2.1,2.4,3.],Vector2i(800,800),.5,Vector2(0.,-.1))
    calm_sea(44)
    for i in 3:g.kings.field(g,g.player.p+Vector2(3.+3.*i,-3.+.8*i),1.35,"fire",4.,0.)
    await strip("burning",g.player.p+Vector2(5.,-2.5),[.3,.8,1.4,2.2,3.4],Vector2i(900,700),.5,Vector2(0.,-.1))
    calm_sea(3)
    for i in 2:g.r.loot.append({"id":7,"p":g.player.p+Vector2(-2.+4.*i,-5.),"count":1,"dropped":g.r.time-2.,"gun":0,"plans":1,"elite":false,"hold":0.,"sea":i==1})
    await strip("crate",g.player.p+Vector2(0.,-5.),[.3,.8,1.4,2.,2.6],Vector2i(700,500),.5,Vector2(0.,-.05))

func run():
    out=env("OUT","F:/ship-work/fx_files/tmp")+"/"
    DirAccess.make_dir_recursive_absolute(out)
    seed(902)
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=110
    g.dock.coral.diamonds=16
    g.dock.grade.fill(2)
    g.set_tier(int(env("TIER","2")))
    for word in OS.get_cmdline_user_args():await call("case_"+word if has_method("case_"+word) else word+"_case")
    print("LOOK done")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
