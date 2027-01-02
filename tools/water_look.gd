extends "res://../tools/ui_tour.gd"
# Every wave and every piece of ice of the game, staged and filmed at the battle camera.
# OUT=folder godot --resolution 1440x2560 --path game -s ../tools/water_look.gd -- tilt tide7 ...   no word films all
# Writes tmp/<OUT>/<word>_<n>.jpg at full size. TIER=0..2 picks the graphics level, CLEAN=1 hides the interface.
# The line LOOK <word> <number> is a print of the fight itself: it must not change when only the drawing does.
const STEP=1./30.
const WORDS=["tilt","tip_up","tide6","tide7","tide9","sweep","armada","surge","shell","floes","breath","spikes","hail","charge3","fall3","lock","froze","froze_beast","froze_sea","sea4","whale","plume","rise3","rise6","bow"]
var mark=0

func sail_on(seconds,steer=Vector2(.1,-.5),step=STEP):
    for i in ceili(seconds/step):
        if g.mode=="pause":g.phase("play")
        g.steer=steer
        g.player.hp=g.player.max
        g.r.next_wave=INF
        g.r.prize_at=INF
        g.r.calm=-1e9
        g.clock+=step
        g.fight(step)
        g.age_effects(step)
        g.visuals(step)
        if i%4==0:await process_frame
    mark=hash([mark,snappedf(g.player.p.x,.001),snappedf(g.player.p.y,.001),g.r.time,g.enemies.map(func(e):return [snappedf(e.p.x,.001),snappedf(e.p.y,.001),int(e.hp)])])

func depart(stop,hull=15):
    fresh(110,stop)
    seed(77)
    port.hull=hull
    rank(hull,3)
    g.home()
    g.map_seed=902
    g.sail(false,stop)
    if OS.get_environment("TIER"):g.set_tier(int(OS.get_environment("TIER")))
    g.rng.seed=77
    g.r.start=true
    g.r.time=34.
    ui.signs.learned=0xfffffff
    for i in 4:g.fight(.05)
    g.enemies.clear()
    g.r.loot.clear()

func bare():
    for k in g.islands.size():g.islands[k][0]=-900.-60.*k

func king(zone,act):
    depart(zone*10+9)
    g.r.boss=true
    g.r.boss_at=g.r.time
    var e=g.spawn(8,g.player.p+Vector2(1.,-8.),true)
    e.approaching=false
    bare()
    g.r.hints=g.kings.HINT.keys()
    g.r.openings=9
    await sail_on(.8,Vector2(.05,-.1))
    clean(e,act)
    return e

func clean(e,act):
    e.act={}
    g.kings.enter(g,e)
    e.king.act=act
    e.king.next=INF
    e.still_until=0.
    e.open_until=0.
    e.p=g.player.p+Vector2(1.,-8.)
    e.v=Vector2.ZERO
    g.r.zones.clear()
    for key in ["beam","tilt","errands","dropped"]:g.r.erase(key)
    for key in g.kings.water(g):g.r.sea[key].clear()

func does(e,what,act=2):
    clean(e,act)
    e.cast47=g.r.time
    g.kings.perform(g,e,what,e.p.direction_to(g.player.p))
    e.king.next=INF

# Full frames at the given moments after now.
func film(word,times,steer=Vector2(.1,-.4)):
    var was=0.
    for i in times.size():
        await sail_on(times[i]-was,steer)
        was=times[i]
        ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
        var pic=root.get_texture().get_image()
        pic.convert(Image.FORMAT_RGB8)
        pic.save_jpg(out+"%s_%d.jpg"%[word,i],.93)
    print("LOOK ",word," ",mark,"" if not OS.get_environment("TIER") else " quality %d scale %.2f"%[g.d.quality,root.scaling_3d_scale])

func foes(list,near=1.):
    for k in list.size():
        var e=g.deploy(list[k][0],g.player.p+list[k][1]*near)
        e.approaching=false
        e.p=g.player.p+list[k][1]*near

func run():
    var args=Array(OS.get_cmdline_user_args())
    root.borderless=true
    root.size=Vector2i(1440,2560)
    out=ProjectSettings.globalize_path("res://../tmp/"+(OS.get_environment("OUT") if OS.get_environment("OUT") else "water")+"/")
    DirAccess.make_dir_recursive_absolute(out)
    await process_frame
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    if OS.get_environment("TIER"):g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    ui=g.ui
    g.switch_port()
    port=g.dock
    port.path=""
    story=port.coral
    if OS.get_environment("TIER"):g.set_tier(int(OS.get_environment("TIER")))
    if OS.get_environment("CLEAN"):ui.hide()
    for word in (args if args else WORDS):
        mark=0
        await stage(word)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    g.queue_free()
    await process_frame
    quit()

