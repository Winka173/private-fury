extends SceneTree
# The home port at 2K. HULL, RANK, CLEARED, TIME=0..132 (day clock), SHEET=fleet|outfit|gear|depot, PX, UI=0 hides the interface. -> tmp/look/port_TAG.png
var g
func env(k,v):return OS.get_environment(k) if OS.get_environment(k)!="" else v
func _initialize():call_deferred("run")
func run():
    var px=env("PX","1440x2560")
    root.borderless=true
    root.size=Vector2i(int(px.get_slice("x",0)),int(px.get_slice("x",1)))
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=int(env("CLEARED","80"))
    var hull=int(env("HULL","16"))
    g.dock.hull=hull
    g.dock.tiers[hull]=int(env("RANK","4"))
    g.home()
    if env("SHEET","")!="":g.ui.sheet=env("SHEET","")
    for i in 60:
        g.tides.pier_time=float(env("TIME","20"))
        g.clock+=.04
        g.age_effects(.04)
        g.visuals(.04)
        g.ui.visible=env("UI","1")!="0"
        g.ui.queue_redraw()
        await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/look/port_%s.png"%env("TAG","x")))
    print("PORT done calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
    quit()
