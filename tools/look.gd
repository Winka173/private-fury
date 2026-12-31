extends SceneTree
# 2K review shots. SHOTS=home,z0..z7,b0..b7,n0..n7,chart  TAG=before  TIER=0..2 (quality override)
# z = sea with its own fleet and gunfire, b = boss of that sea, n = same sea at night.
var g
var tag="x"
var out=""
func _initialize():call_deferred("run")
func save(label):
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(out+tag+"_"+label+".png")
    var v=root.get_viewport_rid()
    print("LOOK ",label," size=",root.size," scale=",snappedf(root.scaling_3d_scale,.01)," msaa=",root.msaa_3d,
        " calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
        " vram=",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.),"MB tex=",int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.),"MB")
func roll(n):
    for i in n:
        if g.mode=="pause":g.phase("play")
        g.player.hp=g.player.max
        g.clock+=.05
        g.age_effects(.05)
        g.visuals(.05)
        await process_frame
func enter(stop):
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(stop))
    g.ui.select_item("route")
    g.ui.select_item("short")
func run():
    tag=OS.get_environment("TAG") if OS.get_environment("TAG") else "x"
    out=ProjectSettings.globalize_path("res://").path_join("../tmp/look/")
    seed(7)
    # A framed window is clamped to the desktop. Borderless reaches the full 2K height.
    var px=OS.get_environment("PX") if OS.get_environment("PX") else "1440x2560"
    root.borderless=true
    root.size=Vector2i(int(px.get_slice("x",0)),int(px.get_slice("x",1)))
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    if OS.get_environment("MOBILE"):g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    var hull=int(OS.get_environment("HULL")) if OS.get_environment("HULL") else 5
    g.dock.hull=hull
    g.dock.tiers[hull]=int(OS.get_environment("RANK")) if OS.get_environment("RANK") else 3
    g.home()
    if OS.get_environment("TIER") and g.has_method("set_tier"):g.set_tier(int(OS.get_environment("TIER")))
    for s in OS.get_environment("SHOTS").split(","):
        if s=="home":
            await roll(20)
            await save(s)
            continue
        if s=="chart":
            g.ui.select_item("chart")
            await roll(20)
            await save(s)
            g.ui.select_item("chart_close")
            g.home()
            continue
        var z=int(s.substr(1))
        enter(z*10+(9 if s[0]=="b" else 3))
        for i in 6:g.fight(.05)
        if s[0]=="n":g.r.time=g.r.limit*.93
        g.r.next_wave=9999.
        g.enemies.clear()
        if s[0]=="b":
            var b=g.spawn(8,g.player.p+Vector2(3.2,-6.5),true)
            b.dir=2.2
            g.r.boss=true
            g.r.arrival_seen=true
        else:
            for k in 5:
                var e=g.spawn([0,1,4,8,2][k],g.player.p+[Vector2(-4.5,-6),Vector2(4,-7),Vector2(4.5,1),Vector2(-4.5,3),Vector2(0,6.5)][k])
                e.dir=[.4,2.7,-.5,.5,3.][k]
        g.r.start=true
        g.steer=Vector2(.3,-1.).normalized()
        await roll(8)
        for i in 26:
            g.fight(.05)
            await roll(1)
        await save(s)
        g.home()
    print("LOOK done")
    quit()
