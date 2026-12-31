extends SceneTree
# A boss close up in battle, at rest and in the strike. ZONE=6
var g
func _initialize():call_deferred("run")
func run():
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
    var z=int(OS.get_environment("ZONE"))
    g.ui.select_item("chart")
    g.ui.select_item("stop"+str(z*10+9))
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 6:g.fight(.05)
    g.enemies.clear()
    var b=g.spawn(8,g.player.p+Vector2(0,-7.5),true)
    b.dir=1.4
    b.v=Vector2.ZERO
    g.r.boss=true
    for k in 4:
        if k==3 and b.has("parts"):b.parts=[0.,0.,0.]
        for i in (150 if k==0 or k==3 else 6):
            if g.mode=="pause":g.phase("play")
            g.clock+=.05
            b.cast47=g.r.time-[9.,-.25,.22,9.][k]
            b.reload=5.
            g.visuals(.05)
            g.ui.visible=false
            if i%30==0 or i>146:await process_frame
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().get_region(Rect2i(120,250,1200,1100)).save_png(ProjectSettings.globalize_path("res://").path_join("../tmp/look/boss%d_%d.png"%[z,k]))
    print("BOSS done size=",b.size)
    quit()
