extends SceneTree
# The cinematic entrance of every sea beast at four moments, one row per sea. ZONES=1,2,3,4,6,7,8,9 -> tmp/look/entrance.png
var g
func _initialize():call_deferred("run")
func run():
    root.borderless=true
    root.size=Vector2i(720,1280)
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
    var zones=(OS.get_environment("ZONES") if OS.get_environment("ZONES") else "1,2,3,4,7").split(",")
    var sheet=Image.create(360*4,640*zones.size(),false,Image.FORMAT_RGB8)
    for row in zones.size():
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(g.Coral.lair(int(zones[row]))))
        g.ui.select_item("route")
        g.ui.select_item("short")
        for i in 6:g.fight(.05)
        g.enemies.clear()
        g.arrive(g.spawn(8,g.player.p+Vector2(0,-7.5),true))
        var k=0
        for i in 66:
            g.animate_arrival(.05)
            await process_frame
            if i in [16,28,42,58]:
                await RenderingServer.frame_post_draw
                var shot=root.get_texture().get_image()
                shot.convert(Image.FORMAT_RGB8)
                shot.resize(360,640,Image.INTERPOLATE_LANCZOS)
                sheet.blit_rect(shot,Rect2i(0,0,360,640),Vector2i(k*360,row*640))
                k+=1
        if g.reveal:g.close_arrival()
        g.home()
    sheet.save_png(ProjectSettings.globalize_path("res://../tmp/look/entrance.png"))
    print("ENTRANCE done")
    quit()
