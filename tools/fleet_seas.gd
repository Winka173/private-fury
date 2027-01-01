extends SceneTree
# Every ship of the fleet in a fight, from the battle camera, one sheet a sea: can they be told apart, and from the water?
# STAGES="5,33,63" RANK=3 OUT=name: writes tmp/name_<stage>.png, eight ships a row in fleet order.
const CELL=Vector2i(300,300)
var g
func _initialize():call_deferred("run")
func run():
    seed(902)
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    var port=g.dock
    port.path=""
    port.coral.cleared=90
    var rank=maxi(1,OS.get_environment("RANK").to_int())
    for stage in OS.get_environment("STAGES").split(","):
        var sheet=Image.create(CELL.x*8,CELL.y*ceili(port.HULLS.size()/8.),false,Image.FORMAT_RGB8)
        for h in port.HULLS.size():
            port.hull=h
            port.tiers[h]=rank
            g.home()
            g.sail(false,stage.to_int())
            g.r.start=true
            g.clock=20.
            for k in 30:
                g.steer=Vector2.RIGHT
                g.player.hp=g.player.max
                g.fight(.05)
                g.clock+=.05
                g.visuals(.05)
            g.steer=Vector2.ZERO
            g.player.v=Vector2.ZERO
            g.player.yaw=0.
            g.player.dir=[.45,2.7][h%2]
            g.shots.clear()
            g.effects.clear()
            for side in 16:
                var spot=g.constrain(g.player.p+Vector2.from_angle(side*PI*.125)*9.,3.)
                if g.sea_detail.cargo.all(func(t):return t.origin.distance_to(spot)>8.) and g.islands.all(func(q):return Vector2(q[0],q[1]).distance_to(spot)>q[2]+6.):
                    g.player.p=spot
                    break
            g.ui.hide()
            for k in 40:
                g.enemies.clear()
                g.player.flash=0.
                g.visuals(.05)
            await process_frame
            await RenderingServer.frame_post_draw
            var image=root.get_texture().get_image()
            image.convert(Image.FORMAT_RGB8)
            var at=Vector2i(g.cam.unproject_position(Vector3(g.player.p.x,1.4,g.player.p.y))*Vector2(image.get_size())/root.get_visible_rect().size)
            sheet.blit_rect(image,Rect2i(at-CELL/2,CELL),Vector2i(CELL.x*(h%8),CELL.y*int(h/8)))
            g.ui.show()
        sheet.save_png("res://../tmp/%s_%s.png"%[OS.get_environment("OUT"),stage])
        print("SEA ",stage)
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
