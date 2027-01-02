extends SceneTree
# Pictures of the two campaigns. SHOT picks what, FORT=0..2, SIZE=1080x1920.
#   card      the painting of the fortress for cards and the book, written to game/art/paint/fortN.png
#   acts      entrance, every act, every stage of damage          attacks   each attack: its mark, then its blow
#   fall      the collapse, a strip of frames                      parts     how each part comes down
#   hunt      the rest between two rulers                          ends      the two result screens
# Sheets go to tmp/look/siege_<SHOT>_<FORT>.png. FULL=1 also keeps every single picture.
var g
var cells=[]
var names=[]
const CELL=Vector2i(405,720)
func _initialize():call_deferred("run")
func env(key,other):return OS.get_environment(key) if OS.get_environment(key)!="" else other

func step(dt,steer):
    if g.mode=="pause":g.phase("play")
    g.steer=steer
    g.player.hp=maxi(g.player.hp,int(g.player.max*.6))
    g._process(dt)

func roll(seconds,steer=Vector2.ZERO,dt=.04):
    for i in ceili(seconds/dt):
        step(dt,steer)
        if i%3==0:await process_frame

func snap(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    if OS.get_environment("FULL")!="":img.save_png(ProjectSettings.globalize_path("res://../tmp/look/siege_%s.png"%label))
    img.resize(CELL.x,roundi(CELL.x*img.get_height()/float(img.get_width())),Image.INTERPOLATE_LANCZOS)
    img.convert(Image.FORMAT_RGB8)
    cells.append(img)
    names.append(label)

func sheet(file,cols=5):
    var tall=cells[0].get_height()
    var out=Image.create((CELL.x+4)*mini(cols,cells.size()),(tall+4)*ceili(cells.size()/float(cols)),false,Image.FORMAT_RGB8)
    for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cells[i].get_size()),Vector2i((i%cols)*(CELL.x+4),int(i/cols)*(tall+4)))
    out.save_png(ProjectSettings.globalize_path("res://../tmp/look/"+file+".png"))
    print("SHEET ",file," ",names)
    cells.clear()
    names.clear()

func open_fort(n,hull=5):
    g.home()
    g.dock.hull=hull
    g.dock.tiers[hull]=3
    g.dock.levels[hull]=mini(60,[22,50,60][n])
    g.sail(false,-1,"fort%d"%n)
    g.r.start=true

func skip_to(part):
    # Everything before this part lies in ruins already.
    for i in part:
        while g.siege.target_of(g)==null:
            g.r.siege.wake=0.
            g.r.siege.next=INF
            step(.04,Vector2.RIGHT)
        g.siege.target_of(g).hp=1
        g.hit(g.siege.target_of(g),50.)
        g.r.siege.wake=0.
    g.r.siege.next=INF
    g.r.siege.patrol=INF
    await roll(4.,Vector2(1.,0.))
    g.r.siege.wake=0.
    await roll(.6)
    g.r.loot.clear()

func place(x,z,dir):
    g.player.p=g.siege.here(Vector2(x,z))
    g.player.dir=dir
    g.player.v=Vector2.from_angle(dir)*4.5

func run():
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp/look"))
    seed(5)
    var size=env("SIZE","1080x1920").split("x")
    root.borderless=true
    root.size=Vector2i(int(size[0]),int(size[1]))
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.english=env("EN","")!=""
    g.dock.coral.cleared=90
    g.dock.grade.fill(2)
    var n=int(env("FORT","0"))
    match env("SHOT","acts"):
        "card":await card(n)
        "acts":await acts(n)
        "attacks":await attacks(n)
        "parts":await parts(n)
        "fall":await collapse(n)
        "hunt":await hunt()
        "ends":await ends(n)
    print("SHOTS done")
    quit()

func card(n):
    open_fort(n)
    g.r.time=6.
    g.r.siege.shown=true
    await roll(.5)
    g.r.siege.next=INF
    g.r.siege.patrol=INF
    g.ui.visible=false
    place(4.5,12.5,-.35)
    await roll(.2)
    g.siege.target_of(g).born=INF
    for e in g.enemies.duplicate():
        if not e.has("fort"):g.enemies.erase(e)
    g.r.loot.clear()
    for b in g.r.boats:b.p+=Vector2(0.,80.)
    g.effects.clear()
    g.visuals(.01)
    g.cam.rotation_degrees.x=-29.
    g.cam.size=float(env("WIDE","31"))
    g.cam.position=g.to3(g.siege.here(Vector2(0.,-1.2)),6.0)+g.cam.basis.z*60.
    for m in g.siege.mats.values():
        m.set_shader_parameter("haze",0.)
        m.set_shader_parameter("called",0.)
    await process_frame
    await RenderingServer.frame_post_draw
    var img=root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    # tools/paint_cards.py makes the card of it
    img.save_png(ProjectSettings.globalize_path("res://../tmp/look/raw_fort%d.png"%n))

