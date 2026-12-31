extends SceneTree

var g
var failures=0

func _initialize():call_deferred("run")

func check(ok,label):
    if not ok:
        failures+=1
        push_error(label)

func sink(model,style,instant=false):
    var b=g.spawn(0,Vector2(0.,6.))
    b.model=model
    b.fate=style
    b.instant_break=instant
    b.cut=Vector3(1.28 if instant else -1.18,.83,.71)
    g.visuals(.01)
    var original=g.views[b.id].node.mesh
    g.hit(b,999999)
    g.enemies.clear()
    var w=g.tides.debris.back()
    check(w.charges.filter(func(c):return c.power>1.5).size()==1,"one main blast")
    if instant:
        check(w.break_at==0. and w.charges[0].at==0. and w.charges[0].power>1.5,"instant main")
        g.tides.settle(g,.016)
        g.artillery.update(g,false,0.)
        check(w.charges[0].has("origin") and not w.charges[0].get("skipped",false),"first frame blast")
        check(w.charges[-1].at>.4 and not w.charges[-1].has("shed"),"delayed secondary")
    else:
        g.tides.settle(g,w.break_at-.04)
        check(w.hull.mesh==original and not w.fore,"intact before main detonation")
        g.tides.settle(g,.06)
    check(w.hull.mesh!=original and w.middle.mesh!=w.hull.mesh and w.fore.mesh!=w.middle.mesh,"separate geometry "+model)
    var expected=1 if model in ["galley","wood"] else (2 if model in ["ship0","ship1","ship4"] else 3)
    check(w.rigs.size()==expected and w.chunks.size()>=7,"correct rigs and debris "+model)
    var nodes=[w.hull,w.middle,w.fore]
    for r in w.rigs:nodes.append(r.node)
    for c in w.chunks:
        if c.node:nodes.append(c.node)
    var damage=w.canvas_damage
    var floated=false
    var raft=false
    var seam_error=0.
    for i in 78:
        g.clock+=.05
        g.tides.settle(g,.05)
        for cut in [-.89,.99]:
            var a=w.hull if cut<0. else w.middle
            var b2=w.middle if cut<0. else w.fore
            var keel=Vector3(cut,.02,0.)
            var gap=a.to_global(keel)-b2.to_global(keel)
            seam_error=maxf(seam_error,Vector2(gap.x,gap.z).length()/w.size)
        if w.chunks.any(func(c):return not c.node and c.afloat>0. and c.has("landed") and not c.has("gone")):
            floated=true
        if w.rigs.any(func(r):return r.has("wet") and w.age-r.wet>.65 and r.node.visible):raft=true
        check(w.canvas_damage>=damage,"burnt cloth stays torn")
        damage=w.canvas_damage
        if i==25:
            check(w.hull.basis!=w.fore.basis,"ends sag independently")
            var joined=w.middle.transform==w.hull.transform or w.middle.transform==w.fore.transform
            check(joined==(style==0),"matching split "+model)
            var active=w.chunks.filter(func(c):return not c.node and not c.has("gone")).size()
            check(g.tides.wreckage.chips.visible_instance_count==active,"airborne and buoyant planks only")
            if g.d.quality==3:
                var mat=w.mirror.material_override
                check(w.mirror.visible and mat.get_shader_parameter("broken")>.99,"split projection")
                check(mat.get_shader_parameter("span0")!=mat.get_shader_parameter("span2"),"distinct bow and stern shadows")
                check(mat.get_shader_parameter("depths").length()>0.,"shadow survives opening")
        if i==3:check(g.tides.wreckage.chips.visible_instance_count>=7,"airborne debris")
    for r in w.rigs:
        check(r.has("wet") and r.wet>r.at,"mast enters water "+model)
        check(r.node.transform.is_finite(),"mast orientation")
    check(w.charges.all(func(c):return c.has("shed")),"debris per charge")
    check(w.chunks.all(func(c):return c.has("landed")),"all pieces landed")
    check(floated and raft and w.floaters<=5,"selective buoyancy "+model)
    check(seam_error<.001,"no sideways ejection "+model+" "+str(seam_error))
    g.tides.settle(g,w.span-w.age-.1)
    check(g.tides.wreckage.chips.visible_instance_count==0 and g.tides.wreckage.shaded==0,"no permanent debris")
    if style==0:g.tides.clear()
    else:g.tides.settle(g,14.)
    check(g.tides.debris.is_empty() and not g.tides.wreckage.chips.visible_instance_count,"clear debris")
    await process_frame
    for node in nodes:check(not is_instance_valid(node),"free part")

