extends SceneTree
# Title card of all eight seas, then a dark sea with enemies and six guns.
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
    g.dock.coral.cleared=80
    var sheet=Image.create(405*4,720*2,false,Image.FORMAT_RGB8)
    for z in 8:
        g.dock.hull=[1,2,9,17,10,11,4,16][z]
        g.dock.tiers[g.dock.hull]=1+z/2+1 if z<7 else 5
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+(9 if z!=1 else 3)))
        g.ui.select_item("route")
        g.ui.select_item("short")
        g.primer.active=true
        g.primer.progress=.72
        g.primer.caption="Chuẩn bị pháo"
        for i in 7:await process_frame
        await RenderingServer.frame_post_draw
        var shot=root.get_texture().get_image()
        shot.convert(Image.FORMAT_RGB8)
        shot.resize(405,720)
        sheet.blit_rect(shot,Rect2i(0,0,405,720),Vector2i(z%4*405,z/4*720))
        g.primer.active=false
        g.home()
    sheet.save_png(ProjectSettings.globalize_path("res://../../cards.png"))
    g.dock.hull=16
    g.dock.tiers[16]=4
    for k in 2:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str([5,75][k]))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 6:g.fight(.05)
        g.r.time=g.r.limit*.93
        g.r.next_wave=9999.
        g.enemies.clear()
        for j in 5:
            var e=g.spawn([0,1,4,8,2][j],g.player.p+[Vector2(-4.5,-6),Vector2(4,-7),Vector2(4.5,1),Vector2(-4.5,3),Vector2(0,6.5)][j])
            e.dir=[.4,2.7,-.5,.5,3.][j]
        g.r.start=true
        for i in 10:
            if g.mode=="pause":g.phase("play")
            g.clock+=.05
            g.visuals(.05)
            g.ui.queue_redraw()
            await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/n/night%d.png"%k))
        g.home()
    print("CARDS done")
    quit()
