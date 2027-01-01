extends SceneTree
# One ship at eight headings in a fight, one contact sheet per row of SHOTS.
# SHOTS="stage:hull:skin,..." OUT=name: writes tmp/OUT.png, one row per shot, 45 degrees a column.
# NEAR=1 keeps one ship of that sea's own fleet beside it, in a wider frame.
# WEAR=0..1 shows a battered ship.
var CELL=Vector2i(300,300) if OS.get_environment("NEAR")=="" else Vector2i(460,460)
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
    var rows=OS.get_environment("SHOTS").split(",")
    var sheet=Image.create(CELL.x*8,CELL.y*rows.size(),false,Image.FORMAT_RGB8)
    for row in rows.size():
        var want=rows[row].split(":")
        var hull=int(want[1])
        port.hull=hull
        port.tiers[hull]=3
        port.skin=int(want[2])
        g.home()
        g.sail(false,int(want[0]))
        g.r.start=true
        g.clock=20.
        # Open water, nobody near, weather and night as they stand in the fight.
        for k in 60:
            g.steer=Vector2.RIGHT
            g.player.hp=g.player.max
            g.fight(.05)
            g.clock+=.05
            g.visuals(.05)
            await process_frame
        g.steer=Vector2.ZERO
        g.player.yaw=0.
        g.player.v=Vector2.ZERO
        g.shots.clear()
        # Out of the trader's shadow.
        for side in 16:
            var spot=g.constrain(g.player.p+Vector2.from_angle(side*PI*.125)*9.,3.)
            if g.sea_detail.cargo.all(func(t):return t.origin.distance_to(spot)>8.) and g.islands.all(func(q):return Vector2(q[0],q[1]).distance_to(spot)>q[2]+6.):
                g.player.p=spot
                break
        for k in 80:
            g.enemies.clear()
            g.visuals(.05)
        g.ui.hide()
        g.enemies.clear()
        if OS.get_environment("NEAR")!="":g.spawn(0,g.player.p)
        var beside=g.enemies.duplicate()
        for k in 8:
            g.enemies.assign(beside)
            for e in beside:
                e.p=g.player.p+Vector2(0,-5.2)
                e.dir=k*PI*.25
                e.erase("surfaced_at")
                e.erase("ambush_until")
            g.player.dir=k*PI*.25
            g.player.weathering=float(OS.get_environment("WEAR"))
            g.player.flash=0.
            for n in 3:
                g.visuals(.02)
                await process_frame
            await RenderingServer.frame_post_draw
            var image=root.get_texture().get_image()
            image.convert(Image.FORMAT_RGB8)
            var at=Vector2i(g.cam.unproject_position(Vector3(g.player.p.x,1.,g.player.p.y))*Vector2(image.get_size())/root.get_visible_rect().size)
            sheet.blit_rect(image,Rect2i(at-CELL/2,CELL),Vector2i(CELL.x*k,CELL.y*row))
        g.ui.show()
        print("HEADINGS ",rows[row]," night ",g.tides.night," amber ",g.tides.amber," storm ",g.wildlife.rain)
    sheet.save_png("res://../tmp/%s.png"%OS.get_environment("OUT"))
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    g.queue_free()
    await process_frame
    quit()
