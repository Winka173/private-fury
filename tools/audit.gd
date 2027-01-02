extends SceneTree
# Capture tool for the quality review: every thing on purpose, at 1440x2560, full frames or 100% cuts.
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

func at_sea():
    for z in numbers("Z",range(12)):
        depart(z*10+4,[0,1,2,5,8,10,15,16,19,20,23][z],[2,2,3,3,3,4,4,5,5,5,5][z])
        g.r.time=20.
        quiet=false
        for k in 5:g.deploy([0,1,4,0,2][k],g.player.p+Vector2(-5.5+2.6*k,-7.5+4.5*(k%2)))
        for k in 3:
            await roll([1.6,2.4,3.0][k],Vector2([.3,.9,-.5][k],-1.))
            await full("sea%02d_day%d"%[z,k])
        g.r.time=g.r.limit*.94
        quiet=true
        await roll(1.6,Vector2(.3,-1.))
        await full("sea%02d_night"%z)
        # Water alone, no hull in the way: what the surface itself looks like.
        g.enemies.clear()
        empty_sea()
        bare()
        g.r.time=30.
        await roll(1.,Vector2(.2,-1.))
        await full("sea%02d_water"%z)
        dressed()

func isles():
    for z in numbers("Z",range(12)):
        depart(z*10+4)
        bare()
        for kind in Array(env("KINDS","village,port,lagoon,arch,palm,palm2").split(",")):
            var k=kind.trim_suffix("2")
            var c=g.player.p
            g.player.v=Vector2.ZERO
            g.enemies.clear()
            g.islands.assign([[c.x+.4,c.y-8.,g.REACH.get(k,2.45),k],[c.x+600.,c.y,1.,"arch"],[c.x+700.,c.y,1.,"arch"]] if not kind.ends_with("2") else [[c.x+600.,c.y,1.,"arch"],[c.x+.4,c.y-8.,g.REACH.get(k,2.45),k],[c.x+700.,c.y,1.,"arch"]])
            g.render_map()
            await step(24,Vector2.ZERO,4)
            await cut("isle%02d_%s"%[z,kind],c+Vector2(.4,-8.),Vector2i(1200,1100),.8)
        if env("NIGHT"):
            g.r.time=g.r.limit*.97
            await step(20,Vector2.ZERO,4)
            await cut("isle%02d_night"%z,g.player.p+Vector2(.4,-8.),Vector2i(1200,1100),.8)
        dressed()

func ships():
    for h in numbers("HULLS",range(25)):
        for t in numbers("TIERS",[1,3,5]):
            depart(3,h,t)
            empty_sea()
            bare()
            g.player.dir=-.55
            await step(40,Vector2.from_angle(-.55),4)
            await cut("ship%02d_t%d"%[h,t],g.player.p,Vector2i(900,760),1.)
            if t==5:
                g.player.dir=-2.2
                await step(36,Vector2.from_angle(-2.2),4)
                await cut("ship%02d_t%d_b"%[h,t],g.player.p,Vector2i(900,760),1.)
            dressed()

func salvos():
    for h in numbers("HULLS",range(25)):
        depart(3,h,4)
        empty_sea()
        g.r.units=[]
        for k in 4:
            var e=g.spawn([0,1,4,2][k],g.player.p+[Vector2(-4,-6),Vector2(3.5,-7),Vector2(5,1),Vector2(-5,2)][k])
            e.dir=[.4,2.7,-.5,.5][k]
            e.reload=99.
            e.hp=99999
            e.max=99999
        await roll(.5,Vector2(.2,-1.))
        g.r.charge=100.
        g.unleash()
        var was=0.
        for t in [.2,.6,1.,1.5,2.2,3.2]:
            await roll(t-was,Vector2(.2,-1.))
            was=t
            await full("salvo%02d_%d"%[h,int(t*10)])

func decks():
    for gun in 8:
        for q in 4:
            g.dock.grade[gun]=q
        for q in numbers("TIERS",[0,1,2,3]):
            depart(3,5,5)
            empty_sea()
            bare()
            g.r.units.fill(gun)
            g.r.grades.fill(q)
            g.r.cool.fill(99.)
            g.player.dir=-.35
            await step(24,Vector2.from_angle(-.35),4)
            await cut("deck_gun%d_q%d"%[gun,q],g.player.p,Vector2i(700,560),1.)
            dressed()

func still(p,role=0,hp=900):
    var e=g.spawn(role,g.player.p+p)
    e.dir=-1.5
    e.reload=99.
    e.hp=hp
    e.max=hp
    return e

func guns():
    for gun in 8:
        if not wanted(gun):continue
        depart(3,5,3)
        empty_sea()
        g.r.uniques=[]
        g.r.units.fill(-1)
        g.r.units=[gun,gun]
        g.r.cool=[0.,0.]
        g.r.period=[1.,1.]
        g.r.boost=[0,0]
        g.r.grades.fill(2)
        still(Vector2(-4.6,-1.6))
        still(Vector2(-6.2,-5.))
        still(Vector2(-1.5,-7.2),1)
        still(Vector2(4.6,-3.),1)
        for k in 16:
            await step(3,Vector2(0.,-1.))
            await full("gun%d_%02d"%[gun,k])

func uniques():
    for id in 18:
        if not wanted(id):continue
        depart(13,5,3)
        empty_sea()
        g.r.units=[]
        g.r.uniques=[id]
        g.r.ready={}
        g.r.ready[id]=g.r.time+.3
        still(Vector2(-4.,-3.5),4,4000)
        still(Vector2(-2.6,-6.),1,4000)
        still(Vector2(3.5,-4.5),0,4000)
        still(Vector2(5.,1.5),0,4000)
        for k in 20:
            await step(6,Vector2(.05,-.6))
            await full("unique%02d_%02d"%[id,k])

