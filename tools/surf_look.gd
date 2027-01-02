extends "res://../tools/audit.gd"
# The sea and what moves on, stands in or falls into it, staged and filmed at the battle camera.
# OUT=folder S/godot --resolution 1440x2560 --path game --script ../tools/surf_look.gd -- wake night splash ...   TIER=0..2   Z=sea
# <word>.jpg is a strip of 100% cuts; <word>_full.jpg the whole frame of the last one.
func row(word,frames,each,where,size=Vector2i(700,700),steer=Vector2(0.,-1.),h=.3):
    var strip=Image.create(size.x*frames,size.y,false,Image.FORMAT_RGB8)
    var img
    for k in frames:
        await step(each,steer)
        img=await shot()
        var p=where.call() if where is Callable else where
        var at=(Vector2i(spot(p,h))-size/2).clamp(Vector2i.ZERO,img.get_size()-size)
        strip.blit_rect(img,Rect2i(at,size),Vector2i(k*size.x,0))
    strip.save_jpg(out+word+".jpg",.92)
    if env("FULL"):img.save_jpg(out+word+"_full.jpg",.92)
func sea(z,hull=5,tier=3):
    depart(z*10+4,hull,tier)
    empty_sea()
    bare()
    g.r.units=[]
    g.r.uniques=[]
    g.r.time=25.
func call_up(id,p):
    g.r.calls=g.r.get("calls",[])
    g.tidings.launch(g,id,p)
func astern(far):return func():return g.player.p-Vector2.from_angle(g.player.dir)*far

