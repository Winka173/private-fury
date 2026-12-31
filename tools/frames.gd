extends SceneTree
# Frame by frame at 100 percent. WHAT=gun|hit|splash|ram|fire|rain, ZONE, NIGHT=1, STEP=seconds between frames -> tmp/look/fr_WHAT.jpg
var g
func env(k,v):return OS.get_environment(k) if OS.get_environment(k)!="" else v
func _initialize():call_deferred("run")
func run():
    seed(5)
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
    g.dock.coral.cleared=80
    g.dock.hull=int(env("HULL","5"))
    g.dock.tiers[g.dock.hull]=4
    var z=int(env("ZONE","0"))
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(z*10+3))
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    if env("NIGHT","")!="":g.r.time=g.r.limit*.93
    g.r.next_wave=9999.
    g.enemies.clear()
    var what=env("WHAT","gun")
    var mark=g.player.p
    var step=float(env("STEP",".033"))
    var e
    if what=="ram":
        e=g.spawn(1,g.player.p+Vector2(2.2,-4.4),false)
        e.dir=0.
        e.max=9999.
        e.hp=9999.
        g.player.v=Vector2(0,-8.)
        g.player.dir=-PI*.5
        g.steer=Vector2(0,-1)
    if what in ["hit","gun"]:
        e=g.spawn(4,g.player.p+Vector2(4.6,-.5),false)
        e.dir=1.3
        e.max=99999.
        e.hp=99999.
    if what=="fire":
        e=g.spawn(4,g.player.p+Vector2(3.,-3.),false)
        e.dir=1.3
        e.hp=e.max*.12
    if what=="rain":g.storm=1.
    g.r.start=true
    var cells=12
    var strip=Image.create(480*4,480*3,false,Image.FORMAT_RGB8)
    var n=0
    var seen=0
    for i in 400:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        g.fight(step)
        g.age_effects(step)
        g.clock+=step
        if what=="ram" and i==4:
            g.player.v=Vector2.ZERO
            g.steer=Vector2.ZERO
            g.feel.crash(g,g.player,e,g.player.p+Vector2(1.6,-3.4),Vector2(0,-1),1.2)
        if what=="splash" and i==20:
            g.effect(g.player.p+Vector2(3.4,0),"spout")
            g.effects[-1].merge({"axis":Vector2.RIGHT,"caliber":1.})
        g.visuals(step)
        g.ui.visible=false
        await process_frame
        var go=seen>0
        if not go:
            for fx in g.effects:
                if what=="gun" and fx.get("kind","")=="gun":go=true
                if what=="hit" and i>14 and fx.get("kind","") in ["hit","impact","burst"]:go=true
                if what=="ram" and fx.get("kind","") in ["ram","crash","burst","hit","impact"]:go=true
            if what in ["fire","rain"] and i>90:go=true
            if what=="splash" and i>=20:go=true
        if go and n<cells:
            seen+=1
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            var focus=g.player.p+{"gun":Vector2(1.6,0),"hit":Vector2(4.6,-.5),"ram":Vector2(1.8,-3.4),"splash":Vector2(3.4,-.6),"fire":Vector2(3.,-3.),"rain":Vector2(2.4,-1)}[what]
            var at=g.project(focus,.6)*Vector2(root.size)/g.ui.bounds
            strip.blit_rect(shot,Rect2i(clampi(int(at.x)-240,0,960),clampi(int(at.y)-240,0,2080),480,480),Vector2i(n%4*480,n/4*480))
            n+=1
        if n>=cells:break
    strip.save_jpg(ProjectSettings.globalize_path("res://../tmp/look/fr_%s.jpg"%what),.92)
    var kinds={}
    for fx in g.effects:kinds[fx.get("kind","?")]=1
    print("FRAMES ",what," n=",n," ",kinds.keys())
    quit()
