extends SceneTree
# The home port after CLEARED stages (110), by day and with the camera over the lawn and quay: tmp/look/port.png
func _initialize():call_deferred("run")
func run():
    var g=load("res://fury/main.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var n=int(OS.get_environment("CLEARED")) if OS.get_environment("CLEARED")!="" else 110
    g.dock.coral.cleared=n
    g.dock.coral.selected=n-1
    for node in g.props.filter(is_instance_valid):if node.name.begins_with("haven_") or g.sea_detail.haven.folk.any(func(f):return f.node==node):node.queue_free()
    g.sea_detail.haven.build(g)
    for i in 30:
        g.clock+=.05
        g.visuals(.05)
        g.ui.queue_redraw()
        await process_frame
    g.ui.hide()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/look/port.png"))
    print("PORT mode=",g.mode," statues=",g.studio.statues.size()/2)
    quit()
