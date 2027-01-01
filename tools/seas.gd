extends SceneTree
# A line-up of each sea's own fleet in battle, and one of them breaking up.
var g
func _initialize():call_deferred("run")
func run():
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=g.Coral.STAGES
    g.dock.hull=5
    g.dock.tiers[5]=3
    var sheet=Image.create(480*4,560*3,false,Image.FORMAT_RGB8)
    for z in g.Coral.STAGES/10:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+3))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 6:g.fight(.05)
        g.enemies.clear()
        for k in 5:
            var e=g.spawn([0,1,4,8,2][k],g.player.p+[Vector2(-4.5,-6),Vector2(4,-7),Vector2(4.5,1),Vector2(-4.5,3),Vector2(0,6.5)][k])
            e.dir=[.4,2.7,-.5,.5,3.][k]
        for i in 12:
            if g.mode=="pause":g.phase("play")
            g.clock+=.05
            g.visuals(.05)
            await process_frame
        if z in [2,5]:
            for e in g.enemies.duplicate().slice(0,2):
                e.hp=0
                g.enemies.erase(e)
                g.record_sink(e,-1)
            for i in 26:
                if g.mode=="pause":g.phase("play")
                g.r.time+=.05
                g.clock+=.05
                g.age_effects(.05)
                g.visuals(.05)
                await process_frame
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
        var shot=root.get_texture().get_image()
        shot.convert(Image.FORMAT_RGB8)
        sheet.blit_rect(shot,Rect2i(30,190,480,560),Vector2i(z%4*480,z/4*560))
        g.home()
    sheet.save_png(ProjectSettings.globalize_path("res://../../seas.png"))
    print("SEAS done")
    quit()
