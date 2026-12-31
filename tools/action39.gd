extends SceneTree
var failures=0
var g
func check(ok,label):
    if not ok:
        if failures<7:push_error(label)
        failures+=1

func _initialize():call_deferred("run")

func reset():
    g.start(5)
    g.r.start=true
    g.player.p=Vector2.ZERO
    g.player.dir=0.
    g.r.sites.clear()
    g.enemies.clear()
    g.effects.clear()

func shoot():
    reset()
    var e=g.spawn(0,Vector2(0.,9.))
    e.max=90000
    e.hp=e.max
    # Open firing lane, independent of which reefs the chart generator rolls.
    g.islands.clear()
    g.visuals(.0)
    var total=0
    var hits=0
    var close_hits=0
    var far_hits=0
    var spans=[]
    var previous=[]
    for j in 36:
        g.effects.clear()
        e.p=Vector2(0.,[6.,10.,15.][j%3])
        e.dir=[0.,.7,1.57][(j/3)%3]
        e.v=Vector2.from_angle(e.dir)*(1.9 if j>=18 else 0.)
        g.battery.plan(g,e,45.,-1)
        var pattern=g.r.battery.map(func(o):return o.slot)
        check(pattern!=previous,"independent port order")
        previous=pattern
        var before=e.p
        var step=1./60.
        var count=0
        for i in 192:
            g.r.time+=step
            g.battery.advance(g)
            e.p+=e.v*step
            g.projectiles(step)
        check(g.r.battery.is_empty() and g.shots.is_empty(),"volley finished")
        var min_x=100.
        var max_x=-100.
        for fx in g.effects:
            if fx.kind=="gun":total+=1
            if fx.has("contact") and fx.get("ship_id")==e.id:
                count+=1
                if j<18 and e.dir==0.:
                    min_x=minf(min_x,(fx.p.x-before.x)/e.size)
                    max_x=maxf(max_x,(fx.p.x-before.x)/e.size)
        if j<18 and e.dir==0.:spans.append(max_x-min_x)
        hits+=count
        if j%3==0:close_hits+=count
        if j%3==2:far_hits+=count
    print("Hits ",hits," of ",total," across hull [min, max] ",spans.min()," ",spans.max())
    print("Near / far contacts ",close_hits," / ",far_hits," of 96 each")
    check(total==288 and close_hits>=88 and far_hits<close_hits and far_hits>=54,"distance dispersion")
    check(spans.min()>3.2 and spans.max()<6.6,"contact distribution along the hull")
    g.effects.clear()
    var hp=e.hp
    g.hit(e,7,-1,e.p,Vector2.RIGHT,-1.,true)
    check(e.hp<hp and not e.has("arrows") and not g.effects.any(func(f):return f.has("contact")),"arrow exits on contact")
    g.damage(3.,g.player.p,Vector2.LEFT,true)
    check(g.player.arrows.size()==1,"player arrow still visible")

func sinking():
    reset()
    var e=g.spawn(0,Vector2(0,7))
    e.fate=0
    g.visuals(.01)
    g.hit(e,e.hp*4.,-1,e.p+Vector2.DOWN*.49,Vector2.UP)
    g.enemies.clear()
    var wreck=g.tides.debris[0]
    var live=g.artillery.fire
    var first=0
    var last=0
    var peak=0
    for i in ceili((wreck.span+1.)*30.):
        var step=1./30.
        g.clock+=step
        g.r.time+=step
        g.age_effects(step)
        g.visuals(step)
        if i==9:check(wreck.smolder==0. and live.active==0 and wreck.hull.position.y>-.08,"no instant fire or plunge")
        var events=wreck.charges.filter(func(c):return c.has("origin") and not c.get("skipped",false)).size()
        if events==1 and not first:first=i
        if events==3 and not last:last=i
        peak=maxi(peak,live.active)
        if i==158:check(wreck.hull and wreck.mirror.visible and wreck.mirror.material_override.get_shader_parameter("depths").length()>0.,"shadows follow broken hull")
    print("Ruptures at ",first/30.," ... ",last/30.," peak flames ",peak," span ",wreck.span)
    check(first>10 and last>first+40 and peak>0,"staged bursts")
    check(not wreck.hull and live.active==0 and g.tides.debris.is_empty(),"fire ends under water")
    g.tides.settle(g,6.)
    check(g.tides.debris.is_empty(),"release wreck parts")

func swimming():
    reset()
    var actors=g.wildlife.actors.filter(func(a):return a.kind==2)
    check(actors.size()>10 and actors[0].scale<.15,"small shoal")
    var far=0.
    for i in 250:
        var step=1./30.
        var initial=actors.map(func(a):return [a.p,a.dir,a.speed,a.stamp])
        g.clock+=step
        if i==80:g.wildlife.shock(actors[3].p,true)
        g.wildlife.school(g,step,g.player.p,false)
        for j in actors.size():
            var a=actors[j]
            var start=initial[j]
            if start[3]!=a.stamp:continue
            var dist=a.p.distance_to(start[0])
            far=maxf(far,dist)
            check(absf(angle_difference(a.dir,start[1]))<3.1*step and dist<1.85*step,"bounded turns")
            check(absf(a.speed-start[2])<1.8*step,"bounded acceleration")
    print("Max fish step ",far)
    check(far>.02,"school moves")

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=39
    root.add_child(g)
    g.set_process(false)
    g.d.intro=true
    g.d.hull=2
    g.d.rank[2]=3
    g.d.clear=79
    g.d.quality=3
    g.d.sound=false
    g.apply_settings()
    shoot()
    sinking()
    swimming()
    for a in g.sfx+g.score.tracks+g.powder.voices:a.stop()
    g.artillery.gust.stop()
    g.queue_free()
    await create_timer(.35).timeout
    print("Action QA failures ",failures)
    quit(failures)