func distribution():
    var counts=[0,0,0]
    var durations=[]
    for j in 128:
        var b=g.spawn(0,Vector2(0.,6.))
        g.visuals(.01)
        var state=g.rng.state
        g.tides.remember_ship(g,b)
        var w=g.tides.debris.back()
        durations.append(w.span)
        check(w.span>=8.4 and w.span<=13.,"ordinary wreck lifetime")
        check(g.rng.state==state,"cosmetic randomness is independent")
        counts[0 if not w.instant else (1 if w.style==0 else 2)]+=1
        if w.instant:check(w.style in [0,6] and w.break_at==0.,"instant break style")
        g.tides.clear()
        g.enemies.clear()
        if j%16==15:await process_frame
    print("Random sinking durations ",durations.min()," .. ",durations.max())
    check(durations.max()-durations.min()>3.5,"varied lifetimes")
    print("Natural wrecks by delayed, instant double, instant triple ",counts)
    check(counts[0]>64 and counts[1]>0 and counts[2]>0,"all schedules reachable")
    for flag in ["cooked","detonated"]:
        var b=g.spawn(0,Vector2(0.,6.))
        b[flag]=true
        b.instant_break=true
        g.visuals(.01)
        g.tides.remember_ship(g,b)
        var w=g.tides.debris.back()
        check(w.style==5 and w.break_at>2.,"preserve staged powder blast")
        g.tides.clear()
        g.enemies.clear()

func heavy_wrecks():
    for boss in [false,true]:
        var times=[]
        for i in 12:
            var ship=g.spawn(8,Vector2(2.,6.))
            ship.boss=boss
            g.visuals(.01)
            g.tides.remember_ship(g,ship)
            var w=g.tides.debris.back()
            times.append(w.span)
            check(w.span>=(12. if boss else 10.) and w.span<=(17. if boss else 15.),"heavy wreck range")
            if boss and i==11:
                g.r.won=true
                g.d.cinema=true
                g.tides.settle(g,.24)
                g.phase("victory")
                check(absf(g.finish_length-(w.span-.24+.64))<.01,"boss scene covers last plunge")
                g.d.cinema=false
                g.phase("victory")
                check(g.finish_length==.7,"short finish")
            g.tides.clear()
            g.enemies.clear()
        check(times.max()-times.min()>1.,"varied heavy lifetime")
        print("Boss " if boss else "Elite ",times.min()," .. ",times.max())
        await process_frame

func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    g.map_seed=310
    root.add_child(g)
    g.set_process(false)
    g.d.intro=true
    g.d.hull=3
    g.d.clear=80
    g.d.sound=false
    g.apply_settings()
    g.start(5)
    g.player.p=Vector2.ZERO
    g.enemies.clear()
    g.r.sites.clear()
    g.shots.clear()
    g.shots.append({"arrow":true,"good":true,"start":Vector2.ZERO,"p":Vector2.RIGHT,"v":Vector2.RIGHT*g.archery.SPEED,"flight":6.,"lift":1.,"h0":1.,"h1":1.})
    g.archery.draw(g,true)
    check(absf(g.archery.batch.get_instance_transform(0).basis.x.length()-.32)<.001,"arrow size")
    g.shots.clear()
    check(g.SHELL_SPEED==15.5 and g.archery.SPEED==17.5 and g.SALVO_FLIGHT==.82,"flight speeds and independent barrage")
    for style in [0,6]:
        g.d.quality=0 if style==0 else 3
        for model in ["scarlet","galley","admiral","wood","ship0","ship1","ship2","ship3","ship4","ship5","ship6","ship7"]:
            await sink(model,style)
            await sink(model,style,true)
    await distribution()
    await heavy_wrecks()
    g.queue_free()
    await create_timer(.25).timeout
    print("48 wrecks, fracture QA failures ",failures)
    quit(failures)

