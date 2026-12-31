extends SceneTree
var failures=0
var g
func check(ok,label):
    if not ok:
        failures+=1
        push_error(label)
func _initialize():call_deferred("run")

# Count lit pixels relative to an identical frozen background in open water.
func sample_patch():
    g.artillery.update(g,false,0.)
    await process_frame
    await RenderingServer.frame_post_draw
    var p=Vector2i(g.project(g.player.p+Vector2(4.,0.),.86))
    return root.get_texture().get_image().get_region(Rect2i(p-Vector2i(96,96),Vector2i(192,192)))

func lit(ref,patch):
    var count=0
    for y in patch.get_height():
        for x in patch.get_width():
            var px=patch.get_pixel(x,y)
            var bg=ref.get_pixel(x,y)
            if px.r>.78 and px.g>.49 and px.r>bg.r+.19:count+=1
    return count

func smoke(ref,patch):
    var count=0
    for y in patch.get_height():
        for x in patch.get_width():
            var px=patch.get_pixel(x,y)
            var bg=ref.get_pixel(x,y)
            if px.r>bg.r+.095 and absf(px.r-px.b)<.24:count+=1
    return count

func measure(q):
    g.d.quality=q
    g.apply_settings()
    g.effects.clear()
    g.visuals(0.)
    var ref=await sample_patch()
    var areas=[]
    for kind in ["gun","hit"]:
        g.effects.clear()
        g.effect(g.player.p+Vector2(4.,0.),kind)
        var fx=g.effects[-1]
        fx.axis=Vector2.RIGHT
        fx.seed=2.4
        fx.h=.86
        fx.weight=1.69
        if kind=="hit":
            fx.contact=true
            fx.anchor=Vector3.ZERO
            fx.ship_id=-999
        var counts=[]
        for t in [.033,.067,.167,.53]:
            fx.t=t
            counts.append(lit(ref,await sample_patch()))
        print("Quality ",q," ",kind," hot pixels at 33, 67, 167, 530 ms ",counts)
        if kind=="gun":
            fx.t=.49
            var thick=smoke(ref,await sample_patch())
            fx.t=1.58
            var clear=smoke(ref,await sample_patch())
            print("Smoke pixels at 490 and 1580 ms ",thick," ",clear)
            check(thick>80 and clear<5,"readable smoke dissipates")
        areas.append(counts)
    check(areas[0][0]>0 and areas[1][0]>areas[0][0]*2,"pulse separation")
    check(areas[0][2]<areas[0][0] and areas[1][3]<areas[1][0]*.25,"flash decay")

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=362
    root.add_child(g)
    g.set_process(false)
    g.d.intro=true
    g.d.hull=5
    g.d.clear=80
    g.d.sound=false
    g.start(5)
    g.enemies.clear()
    g.r.sites.clear()
    g.r.timer.clear()
    g.player.p=Vector2(-3.5,-1.)
    g.player.dir=0.
    g.zoom=1.32
    g.ui.hide()
    for q in [0,3]:await measure(q)
    g.effects.clear()
    var e=g.spawn(0,g.player.p+Vector2(0.,7.))
    e.model="scarlet"
    e.dir=0.
    e.hp=800
    e.max=e.hp
    g.visuals(0.)
    g.fire(g.player.p,Vector2.DOWN,true,17.,2,21.)
    g.projectiles(.44)
    g.visuals(.01)
    var a=g.artillery
    check(a.fired==1 and a.struck==2,"one jet, entry and exit")
    var entry=a.strikes.get_instance_transform(0).origin
    var exit=a.strikes.get_instance_transform(1).origin
    check(entry.z<e.p.y and exit.z>e.p.y,"opposite hull faces")
    var first=a.strikes.get_instance_custom_data(0)
    var second=a.strikes.get_instance_custom_data(1)
    check(first.b==0 and second.b==2 and cos(first.r-second.r)<-.99,"opposing fans")
    var mark=g.effects.filter(func(f):return f.has("anchor"))[0]
    var start=g.views[e.id].node.to_global(mark.anchor)
    e.p+=Vector2(1.5,.2)
    e.dir=.41
    g.age_effects(.29)
    g.visuals(.016)
    var actual=a.bursts.get_instance_transform(0).origin
    check(a.contacts==1 and actual.distance_to(start)>1.,"moving ship carries impact")
    check(actual.distance_to(g.views[e.id].node.to_global(mark.anchor))<.002,"impact follows roll and rotation")
    e.p=g.player.p+Vector2(0.,7.)
    e.dir=0.
    g.age_effects(2.35)
    g.shots.clear()
    g.hit(e,7,-1,e.p,Vector2.LEFT,-1.,true)
    g.hit(e,5)
    g.visuals(.01)
    check(a.fired==0 and a.struck==0,"arrows and passive damage")
    g.fire(g.player.p+Vector2(6.,0.),Vector2.LEFT,false,13.,-1,12.)
    g.projectiles(.56)
    g.visuals(.01)
    check(a.struck==1 and a.strikes.get_instance_transform(0).origin.x>g.player.p.x+2.3,"visible bow")
    g.effects.clear()
    g.hit(e,9000,-1,e.p-Vector2.DOWN*e.size,Vector2.DOWN)
    g.visuals(0.)
    check(a.struck==1 and not g.effects.any(func(f):return f.kind in ["blast","wreck"]),"ordinary kill without automatic explosion")
    var convoy=g.spawn(3,g.player.p+Vector2(7.,0.))
    convoy.magazine=g.r.time+5.
    g.hit(convoy,9000)
    check(g.effects.any(func(f):return f.kind=="wreck" and f.t<0.),"powder ship starts with a fracture")
    g.age_effects(.53)
    g.visuals(.01)
    check(g.effects.any(func(f):return f.kind=="wreck" and f.t>0.),"delayed powder explosion")
    g.home()
    g.visuals(.01)
    check(a.jets.visible_instance_count==0 and a.bursts.visible_instance_count==0 and a.strikes.visible_instance_count==0,"clean port")
    g.queue_free()
    await create_timer(.15).timeout
    print("Ordnance QA failures ",failures)
    quit(failures)

