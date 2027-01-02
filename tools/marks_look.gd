extends "fx_look.gd"
# Strips at 100% of every danger mark: rulers' attacks, falling shells, lanes and fans on each sea, the drifting dark, the great battle, the forts.
# S/godot --resolution 1440x2560 --path game --script ../tools/marks_look.gd -- rulers seas foes dark fleet fort
# KING=fins,weave   Z=0,3,4   KINDS=whaler,croc   TIER=0..2   OUT=folder   FAST=1 smaller strips
const ACTS=[[0,"charge"],[0,"broadside"],[1,"fins"],[4,"fire_rings"],[4,"wings"],[5,"phantoms"],[5,"souls"],[6,"tidal"],[7,"devour"],[8,"lunge"],[9,"stings"],[10,"weave"],[10,"crown"],[10,"pincers"],[11,"swallow"],[11,"claws"],[11,"gaze"],[13,"sweep"]]

func clear_sea(e):
    e.king.next=INF
    e.king.todo.clear()
    g.r.zones.clear()
    for key in g.kings.water(g):g.r.sea[key].clear()

func case_rulers():
    for row in ACTS:
        if env("KING")!="" and not (row[1] in env("KING").split(",")):continue
        var e=await lair(row[0])
        if e==null:continue
        clear_sea(e)
        e.king.act=int(env("ACT","3"))
        seed(77)
        g.rng.seed=77
        await step(10)
        g.kings.perform(g,e,row[1],e.p.direction_to(g.player.p))
        e.king.next=INF
        var at=Array(env("AT",".35,.8,1.25,1.6,1.9,2.4").split(",")).map(func(x):return float(x))
        await strip("king_%s"%row[1],func():return g.player.p+Vector2(.4,-3.2),at,Vector2i(1100,1300),.5,Vector2(.05,-.15))

# The three plain shapes side by side on the water of each sea: a shell, a lane, a fan, and a way out.
func case_seas():
    g.dock.coral.cleared=g.Coral.STAGES
    for z in numbers("Z",range(12)):
        calm_sea(z*10+4)
        await step(20)
        var p=g.player.p
        for t in 2:g.danger(p+Vector2(-3.4+3.4*t,-3.-3.4*t),2.5 if t==0 else 1.7,1.6,0,false)
        g.danger(p+Vector2(-3.8,-8.6),2.2,1.6,0,true)
        g.kings.lane(g,p+Vector2(5.6,-12.),PI*.56,13.,1.2,1.6,0.)
        g.kings.fan(g,p+Vector2(.8,-11.),PI*.56,8.,.42,1.6,0.)
        g.r.way_out={"p":p,"dir":.1,"span":6.,"until":g.r.time+2.}
        await strip("sea%02d"%z,func():return p+Vector2(.6,-5.4),[.3,.8,1.35,1.7],Vector2i(1200,1200),.1,Vector2(0.,-.02))

# The Star Eater whole: the eclipse behind its head and the mouth in its chest.
func case_eater():
    var e=await lair(11)
    clear_sea(e)
    await step(20)
    bare()
    await strip("eater_rest",func():return e.p+Vector2(0.,-5.),[.1,.5],Vector2i(1300,1300),.5,Vector2(.05,-.15))
    dressed()
    g.kings.perform(g,e,"swallow",e.p.direction_to(g.player.p))
    e.king.next=INF
    await strip("eater",func():return e.p+Vector2(0.,-5.),[.6,1.4,2.2,3.],Vector2i(1300,1300),.5,Vector2(.05,-.15))

func case_foes():
    g.dock.coral.cleared=g.Coral.STAGES
    for kind in env("KINDS","whaler,croc,spitter,siren,lantern,miner,angler,comet,owl,volt,chime,kite").split(","):
        var stop=3
        for z in g.Coral.FOES.size():
            if kind in g.Coral.FOES[z]:stop=z*10+5
        calm_sea(stop)
        var e=foe(kind,Vector2(3.2,-6.))
        await strip("foe_%s"%kind,func():return g.player.p+Vector2(1.,-3.),[1.,1.6,2.2,2.8,3.4,4.,4.6],Vector2i(1100,1100),.3,Vector2(.05,-.2))
func foe(kind,p):
    var e=g.foes.send(g,kind,g.player.p+p)
    e.approaching=false
    e.p=g.player.p+p
    e.ambush_until=0.
    e.next=g.r.time+.3
    e.hp=99999
    e.max=99999
    return e

func case_dark():
    calm_sea(95)
    g.r.shades=[{"p":g.player.p+Vector2(-3.4,-4.4),"v":Vector2(.9,.35),"born":g.r.time-2.,"until":g.r.time+20.,"in":0.,"seed":1.3}]
    await strip("dark",func():return g.player.p+Vector2(-1.6,-3.4),[.3,.6,.9,1.2,1.5],Vector2i(1200,1200),.3,Vector2(.02,-.05))

func case_fleet():
    # The great battle after the sides have met, then its flagship called in at once and put before the camera.
    if g.mode!="home":g.home()
    g.dock.hull=10
    g.dock.tiers[10]=4
    g.ui.signs.learned=(1<<30)-1
    g.sail(false,-1,"armada1")
    g.r.start=true
    for i in 260:
        g.player.hp=g.player.max
        g._process(.05)
        if i%6==0:await process_frame
    await strip("fleet",func():return g.player.p+Vector2(0.,-1.),[.1,.8,1.6],Vector2i(1200,1200))
    g.armada.call_flagship(g)
    await step(40,Vector2(0.,-.2),4)
    for e in g.enemies:
        if e.has("flagship"):
            e.p=g.player.p+Vector2(-1.,-6.5)
            e.post=e.p
            await strip("flagship",func():return e.p,[.2,1.,1.8,2.6],Vector2i(1200,1200))

func case_fort():
    for row in [[0,["mortars","culverin"]],[1,["boom","fork"]],[6,["shock"]]]:
        if g.mode!="home":g.home()
        g.dock.hull=5
        g.dock.tiers[5]=3
        g.sail(false,-1,"fort1")
        g.r.start=true
        g.r.time=5.
        for i in row[0]:
            while g.siege.target_of(g)==null:
                g.r.siege.wake=0.
                g.r.siege.next=INF
                await step(1,Vector2.RIGHT,1,.04)
            g.siege.target_of(g).hp=1
            g.hit(g.siege.target_of(g),50.)
            g.r.siege.wake=0.
        g.r.siege.next=INF
        g.r.siege.patrol=INF
        await step(100,Vector2(1.,0.),3,.04)
        for what in row[1]:
            g.player.p=g.siege.here(Vector2(-2.,9.))
            g.player.dir=0.
            g.r.zones.clear()
            g.r.erase("sea")
            g.r.siege.todo.clear()
            await step(3,Vector2(1.,0.))
            g.siege.perform(g,what)
            await strip("fort_%s"%what,func():return g.player.p+Vector2(0.,-4.),[.4,.9,1.4,1.9],Vector2i(1200,1300),.3,Vector2(.3,0.))
