extends SceneTree
# Close three-quarter views of every ship at port. IDS and RANK pick what to show.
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
    g.ui.select_item("shop_fleet")
    var cell=Vector2i(500,420)
    for rank in Array(OS.get_environment("RANK").split(",")).map(func(q):return int(q)):
        var sheet=Image.create(cell.x*4,cell.y*6,false,Image.FORMAT_RGB8)
        for id in g.dock.HULLS.size():
            g.dock.tiers[id]=rank
            for i in 6:g.dock.grade[i%4]=i%4
            g.studio.change(g,id)
            g.ui.select_item("shop_tier"+str(rank))
            g.studio.hold=99.
            for i in 26:
                g.studio.yaw=-.5
                g.clock+=.08
                g.visuals(.08)
            g.studio.level_at=-9.
            g.visuals(.01)
            g.ui.visible=false
            g.cam.size*=.62
            var node=g.views[g.player.id].node
            var at=g.cam.unproject_position(node.global_position+Vector3(0,1.25*g.player.size,0))
            var mid=root.get_visible_rect().size*.5
            g.cam.position+=g.cam.basis.x*(at.x-mid.x)*g.cam.size/root.get_visible_rect().size.y-g.cam.basis.y*(at.y-mid.y)*g.cam.size/root.get_visible_rect().size.y
            await process_frame
            await RenderingServer.frame_post_draw
            var shot=root.get_texture().get_image()
            shot.convert(Image.FORMAT_RGB8)
            sheet.blit_rect(shot,Rect2i(shot.get_size()/2-cell/2,cell),Vector2i(id%4,id/4)*cell)
        sheet.save_png(ProjectSettings.globalize_path("res://../../close%d.png"%rank))
    print("CLOSE done")
    quit()
