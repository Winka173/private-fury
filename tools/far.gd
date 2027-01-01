extends SceneTree
# Every hull at true battle size: old design, new tier I, new tier V.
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
    g.ui.select_item("route")
    g.ui.select_item("short")
    for i in 4:await process_frame
    print("FAR mode=",g.mode)
    var cell=150
    var sheet=Image.create(cell*10,cell*9,false,Image.FORMAT_RGB8)
    for kind in 3:
        for id in g.dock.HULLS.size():
            if kind==0 and not ResourceLoader.exists("res://art/fury_ship%d.res"%id):continue
            g.pilot=id
            var rank=[1,1,5][kind]
            g.r.tier=rank
            g.player.size=g.Dock.hull_scale(id,rank)
            g.player.dir=[-.5,2.5][id%2]
            g.player.hp=g.player.hp
            for e in g.views:
                if e!=g.player.id and g.views[e].node:g.views[e].node.visible=false
            g.clock+=.05
            g.visuals(.05)
            var node=g.views[g.player.id].node
            if kind==0:
                node.set_meta("hull","")
                node.mesh=g.models.make_mesh("fury_ship%d"%id)
            g.ui.visible=false
            await process_frame
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            var at=g.cam.unproject_position(node.global_position+Vector3(0,1.2,0))*Vector2(shot.get_size())/root.get_visible_rect().size
            sheet.blit_rect(shot,Rect2i(Vector2i(at)-Vector2i(cell,cell)/2,Vector2i(cell,cell)),Vector2i(id%10*cell,(kind*3+id/10)*cell))
    sheet.save_png(ProjectSettings.globalize_path("res://../../far.png"))
    print("FAR done")
    quit()
