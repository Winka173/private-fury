extends SceneTree
# Contact sheet of candidate meshes. LIST=a,b,c
func _initialize():call_deferred("run")
func run():
    root.borderless=true
    root.size=Vector2i(1500,1100)
    await process_frame
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=80
    g.dock.coral.selected=3
    g.sail(false)
    g.visuals(.05)
    g.ui.visible=false
    var list=OS.get_environment("LIST").split(",")
    var cols=6
    for i in list.size():
        var m=g.models.make(list[i])
        g.add_child(m)
        var a=m.get_aabb()
        m.scale=Vector3.ONE*(3.4/maxf(a.size.x,a.size.z))
        m.position=Vector3(g.player.p.x-13+(i%cols)*5.2,.3,g.player.p.y-10+int(i/cols)*5.)
        print(list[i]," ",a.position," ",a.size)
    g.cam.size=24.
    g.cam.position=g.to3(g.player.p)+g.cam.basis.z*48.
    for i in 4:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../tmp/props.png")
    quit()
