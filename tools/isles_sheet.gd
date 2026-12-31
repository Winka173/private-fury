extends SceneTree
# All 48 battle islands, one row a sea, same scale. OUT=tmp/look/name NIGHT=1. tools/isles_sheet.py joins the rows.
var g
func _initialize():call_deferred("run")
func run():
    var out=OS.get_environment("OUT")
    root.borderless=true
    root.size=Vector2i(2400,640)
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
        for half in 2:
            var c=g.player.p
            g.islands.clear()
            # Indexes decide between the two small forms.
            var row=[["port",-20.,0.],["palm",900.,0.],["village",0.,0.],["palm",900.,0.],["lagoon",19.,0.]] if half==0 else [["palm",-11.,0.],["arch",0.,0.],["palm",11.,0.]]
            for k in row:g.islands.append([c.x+k[1],c.y+1.5,g.REACH[k[0]],k[0]])
            g.render_map()
            g.player.size=.01
            g.player.p.y+=.001
            if OS.get_environment("NIGHT"):g.r.time=g.r.limit*.97
            for i in 6:
                if g.mode=="pause":g.phase("play")
                g.clock+=.05
                g.visuals(.05)
                g.cam.size=17.
                g.ui.visible=false
                g.views[g.player.id].node.visible=false
                g.views[g.player.id].wake.visible=false
                for b in g.sea_detail.cargo:b.node.visible=false
                await process_frame
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://").path_join("../%s_%d%d.png"%[out,z,half]))
            g.ui.visible=true
        g.home()
    print("SHEET done")
    quit()
