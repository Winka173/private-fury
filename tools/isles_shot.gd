extends SceneTree
# Every battle island of every sea on its own water. Saves tmp/look/isles_Z.png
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
    for z in 8:
        g.ui.select_item("chart")
        g.ui.select_item("stop"+str(z*10+3))
        g.ui.select_item("route")
        g.ui.select_item("short")
        g.fight(.05)
        g.enemies.clear()
        var kinds=[["village",-3,-9],["lagoon",9,-15],["arch",7,2.4],["palm",-9,-20],["palm",8,-4.5],["port",-6,8]]
        g.islands.clear()
        for k in kinds:g.islands.append([g.player.p.x+k[1],g.player.p.y+k[2],g.REACH.get(k[0],2.45),k[0]])
        g.render_map()
        for i in 6:
            if g.mode=="pause":g.phase("play")
            g.clock+=.05
            g.visuals(.05)
            g.cam.size=36.
            g.ui.visible=false
            await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://").path_join("../tmp/look/isles_%d.png"%z))
        g.ui.visible=true
        g.home()
    print("ISLES done")
    quit()
