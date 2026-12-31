extends SceneTree
# Muzzle flash, smoke, hits, sinking and explosions, close up over time. ZONE, NIGHT=1
var g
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
    g.dock.hull=5
    g.dock.tiers[5]=4
    var z=int(OS.get_environment("ZONE"))
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(z*10+3))
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    if OS.get_environment("NIGHT"):g.r.time=g.r.limit*.93
    g.r.next_wave=9999.
    g.enemies.clear()
    var e=g.spawn(4,g.player.p+Vector2(5.,-1.5),false)
    var f=g.spawn(1,g.player.p+Vector2(-4.6,1.),false)
    e.dir=1.2
    f.dir=1.9
    g.r.start=true
    var strip=Image.create(700*4,620*2,false,Image.FORMAT_RGB8)
    var n=0
    for i in 120:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        g.fight(.033)
        g.age_effects(.033)
        g.clock+=.033
        if i==40 and e.hp>0:
            e.hp=0
            g.enemies.erase(e)
            g.record_sink(e,-1)
        g.visuals(.033)
        g.ui.visible=false
        await process_frame
        if i in [10,18,30,41,45,52,66,110]:
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            strip.blit_rect(shot,Rect2i(550,880,700,620),Vector2i(n%4*700,n/4*620))
            n+=1
    strip.save_jpg(ProjectSettings.globalize_path("res://").path_join("../tmp/look/fx%d%s.jpg"%[z,OS.get_environment("NIGHT")]),.9)
    print("FX done")
    quit()
