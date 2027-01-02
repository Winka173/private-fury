extends SceneTree
# The Living Chart from the battle camera.  S/godot --resolution 1440x2560 --path game --script ../tools/chart_shots.gd -- stages pen foes beast maker last
# Each word writes tmp/look/chart_<word>.jpg: a sheet of frames. FULL=1 also keeps every frame at full size, CELL=480 is the width of one frame.
var g
var cells=[]
var names=[]
var wide=int(OS.get_environment("CELL") if OS.get_environment("CELL") else "400")
const DT=1./30.
func _initialize():call_deferred("run")

func roll(seconds,steer):
    for i in ceili(seconds/DT):
        g.steer=steer if steer is Vector2 else steer.call()
        g.player.hp=g.player.max
        g.clock+=DT
        g.r.next_wave=INF
        g.r.prize_at=INF
        g.r.calm=-1e9
        g.r.cool.fill(9.)
        if g.mode=="pause":g.phase("play")
        g.fight(DT)
        g.age_effects(DT)
        g.visuals(DT)
        if i%3==0:await process_frame

func snap(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    if OS.get_environment("FULL"):img.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/full_%s.jpg"%label.replace(" ","_")),.92)
    img.resize(wide,wide*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
    cells.append(img)
    names.append(label)

func sheet(word,cols):
    if cells.is_empty():return
    var size=cells[0].get_size()+Vector2i(4,4)
    var out=Image.create(size.x*cols,size.y*ceili(cells.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cells[i].get_size()),Vector2i((i%cols)*size.x,int(i/cols)*size.y))
    out.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/chart_%s.jpg"%word),.9)
    print("CHART ",word," ",names)
    cells.clear()
    names.clear()

func depart(stop):
    g.home()
    g.sail(false,stop)
    g.r.start=true
    g.r.time=34.
    g.r.call_index=99
    g.ui.signs.learned=(1<<62)-1
    for i in 4:g.fight(DT)
    g.enemies.clear()

func king(stop):
    depart(stop)
    g.r.boss=true
    g.r.boss_at=g.r.time
    var e=g.spawn(8,g.player.p+Vector2(1.,-8.),true)
    e.approaching=false
    g.r.hints=g.kings.HINT.keys()
    g.r.openings=9
    await roll(.6,Vector2(.05,-.1))
    return e

func strip(e,name_of,act,times,steer):
    e.p=g.player.p+Vector2(1.5,-8.5)
    e.act={}
    e.hp=e.max*[1.,.6,.3,.25][act-1]
    e.king.act=act
    e.king.todo.clear()
    e.king.erase("move")
    e.still_until=0.
    e.away=[0.,0.]
    e.open_until=0.
    g.r.zones.clear()
    for key in ["sheet","way_out"]:g.r.erase(key)
    for key in g.kings.water(g):g.r.sea[key].clear()
    await roll(.5,steer)
    e.cast47=g.r.time
    g.kings.perform(g,e,name_of,e.p.direction_to(g.player.p))
    e.king.next=g.r.time+99.
    var was=0.
    for t in times:
        await roll(t-was,steer)
        was=t
        await snap("%s %.1f"%[name_of,t])

func run():
    seed(5)
    root.borderless=true
    if OS.get_environment("SIZE"):root.size=Vector2i(int(OS.get_environment("SIZE").get_slice("x",0)),int(OS.get_environment("SIZE").get_slice("x",1)))
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=120
    g.ui.prefs().calm=0
    g.dock.hull=15
    g.dock.tiers[15]=3
    var words=OS.get_cmdline_user_args()
    if "stages" in words:
        for stop in [110,112,115,117]:
            depart(stop)
            for k in 3:g.deploy([0,1,4][k],g.player.p+Vector2(-5.+5.*k,-7.+2.*(k%2)))
            g.r.time=26. if stop<115 else 70.
            await roll(1.6,Vector2(.3,-1.))
            await snap("stage %d"%(stop+1))
        for kind in ["port","village","lagoon","arch","palm","palm"]:
            depart(113)
            g.islands.clear()
            g.islands=[[900.,0.,2.4,"palm"],[900.,90.,2.4,"palm"],[g.player.p.x+.5,g.player.p.y-5.5-(1.5 if kind in ["port","village","lagoon"] else 0.),g.REACH[kind],kind]] if names.size()<9 else [[g.player.p.x+.5,g.player.p.y-5.5,g.REACH[kind],kind]]
            g.render_map()
            await roll(.3,Vector2.ZERO)
            await snap("isle "+kind)
        sheet("stages",5)
    if "pen" in words:
        # An island that stands up as the ship comes near, then the three things the pen does.
        depart(113)
        g.islands.clear()
        g.islands=[[900.,0.,2.4,"palm"],[900.,90.,2.4,"palm"],[g.player.p.x+2.,g.player.p.y-15.5,g.REACH.village,"village"]]
        g.render_map()
        for i in 5:
            await roll(.1 if i==0 else .62,Vector2(-.02,-1.))
            await snap("rise %d"%i)
        for what in ["reef_row","rub","wind"]:
            depart(114)
            for k in 2:g.deploy([0,1][k],g.player.p+Vector2(-4.+8.*k,-8.)).approaching=false
            await roll(.5,Vector2(0.,-1.))
            if what=="rub":g.kings.map.rub(g,g.kings.ahead(g,1.5),-PI*.5+1.1,2.2,24.)
            else:g.kings.map.call(what,g)
            for t in [[.7,.6,.6,.5,.9],[.9,1.1,.45,.45,.8],[.6,.6,.8,1.2,1.2]][["reef_row","rub","wind"].find(what)]:
                await roll(t,Vector2(.25,-.8) if what!="wind" else Vector2(0.,-1.))
                await snap("%s %.1f"%[what,g.r.time-34.])
        sheet("pen",5)
    if "foes" in words:
        for kind in ["squid","kite"]:
            depart(113)
            var e=g.foes.send(g,kind,g.player.p+Vector2(4.,-6.))
            e.approaching=false
            e.p=g.player.p+Vector2(3.,-6.)
            e.next=g.r.time+.3
            for i in 5:
                await roll(.62,Vector2(.1,-.3))
                await snap("%s %d"%[kind,i])
        sheet("foes",5)
    if "beast" in words:
        var e=await king(114)
        await roll(.8,Vector2(.1,-.1))
        await snap("flat")
        await strip(e,"sketches",1,[.8,1.4,1.7],Vector2(.2,-.1))
        await strip(e,"spouts",1,[.8,1.3,2.2],Vector2(.2,-.1))
        e.king.act=2
        for i in 2:
            await roll(.35,Vector2(.1,-.1))
            await snap("rises %d"%i)
        await strip(e,"fold",2,[1.,1.72,1.85],Vector2(.2,-.1))
        await strip(e,"loops",2,[1.3,1.8,2.2],Vector2(.2,-.1))
        await strip(e,"charge",3,[.8,1.5,2.],Vector2(.2,-.1))
        sheet("beast",6)
    if "maker" in words:
        var e=await king(119)
        await roll(1.5,Vector2(.1,-.1))
        await snap("rest")
        await strip(e,"measure",1,[1.,1.5,1.7],Vector2(.3,-.1))
        await strip(e,"stab",1,[.9,1.5,1.8],Vector2(.3,-.1))
        await strip(e,"compass",1,[.8,1.9,2.7],Vector2(.2,.1))
        await strip(e,"redraw",2,[.6,1.3,1.95],Vector2(.3,.1))
        await strip(e,"hem",2,[1.,1.9,3.7],Vector2(.1,.1))
        await strip(e,"rubout",3,[1.2,2.3,3.4],Vector2(.3,.1))
        await strip(e,"stamp",3,[1.3,1.95,2.5],Vector2(.3,.1))
        sheet("maker",6)
    if "last" in words or "fall" in words:
        var e=await king(119)
        e.king.act=3
        await roll(.6,Vector2(.1,-.1))
        g.kings.map.spared(g,e)
        for t in [.8,1.2,1.6]:
            await roll(t,Vector2(.1,-.1))
            await snap("candle %.1f"%t)
        g.r.sheet.fire.born-=8.
        for t in [.5,1.5,1.5]:
            await roll(t,Vector2(.1,-.1))
            await snap("fire %.1f"%t)
        g.r.timer.clear()
        e.hp=1.
        g.hit(e,99999.)
        g.kings.begin_fall(g,e) if not g.r.has("fall") else null
        for t in [.5,.9,.8,.9,1.2,1.1,1.1]:
            await roll(t,Vector2(.1,-.1))
            await snap("fall %.1f"%(g.r.time-g.r.fall.born if g.r.has("fall") else -1.))
        sheet("last",7)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