func foe_at(kind,p):
    var e=g.foes.send(g,kind,g.player.p+p)
    e.approaching=false
    e.p=g.player.p+p
    e.ambush_until=0.
    e.next=g.r.time+.3
    return e
func foes():
    for kind in g.foes.KINDS:
        if not wanted(kind):continue
        var stop=3
        for z in g.Coral.FOES.size():
            if kind in g.Coral.FOES[z]:
                stop=z*10+5
                break
        depart(stop,5,3)
        empty_sea()
        g.r.units=[]
        g.r.uniques=[]
        var e=foe_at(kind,Vector2(3.6,-6.))
        e.hp=99999
        e.max=99999
        for k in 14:
            await step(12,Vector2(.05,-.25))
            await full("foe_%s_%02d"%[kind,k])
        if e.hp>0:
            e.p=g.player.p+Vector2(2.5,-5.)
            e.sunk=0.
            e.erase("veil")
            e.state="show"
            await step(6,Vector2(.05,-.25))
            e.hp=1
            g.hit(e,999.)
            for k in 7:
                await step([2,5,8,10,15,20,30][k],Vector2(.05,-.25))
                await full("foe_%s_x%d"%[kind,k])

# The ordinary hulls: every role, sailing, struck, sinking.
func ranks():
    for role in 10:
        if role==8 or not wanted(role):continue
        depart(24,5,3)
        empty_sea()
        g.r.units=[]
        g.r.uniques=[]
        var e=g.deploy(role,g.player.p+Vector2(3.,-5.))
        e.approaching=false
        e.p=g.player.p+Vector2(3.,-5.)
        e.hp=9999
        e.max=9999
        for k in 6:
            await step(12,Vector2(.05,-.3))
            await full("rank%d_%02d"%[role,k])
        e.hp=1
        g.hit(e,999.)
        for k in 7:
            await step([2,5,8,10,15,20,30][k],Vector2(.05,-.3))
            await full("rank%d_x%d"%[role,k])

# Thirty frames a second, cut round one thing.
func film():
    for row in [["turn",5],["gust",16],["skiff",0]]:
        if not wanted(row[0]):continue
        depart(3,row[1],5)
        empty_sea()
        bare()
        await step(30,Vector2(0.,-1.),3)
        for k in 24:
            await step(2,Vector2(1.,.3))
            await cut("film_%s_%02d"%[row[0],k],g.player.p,Vector2i(700,700),1.)
        dressed()
    for kind in env("KINDS","ray,flyer,croc,spitter,siren,eel,angler,comet,owl").split(","):
        if not wanted("beasts"):continue
        depart(3,5,3,false)
        empty_sea()
        bare()
        var e=foe_at(kind,Vector2(2.5,-5.))
        e.next=INF
        e.hp=99999
        await step(20,Vector2(0.,-.3),3)
        for k in 16:
            await step(2,Vector2(0.,-.3))
            await cut("film_%s_%02d"%[kind,k],e.p,Vector2i(560,560),.5)
        dressed()

# The three bows close up and in flight; then what a ship can wear, at sea in a fight.
func bows():
    for bow in 3:
        g.dock.bow=bow
        depart(3,1,3,false)
        g.r.bow=bow
        empty_sea()
        still(Vector2(-5.,-1.5),0,9999)
        for k in 10:
            await step(6)
            await cut("bow%d_%02d"%[bow,k],g.player.p+Vector2(-1.5,0.),Vector2i(900,700),1.)
func wears():
    for row in [["skin",11],["flag",9],["wake",6],["prow",8]]:
        for k in row[1]:
            g.dock.set(row[0],k)
            depart(3,5,5)
            empty_sea()
            bare()
            await step(50,Vector2.from_angle(-.55),4)
            await cut("wear_%s%d"%[row[0],k],g.player.p,Vector2i(1000,800),1.)
            dressed()
        g.dock.set(row[0],0)
func nights():
    for z in numbers("Z",range(12)):
        depart(z*10+4)
        bare()
        var c=g.player.p
        g.islands.assign([[c.x+.4,c.y-8.,g.REACH.get("village",2.45),"village"],[c.x+600.,c.y,1.,"arch"],[c.x+700.,c.y,1.,"arch"]])
        g.render_map()
        g.r.time=g.r.limit*.97
        await step(24,Vector2.ZERO,4)
        await full("night%02d"%z)
        dressed()

func run():
    out=env("OUT","F:/ship-work/audit_files/raw")+"/"
    DirAccess.make_dir_recursive_absolute(out)
    only=Array(env("ONLY").split(",",false))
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
    g.dock.coral.cleared=120
    g.dock.coral.diamonds=16
    g.dock.grade.fill(2)
    g.set_tier(2)
    for word in OS.get_cmdline_user_args():
        var was=Time.get_ticks_msec()
        match word:
            "sea":await at_sea()
            "isle":await isles()
            "ship":await ships()
            "salvo":await salvos()
            "deck":await decks()
            "foe":await foes()
            "rank":await ranks()
            "gun":await guns()
            "unique":await uniques()
            "film":await film()
            "bow":await bows()
            "wear":await wears()
            "night":await nights()
        print("AUDIT ",word," ",(Time.get_ticks_msec()-was)/1000," s")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
