extends SceneTree
# Port with all trophies, a salute and dolphins.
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
    g.dock.hull=16
    g.dock.tiers[16]=4
    g.home()
    for i in 70:
        if i==40:tap(Vector2(330,470))
        if i==52:tap(Vector2(480,690))
        g.clock+=.04
        g.age_effects(.04)
        g.visuals(.04)
        g.ui.queue_redraw()
        await process_frame
        if i in [30,45,63]:
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/n/h%d.png"%i))
    print("HARBOUR done")
    quit()
func tap(p):
    g.ui.contact(3,p,true)
    g.ui.contact(3,p,false)