func acts(n):
    open_fort(n)
    await roll(.8,Vector2(.4,-.2))
    await snap("haze%d"%n)
    await roll(1.1,Vector2(.4,-.2))
    await snap("entrance%d"%n)
    await roll(3.2,Vector2(1.,0.))
    place(-3.,10.5,0.)
    await roll(1.,Vector2(1.,0.))
    await snap("act1_%d"%n)
    for part in [1,2,3,4,5,6]:
        open_fort(n)
        g.r.time=5.
        await skip_to(part)
        var spot=[0.,7.,-5.,5.,-2.,2.,-2.][part]
        place(spot-2.,9.5,0.)
        g.siege.target_of(g).hp=int(g.siege.target_of(g).max*[1.,.45,.45,.3,.42,.3,.5][part])
        for row in g.siege.LOSSES[g.siege.PARTS[part].key]:
            if float(g.siege.target_of(g).hp)/g.siege.target_of(g).max<=row[0]:
                for piece in row[1]:g.siege.throw(g,piece,-3.)
        await roll(1.,Vector2(1.,0.))
        await snap("act_part%d_%d"%[part,n])
    sheet("siege_acts_%d"%n)

func attacks(n):
    var pairs=[["mortars",0],["culverin",0],["boom",1],["fork",1],["sweep",2],["kegs",4],["crossfire",5],["rain",5],["shock",6],["debris",6]]
    var at=-1
    for pair in pairs:
        if pair[1]!=at:
            at=pair[1]
            open_fort(n)
            g.r.time=5.
            await skip_to(at)
        place([-4.,2.,-2.,1.][cells.size()%4],9.,0.)
        g.r.zones.clear()
        g.r.erase("sea")
        g.r.siege.todo.clear()
        g.player.hp=g.player.max
        g.r.timer.clear()
        await roll(.1,Vector2(1.,0.))
        g.siege.perform(g,pair[0])
        await roll(1.05,Vector2(1.,0.))
        await snap("%s_mark"%pair[0])
        await roll({"mortars":1.1,"culverin":.68,"boom":1.0,"fork":.75,"sweep":1.1,"kegs":1.9,"crossfire":.6,"rain":1.2,"shock":2.0,"debris":1.3}[pair[0]],Vector2(1.,0.))
        await snap("%s_blow"%pair[0])
    sheet("siege_attacks_%d"%n,6)

func parts(n):
    for part in 6:
        open_fort(n)
        g.r.time=5.
        await skip_to(part)
        place([-6.,6.,-5.,5.,-2.,2.][part],9.5,0.)
        await roll(.3,Vector2(1.,0.))
        var e=g.siege.target_of(g)
        e.hp=1
        g.hit(e,50.)
        for k in 3:
            await roll([.35,.5,1.2][k],Vector2(1.,0.))
            await snap("%s_%d"%[g.siege.PARTS[part].key,k])
    sheet("siege_parts_%d"%n,6)

func collapse(n):
    open_fort(n)
    g.r.time=5.
    await skip_to(6)
    place(1.,11.,0.)
    await roll(.4,Vector2(1.,0.))
    var e=g.siege.target_of(g)
    e.hp=1
    g.hit(e,50.)
    var was=0.
    for t in [.15,.7,1.3,1.9,2.4,2.75,3.0,3.3,3.7,4.3,5.2,6.6]:
        await roll(t-was,Vector2(1.,0.),.025)
        was=t
        await snap("fall_%.2f"%t)
    sheet("siege_fall_%d"%n,6)

func hunt():
    g.home()
    g.dock.hull=10
    g.dock.tiers[10]=4
    g.dock.levels[10]=80
    for many in [5,10]:
        g.sail(false,-1,"hunt%d"%many)
        g.r.start=true
        await roll(1.2,Vector2(.3,-1.))
        if many==5:await snap("hunt_start")
        g.r.rulers.won=many-3
        g.r.rulers.at=many-4
        g.player.hp=int(g.player.max*.42)
        g.r.boss_at=g.r.time
        g.chase.beaten(g)
        for i in 50:
            g._process(.04)
            if i%4==0:await process_frame
        await snap("rest%d"%many)
        g.chase.resume(g)
        await roll(2.,Vector2(.3,-1.))
        await snap("next%d"%many)
        await roll(3.6,Vector2(.3,-1.))
        await snap("arrives%d"%many)
    sheet("siege_hunt",7)

func ends(n):
    open_fort(n)
    g.r.time=150.
    await skip_to(6)
    g.r.kills=7
    place(0.,11.,0.)
    g.dock.coral.fort_best[n]=0
    var e=g.siege.target_of(g)
    e.hp=1
    g.hit(e,50.)
    for i in 400:
        step(.04,Vector2(1.,0.))
        if i%6==0:await process_frame
        if g.mode=="result":break
    for i in 90:
        g._process(.05)
        if i%4==0:await process_frame
    await snap("won")
    open_fort(n)
    g.r.time=236.
    await skip_to(3)
    for i in 200:
        step(.04,Vector2(1.,0.))
        if i%6==0:await process_frame
        if g.mode=="result":break
    for i in 90:
        g._process(.05)
        if i%4==0:await process_frame
    await snap("late")
    g.sail(false,-1,"hunt10")
    g.r.start=true
    await roll(.5)
    g.r.rulers.won=4
    g.r.rulers.at=4
    g.r.gold=420
    g.finish(false)
    for i in 90:
        g._process(.05)
        if i%4==0:await process_frame
    await snap("hunt_lost")
    sheet("siege_ends_%d"%n)