func look(word):
    var z=int(env("Z","0"))
    match word:
        "wake":
            sea(z)
            still(Vector2(4.,-9.),0)
            await step(60,Vector2(.15,-1.),4)
            await row("wake",3,14,astern(3.),Vector2i(900,1300),Vector2(.8,-.6))
        "wakefoe":
            sea(z)
            for k in 3:
                var e=g.deploy([0,1,4][k],g.player.p+Vector2(-4.+4.*k,-6.))
                e.hp=9999
            await step(50,Vector2(.15,-.4),4)
            await row("wakefoe",3,14,func():return g.player.p+Vector2(0.,-3.),Vector2i(1300,1100),Vector2(.1,-.3))
        "night":
            sea(z)
            g.r.time=g.r.limit*.95
            await step(60,Vector2(.15,-1.),4)
            await row("night",2,14,astern(3.),Vector2i(900,1200),Vector2(-.5,-.8))
        "bow":
            sea(z)
            g.player.dir=-.55
            await step(50,Vector2.from_angle(-.55),4)
            await row("bow",4,5,func():return g.player.p,Vector2i(900,760),Vector2.from_angle(-.55),1.)
        "splash":
            sea(z)
            await step(6)
            for k in 6:
                g.effect(g.player.p+Vector2(-4.+1.7*k,-4.5-.9*(k%2)),"spout")
                g.effects[-1].caliber=[.7,1.,1.2,.9,1.,1.4][k]
            await row("splash",7,4,g.player.p+Vector2(.2,-5.),Vector2i(1200,620),Vector2.ZERO,.9)
        "surge":
            sea(z)
            await step(6)
            for k in 3:g.effect(g.player.p+Vector2(-4.+4.*k,-5.-1.4*(k%2)),"splash")
            await row("surge",7,5,g.player.p+Vector2(.2,-5.4),Vector2i(1200,760),Vector2.ZERO,1.)
        "whirl":
            sea(z)
            await step(6)
            g.r.extra_vortex=[g.player.p+Vector2(1.,-6.5),g.r.time+9.,true,g.r.time]
            await step(24,Vector2.ZERO)
            var at=g.r.extra_vortex[0]
            await row("whirl%d"%z,3,10,at,Vector2i(1300,1100),Vector2.ZERO,0.)
        "skip":
            sea(z)
            for k in 3:still(Vector2([-5.5,-9.,5.5][k],[-3.,-4.5,-5.][k]),0,9999)
            g.r.units=[4,4]
            g.r.cool=[0.,0.]
            g.r.period=[1.3,1.3]
            g.r.boost=[0,0]
            await step(10,Vector2(0.,-.2))
            await row("skip",5,4,func():return g.player.p+Vector2(-3.,-1.5),Vector2i(900,700),Vector2(0.,-.2))
        "things":
            sea(z)
            await step(4)
            var p=g.player.p
            for k in 3:g.r.mines.append([p+Vector2(-4.+2.2*k,-3.),g.r.time+50.,1.])
            call_up("bells",p+Vector2(-1.,-8.))
            await step(30,Vector2.ZERO)
            await row("things%d"%z,1,2,p+Vector2(0.,-5.),Vector2i(1400,1300),Vector2.ZERO)
        "gates":
            sea(z)
            await step(4)
            call_up("gates",g.player.p+Vector2(0.,-6.))
            await step(24,Vector2.ZERO)
            await row("gates",2,6,g.player.p+Vector2(0.,-6.),Vector2i(1200,1100),Vector2.ZERO)
        "beacon":
            sea(z)
            await step(4)
            g.r.beacon=g.player.p+Vector2(1.5,-5.)
            g.r.fog=true
            await step(30,Vector2.ZERO)
            await row("beacon",3,12,g.r.beacon,Vector2i(1000,900),Vector2.ZERO)
        "wisp":
            sea(z)
            await step(4)
            call_up("wisp",g.player.p+Vector2(1.5,-5.))
            await step(24,Vector2.ZERO)
            await row("wisp",4,4,func():return g.r.calls[-1].p,Vector2i(700,700),Vector2.ZERO)
        "mist":
            depart(z*10+4,5,3)
            empty_sea()
            g.r.time=25.
            g.r.fog=false
            var was=g.r.zone
            await step(20)
            await full("mist_0")
            g.r.fog=true
            await step(70)
            await full("mist_1")
            g.r.beacon=g.player.p+Vector2(2.,-6.)
            await step(20,Vector2.ZERO)
            await full("mist_2")
            g.r.erase("beacon")
            g.grant("light",9.)
            await step(24,Vector2.ZERO)
            await full("mist_3")
        "lagoon":
            sea(z)
            var c=g.player.p
            g.islands.assign([[c.x+.4,c.y-8.,g.REACH.lagoon,"lagoon"],[c.x+600.,c.y,1.,"arch"],[c.x+700.,c.y,1.,"arch"]])
            g.render_map()
            await step(24,Vector2.ZERO,4)
            await row("lagoon%d"%z,1,2,c+Vector2(.4,-8.),Vector2i(1300,1200),Vector2.ZERO,.3)
        "sea":
            for k in numbers("Z",range(12)):
                sea(k)
                await step(30,Vector2(.2,-1.))
                await full("sea%02d"%k)
        "wear":
            for k in range(1,7):
                g.dock.wake=k
                sea(z,5,5)
                g.dock.wake=k
                await step(60,Vector2.from_angle(-.55),4)
                await row("wear%d"%k,1,2,astern(3.2),Vector2i(1000,900),Vector2.from_angle(-.55))
            g.dock.wake=0
        "port":
            g.dock.wakes=127
            g.home()
            g.ui.select_item("dock")
            g.ui.workshop("wear2",2)
            for k in numbers("K",[1,0]):
                g.dock.wake=k
                g.ui.picks[2]=k
                for i in 60:
                    g._process(DT)
                    if i%4==0:await process_frame
                await full("port%d"%k)
            g.dock.wake=0
            g.home()
        "chart":
            g.home()
            for c in numbers("C",[84,95]):
                g.dock.coral.cleared=c
                g.dock.coral.selected=c
                g.ui.sheet=""
                for i in 6:
                    g._process(DT)
                    await process_frame
                if g.ui.atlas:g.ui.atlas._process(.01)
                g.ui.select_item("chart")
                for i in 4:
                    g._process(DT)
                    g.ui.queue_redraw()
                    await process_frame
                g.ui.atlas.manual=true
                g.ui.atlas.front=mini(12,int(c/10)+1)*46.+2.5-float(env("BACK","0"))
                g.ui.atlas.stale=true
                for i in 40:
                    g.clock+=.05
                    if env("BACK"):g.ui.atlas.front=mini(12,int(c/10)+1)*46.+2.5-float(env("BACK"))
                    g.ui.atlas.step(.05)
                    g.visuals(.05)
                    g.ui.queue_redraw()
                    await process_frame
                await full("chart%d"%c)
        "king":
            depart(19,5,3)
            empty_sea()
            bare()
            g.r.units=[]
            g.r.uniques=[]
            g.kings.field(g,g.player.p+Vector2(0.,-7.),12.5,"whirl",9.)
            await step(30,Vector2.ZERO)
            await row("king",2,8,g.player.p+Vector2(0.,-5.),Vector2i(1400,1400),Vector2.ZERO)
    print("LOOK ",word)

func run():
    out=env("OUT","F:/ship-work/surf_files/shots")+"/"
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
    g.dock.coral.cleared=120
    g.set_tier(int(env("TIER","2")))
    for word in OS.get_cmdline_user_args():await look(word)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
