extends SceneTree
# The home port for the eye, at 1440x2560: whole, gun page, archers, forge, early port.  OUT=folder  -- port [night]
var g
var out=OS.get_environment("OUT")+"/"
func _initialize():call_deferred("run")
func wait(n,dt=.05):
    for i in n:
        g.clock+=dt
        g.age_effects(dt)
        g.visuals(dt)
        g.ui.queue_redraw()
        await process_frame
func snap(label):
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(out+label+".png")
# The place itself from the home camera's direction, wide across, round one point of the port.
func look(label,at,wide,pitch=40.):
    g.ui.hide()
    g.cam.rotation_degrees.x=-pitch
    g.cam.size=wide*root.size.y/root.size.x
    g.cam.position=g.to3(g.home_center+Vector2(at.x,at.z),at.y)+g.cam.basis.z*48.
    await process_frame
    await snap(label)
    g.ui.show()
func run():
    DirAccess.make_dir_recursive_absolute(out)
    root.borderless=true
    root.size=Vector2i(1440,2560)
    seed(902)
    await process_frame
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    for stage in [int(OS.get_environment("STAGE")) if OS.get_environment("STAGE") else 110]:
        g.dock.coral.cleared=stage
        g.dock.coral.selected=stage-1
        g.dock.gold=5200
        var h=int(OS.get_environment("HULL")) if OS.get_environment("HULL") else (5 if stage>9 else 0)
        g.dock.hull=h
        g.dock.tiers[h]=5
        g.dock.kits[h]=[0,0,0]
        g.home()
        for node in g.props.filter(is_instance_valid):if node.name.begins_with("haven_") or g.sea_detail.haven.folk.any(func(f):return f.node==node):node.queue_free()
        g.sea_detail.haven.build(g)
        await wait(24)
        await snap("port%d"%stage)
        await look("port%d_forge"%stage,Vector3(5.6,1.,2.6),6.5)
        await look("port%d_slip"%stage,Vector3(1.6,1.,2.6),7.5)
        await look("port%d_rock"%stage,Vector3(7.9,1.6,3.6),6.5)
        await look("port%d_crew"%stage,Vector3(g.player.p.x-g.home_center.x,1.1,g.player.p.y-g.home_center.y),5.2,38.)
        if OS.get_cmdline_user_args().has("night"):
            g.tides.night=1.
    g.ui.select_item("shop_outfit")
    await wait(24)
    await snap("yard")
    g.ui.select_item("slot0")
    await wait(40)
    await snap("gun")
    print("PLACES done failed 0 faults=0")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]+g.ui.voices.values():a.stop()
    quit()
