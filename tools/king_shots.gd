extends SceneTree
# Contact sheet of one king: every attack at its warning and its blow, the opening and the fall.
# ZONE=0..11 (8 the turtle, 9 the jellyfish, 10 the scorpion, 11 the Star Eater)  EVENTS=1 shows the two offers of that sea instead.
var g
var cells=[]
var names=[]
const CELL=Vector2i(340,476)
func _initialize():call_deferred("run")

func roll(seconds,steer=Vector2.ZERO):
    for i in ceili(seconds/.05):
        if g.mode=="pause":g.phase("play")
        g.steer=steer
        g.player.hp=g.player.max
        g.grant("shield",.3)
        g.clock+=.05
        g.fight(.05)
        g.age_effects(.05)
        g.boss_age=9.
        g.strike=maxf(0.,g.strike-.05)
        g.r.prize_at=INF
        if g.mode=="play":g.visuals(.05)
        g.ui.queue_redraw()
        if i%3==0:await process_frame

func snap(label):
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    if OS.get_environment("FULL")!="":img.save_png(ProjectSettings.globalize_path("res://../tmp/look/"+label+".png"))
    var part=img.get_region(Rect2i(0,int(img.get_height()*.14),img.get_width(),int(img.get_width()*CELL.y/float(CELL.x))))
    part.resize(CELL.x,CELL.y,Image.INTERPOLATE_LANCZOS)
    part.convert(Image.FORMAT_RGB8)
    cells.append(part)
    names.append(label)

func sheet(file):
    var cols=6
    var out=Image.create((CELL.x+4)*cols,(CELL.y+4)*ceili(cells.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,CELL),Vector2i((i%cols)*(CELL.x+4),int(i/cols)*(CELL.y+4)))
    out.save_png(ProjectSettings.globalize_path("res://../tmp/look/"+file+".png"))
    print("SHEET ",file," ",names)

func run():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/look"))
    seed(3)
    root.borderless=true
    root.size=Vector2i(1440,2560)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    var z=int(OS.get_environment("ZONE"))
    g.dock.hull=[0,1,2,3,4,10,7,15,17,16,18,15,15,15,15,15][z]
    g.dock.tiers[g.dock.hull]=3
    if OS.get_environment("EVENTS")!="":
        await events(z)
        quit()
        return
    g.sail(true,g.Coral.lair(z))
    g.r.start=true
    g.r.time=238.
    g.r.prize_at=INF
    g.r.next_wave=INF
    g.r.call_index=99
    g.enemies.clear()
    g.r.stream_at=INF
    # A voyage entered late first launches the prizes it skipped. Let them pass, then clear the water.
    for i in 6:
        g.fight(.05)
        g.r.prize_at=INF
    g.enemies.clear()
    g.r.loot.clear()
    g.r.extra_vortex=null
    for k in g.islands.size():g.islands[k][0]=-900.-60.*k
    g.r.boss=true
    var b=g.spawn(8,g.player.p+Vector2(3,-8.5),true)
    g.met_boss=b.id
    b.dir=1.6
    await roll(.3)
    g.kings.enter(g,b)
    b.king.next=INF
    await roll(1.2)
    await snap("%d_rest"%z)
    var done={}
    for act in g.kings.SCRIPT_OF[z].size():
        for a in g.kings.SCRIPT_OF[z][act]:
            if done.has(a[0]):continue
            done[a[0]]=true
            for key in ["shock_at","aim_at","open_until","drag_until","still_until","king"]:b.erase(key)
            g.kings.enter(g,b)
            b.king.act=act+1
            if act==3:b.last=true
            b.p=g.player.p+Vector2(2.5,-8.)
            b.v=Vector2.ZERO
            b.sunk=0.
            b.rush=0.
            b.hp=b.max
            g.shots.clear()
            g.enemies.assign([b])
            for k in g.islands.size():g.islands[k][0]=-900.-60.*k
            g.r.zones.clear()
            g.r.erase("sea")
            g.r.erase("fall")
            b.cast47=g.r.time
            g.kings.perform(g,b,a[0],b.p.direction_to(g.player.p))
            b.king.next=INF
            var way=Vector2(.8,-.3).normalized()
            await roll(1.05,way*.5)
            await snap("%d_%s_warn"%[z,a[0]])
            await roll(.75 if a[0] not in ["breach","swoop","whirl","devour","vanish"] else 1.9,way*.5)
            await snap("%d_%s_blow"%[z,a[0]])
            if a[0] in ["breach","swoop","whirl","devour","vanish","tidal","twin_tides"]:
                await roll(.8,way*.5)
                await snap("%d_%s_after"%[z,a[0]])
    # Badly hurt: a fifth of his health left.
    g.shots.clear()
    g.r.zones.clear()
    g.r.erase("sea")
    b.king.todo.clear()
    b.king.erase("move")
    b.sunk=0.
    b.fade=0.
    b.p=g.player.p+Vector2(1.,-7.)
    b.hp=int(b.max*.2)
    b.king.act=3
    b.king.next=INF
    await roll(1.5)
    await snap("%d_hurt"%z)
    g.shots.clear()
    g.r.zones.clear()
    g.r.erase("sea")
    b.king.todo.clear()
    b.king.erase("move")
    b.sunk=0.
    b.fade=0.
    b.p=g.player.p+Vector2(1.,-7.)
    g.kings.open(g,b,3.)
    await roll(.7)
    await snap("%d_open"%z)
    b.egg=true
    b.budget_time=0.
    b.budget=1e9
    b.ice=0.
    b.open_until=0.
    b.hp=1
    b.last=true
    b.budget_time=INF
    b.budget=1e9
    b.erase("boss_guard")
    g.r.timer.erase("boss_guard"+str(b.id))
    g.hit(b,999999.)
    await roll(.8)
    await snap("%d_fall1"%z)
    await roll(1.05)
    await snap("%d_fall2"%z)
    await roll(.9)
    await snap("%d_fall3"%z)
    if z==11:
        for k in 5:
            await roll(.75)
            await snap("%d_fall%d"%[z,4+k])
    sheet("king%d"%z)
    quit()

func events(z):
    var plan=g.tidings.OFFERS
    for zone in range(z,z+int(OS.get_environment("EVENTS"))):
        for id in plan[zone]:
            if OS.get_environment("ONLY")!="" and not OS.get_environment("ONLY").split(",").has(id):continue
            g.home()
            g.sail(false,zone*10+4)
            g.r.start=true
            g.r.time=30.
            g.r.prize_at=INF
            g.r.next_wave=INF
            g.r.call_index=99
            g.r.erase("stream")
            g.r.stream_at=INF
            g.enemies.clear()
            await roll(.3)
            var c=g.tidings.launch(g,id,g.player.p+Vector2(16,-15))
            await roll(.5)
            await snap(id+"_mark")
            g.r.calls.clear()
            g.tidings.close(g,c)
            if g.r.has("sea"):g.r.sea.fields.clear()
            g.enemies.clear()
            c=g.tidings.launch(g,id,g.player.p+Vector2(1.5,-7.5))
            await roll(1.3,Vector2(.05,-.12))
            await snap(id+"_first")
            await roll(1.1,Vector2(.05,-.12))
            await snap(id+"_near")
            await roll(1.6,Vector2(.1,-.5))
            await snap(id+"_go")
            if id=="vent":
                await roll(.75,Vector2(.1,-.6))
                await snap("vent_blast")
    sheet("events%d"%z)