func stage(word):
    match word:
        "tilt":
            depart(104)
            foes([[0,Vector2(-5,-7)],[1,Vector2(0,-5)],[4,Vector2(5,-7)]])
            await sail_on(.5,Vector2(0,-1))
            g.kings.jar.surge(g,PI-.25,2.3,false)
            await film(word,[1.0,1.5,1.9,2.15,2.4,2.7,3.1,3.6],Vector2(.3,-.6))
        "tip_up":
            # The same wave straight towards the reader, and away from him.
            depart(104)
            await sail_on(.5,Vector2(0,-1))
            g.kings.jar.surge(g,PI*.5,2.3,false)
            await film(word,[1.7,2.1,2.4,2.8],Vector2(.1,-.6))
            g.r.erase("tilt")
            g.kings.jar.surge(g,-PI*.5+.2,2.3,false)
            await film(word+"b",[1.7,2.1,2.4,2.8],Vector2(.1,-.6))
        "tide6","tide7","tide9","sweep":
            var e=await king({"tide6":6,"tide7":7,"tide9":11,"sweep":13}[word] if word in ["tide6","tide7"] else {"tide9":9,"sweep":10}[word],2)
            does(e,{"tide6":"tidal","tide7":"abyss","tide9":"tide","sweep":"sweep"}[word])
            await film(word,[.7,1.3,1.8,2.2,2.6,3.0,3.6,4.4],Vector2(.2,-.1))
        "armada":
            depart(25)
            g.kings.tide_from(g,g.player.p+Vector2(6,-8),2.1,1.9)
            await film(word,[.8,1.5,2.,2.4,2.9,3.5])
        "surge":
            depart(34,6)
            g.pilot=6
            foes([[0,Vector2(-3,-4)],[1,Vector2(3.5,-3)],[4,Vector2(4,3)],[0,Vector2(-4,3)]])
            await sail_on(.3)
            g.r.barrage=[]
            for i in 5:g.r.barrage.append([g.player.p,g.player.p+Vector2(0,-6),g.r.time+9.+i])
            g.rules.signature(g)
            g.r.barrage.clear()
            await film(word,[.08,.2,.35,.5,.65,.8,1.,1.5])
        "shell":
            var e=await king(8,2)
            does(e,"shell_spin")
            await film(word,[.7,1.3,1.7,2.1,2.5,3.])
        "floes":
            depart(104)
            bare()
            var e=g.foes.send(g,"breaker",g.player.p+Vector2(4.,-3.))
            e.approaching=false
            e.p=g.player.p+Vector2(4.,-3.)
            e.around=false
            e.next=0.
            await film(word,[1.2,2.2,3.2,4.2,5.2,6.2,8.,10.],Vector2(.1,-.9))
        "breath","spikes","hail","charge3":
            var e=await king(3,2)
            does(e,{"charge3":"ice_charge"}.get(word,word))
            await film(word,{"breath":[.8,1.3,1.5,1.7,2.1,2.8],"spikes":[.6,1.,1.3,1.6,1.9,2.4],"hail":[.9,1.5,1.9,2.2,2.6,3.2],"charge3":[.6,1.3,1.6,1.9,2.2,2.8]}[word],Vector2(.3,-.1))
        "fall3":
            var e=await king(3,3)
            e.last=true
            e.hp=1
            e.budget_time=INF
            e.budget=1e9
            e.erase("boss_guard")
            g.r.timer.erase("boss_guard"+str(e.id))
            g.hit(e,999999.)
            await film(word,[.4,1.,1.6,1.85,2.1,2.6],Vector2(.05,-.05))
        "lock":
            depart(34)
            bare()
            for i in 6:g.kings.field(g,g.player.p+Vector2(1.5,-6.)+Vector2.from_angle(i*TAU/6.)*2.7,.95,"floe",28.)
            await film(word,[1.,2.,3.,4.],Vector2(.05,-.3))
        "froze":
            depart(34)
            foes([[0,Vector2(-4,-4)],[1,Vector2(3.5,-5)],[4,Vector2(5,2)],[2,Vector2(-4.5,3)]])
            await sail_on(.4)
            for e in g.enemies:g.chill(e,2.6)
            await film(word,[.06,.2,.5,1.2,2.2,2.55,2.75,3.],Vector2(.05,-.1))
        "froze_beast":
            var e=await king(1,1)
            g.foes.send(g,"croc",g.player.p+Vector2(-4,-2)).approaching=false
            g.enemies[-1].p=g.player.p+Vector2(-4,-2)
            await sail_on(.3)
            for f in g.enemies:g.chill(f,3.)
            await film(word,[.1,.4,1.,1.45,1.8],Vector2(.05,-.1))
        "froze_sea":
            depart(4)
            foes([[0,Vector2(-4,-4)],[1,Vector2(3.5,-5)],[4,Vector2(5,2)],[2,Vector2(-4.5,3)]])
            await sail_on(.4)
            g.grant("freeze",2.5)
            await film(word,[.1,.5,1.5,2.4,2.7],Vector2(.05,-.1))
        "sea4":
            for k in 3:
                depart(31+2*k)
                await sail_on(1.2+2.*k,Vector2(.3,-1.))
                await film(word+"abc"[k],[.1,.9,1.8],Vector2(.3,-1.))
        "whale":
            depart(13)
            foes([[4,Vector2(-4.6,-5.5)],[1,Vector2(-2.6,-4.5)],[1,Vector2(-6.4,-4)]])
            g.r.uniques=[16]
            g.r.grades.fill(2)
            await film(word,[.6,1.,1.3,1.6,2.,2.6],Vector2(.05,-.1))
        "plume":
            depart(4)
            for k in 3:g.effect(g.player.p+Vector2(-4.+4.*k,-5.),["spout","splash","spout"][k])
            await film(word,[.1,.3,.55,.9])
        "bow":
            depart(104)
            await sail_on(1.5,Vector2(.5,-1.))
            await film(word,[.5,1.2],Vector2(-.8,-.6))
        "rise3","rise6":
            var e=await king(int(word.right(1)),1)
            g.arrive(e)
            for i in 7:
                for k in 12:
                    g.clock+=STEP
                    g.animate_arrival(STEP)
                ui.queue_redraw()
                await process_frame
                await RenderingServer.frame_post_draw
                root.get_texture().get_image().save_jpg(out+"%s_%d.jpg"%[word,i],.93)
            g.close_arrival()
            print("LOOK ",word)
