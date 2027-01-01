extends SceneTree
# Pictures of the two ships bought with gold. SHOT=tiers|near|chime|hold|chase|spill OUT=folder
var g
var out
func _initialize():call_deferred("run")
func run():
    seed(902)
    out=OS.get_environment("OUT")
    g=load("res://fury/main.tscn").instantiate()
    g.test=true
    g.map_seed=902
    g.ui.desktop=false
    root.add_child(g)
    g.set_process(false)
    await process_frame
    g.switch_port()
    g.dock.path=""
    g.dock.coral.cleared=90
    g.dock.shop.ships=(1<<25)-1
    for shot in OS.get_environment("SHOT").split(","):await call(shot)
    print("CRAFT SHOTS done")
    for a in g.sfx+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stop()
    await create_timer(.3).timeout
    quit()

func sail(h,tier,stage=5):
    g.dock.hull=h
    g.dock.tiers[h]=tier
    g.home()
    g.sail(false,stage)
    g.r.start=true
    g.r.intro=false
    g.r.next_wave=9999.
    g.r.sea_at=9999.
    g.r.stream_at=9999.
    g.clock=20.
    g.steer=Vector2.RIGHT
    step(40)
    g.enemies.clear()

func step(n,dt=.05):
    for i in n:
        g.player.hp=g.player.max
        g.fight(dt)
        g.age_effects(dt)
        g.clock+=dt
        g.visuals(dt)

func picture():
    await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    image.convert(Image.FORMAT_RGB8)
    return image

func foe(at,hp=300.):
    var e=g.spawn(0,at)
    e.p=at
    e.max=hp
    e.hp=hp
    e.dir=at.direction_to(g.player.p).angle()
    e.erase("ambush_until")
    return e

# Three tiers side by side, two headings.
func tiers():
    var cell=Vector2i(560,560)
    var sheet=Image.create(cell.x*3,cell.y*4,false,Image.FORMAT_RGB8)
    g.ui.hide()
    for h in [23,24]:
        for k in 3:
            for turn in 2:
                sail(h,[1,3,5][k])
                g.steer=Vector2.ZERO
                g.player.v=Vector2.ZERO
                g.player.yaw=0.
                g.player.dir=[.45,2.7][turn]
                g.shots.clear()
                g.effects.clear()
                for j in 30:g.visuals(.03)
                var image=await picture()
                var at=Vector2i(g.cam.unproject_position(Vector3(g.player.p.x,1.5,g.player.p.y))*Vector2(image.get_size())/root.get_visible_rect().size)
                sheet.blit_rect(image,Rect2i(at-cell/2,cell),Vector2i(k*cell.x,((h-23)*2+turn)*cell.y))
    g.ui.show()
    sheet.save_png(out+"/tiers_1_3_5.png")

func strip(name_of,frames,gap):
    for i in frames:
        g.ui.queue_redraw()
        var image=await picture()
        image.save_png("%s/%s_%d.png"%[out,name_of,i])
        step(gap)

func chime():
    sail(23,5)
    for side in [-1,1]:
        for k in 2:foe(g.player.p+Vector2.from_angle(g.player.dir+side*PI*.5)*(6.+k)+Vector2(k*3.,0),900.)
    g.r.cool.fill(9.)
    g.r.chime=g.r.time+.25
    await strip("chime",6,3)

func hold():
    sail(23,3)
    for k in 5:foe(g.player.p+Vector2.from_angle(k*1.3+.3)*(6.5+k%2*2.),900.)
    step(10)
    g.r.charge=100.
    for k in 7:g.fire(g.player.p+Vector2.from_angle(k*.9)*8.,Vector2.from_angle(k*.9+PI+.35),false,1.,-1,6.)
    g.unleash()
    step(5)
    await strip("hold",6,12)

func chase():
    sail(24,5)
    var e=foe(g.player.p-Vector2.from_angle(g.player.dir)*7.,260.)
    g.r.sale=g.r.time
    # A hunter that keeps on our stern until something stops it.
    for i in 6:
        g.ui.queue_redraw()
        var image=await picture()
        image.save_png("%s/chase_%d.png"%[out,i])
        for k in 5:
            step(1)
            if e.get("snare",0.)>g.r.time or e.hp<=0:continue
            e.p=g.player.p-Vector2.from_angle(g.player.dir)*(6.6-.03*(i*5+k))
            e.dir=g.player.dir
            e.v=g.player.v

func spill():
    sail(24,3)
    for k in 5:foe(g.player.p+Vector2.from_angle(k*1.26+.3)*(8.5+k%2),260.)
    g.r.charge=100.
    g.unleash()
    step(3)
    await strip("spill",6,8)

# The two as friends in a great sea battle, and at their moorings while another ship is out.
func ally():
    g.dock.hull=5
    for h in [23,24]:g.dock.tiers[h]=4
    g.dock.tiers[5]=4
    g.home()
    g.sail(false,-1,"armada0")
    g.r.start=true
    step(4)
    for i in 2:
        var h=23+i
        var a=g.sides.enlist(g,g.player.p+Vector2(-3.5+7.*i,-6.5),g.studio.hull_name(h,3),h,g.Dock.hull_scale(h,3)*.8,900,2)
        a.merge({"berth":a.p.x,"own":h,"level":1,"punch":1.,"joining":false,"sail":g.armada.BLUE})
    step(10)
    (await picture()).save_png(out+"/ally.png")
    g.home()
    for k in 20:
        g.clock+=.05
        g.visuals(.05)
    (await picture()).save_png(out+"/harbour.png")
