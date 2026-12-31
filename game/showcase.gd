extends SceneTree
var g
func _initialize():call_deferred("run")
func view(center,size,label):
    g.cam.size=size
    g.cam.position=g.to3(center)+g.cam.basis.z*48.
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+label+".png"))

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.ui.hide()
    g.d.clear=80
    g.d.rank.fill(5)
    g.d.hull=0
    g.start(0,false,0,true)
    g.enemies.clear()
    g.r.loot.clear()
    g.clock=1.8
    g.player.p=Vector2(-4.455,4.266)
    g.player.dir=-.347
    g.visuals(0.)
    await view(Vector2(-11.251,1.51),15.911,"harbor2")
    g.player.p=Vector2.ZERO
    g.visuals(0.)
    for i in 8:
        g.d.hull=i
        g.player.model="ship"+str(i)
        g.clear_scene()
        g.visuals(0.)
        await view(Vector2(0,-1.34),6.7,"flagship"+str(i))
    for a in g.sfx:a.stop()
    g.queue_free()
    await create_timer(.4).timeout
    quit()

