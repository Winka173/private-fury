extends SceneTree
var g
var errors=0
func _initialize():call_deferred("run")
func verify(ok,label):
    if not ok:
        errors+=1
        push_error(label)
func key(code):
    var ev=InputEventKey.new()
    ev.keycode=code
    ev.pressed=true
    g.ui._input(ev)
func click(where,button=MOUSE_BUTTON_LEFT,down=true):
    var ev=InputEventMouseButton.new()
    ev.button_index=button
    ev.position=where
    ev.pressed=down
    g.ui._input(ev)
func run():
    g=load("res://sea.tscn").instantiate()
    g.test=true
    root.add_child(g)
    g.set_process(false)
    g.ui.cover=true
    await process_frame
    key(KEY_DOWN)
    key(KEY_ENTER)
    verify(g.ui.leaf==1,"options")
    await process_frame
    await process_frame
    g.ui.dispatch(["quality",1])
    verify(g.d.quality==1,"quality")
    g.ui.dispatch("motion")
    verify(not g.d.shake,"shake")
    g.ui.dispatch("visual_light")
    verify(not g.d.flashes,"light")
    key(KEY_ESCAPE)
    key(KEY_UP)
    key(KEY_ENTER)
    verify(not g.ui.cover,"start")
    g.d.intro=true
    g.d.clear=30
    g.home()
    for i in 8:
        key(KEY_1+i)
        verify(g.tab==g.TABS[i],"tab "+str(i))
        await process_frame
    key(KEY_ESCAPE)
    verify(g.tab=="Cảng","return to harbor")
    key(KEY_1)
    key(KEY_ENTER)
    verify(g.mode=="play" and g.r.n==30,"sail")
    g.r.start=true
    key(KEY_TAB)
    verify(g.radar,"map")
    key(KEY_TAB)
    var orig=g.zoom
    click(Vector2.ZERO,MOUSE_BUTTON_WHEEL_UP)
    verify(g.zoom>orig,"wheel")
    key(KEY_ESCAPE)
    verify(g.mode=="pause","pause")
    key(KEY_SPACE)
    g.r.charge=100.
    key(KEY_SPACE)
    verify(g.r.barrage.size()==9 and g.r.charge==0.,"auto salvo")
    key(KEY_SPACE)
    verify(g.r.salvos==1,"no duplicate")
    key(KEY_ESCAPE)
    var t=g.r.time
    g._process(.1)
    verify(g.r.time==t and g.r.barrage.size()==9,"pause freezes salvo")
    key(KEY_ESCAPE)
    g.r.time+=g.SALVO_FLIGHT-.01
    g.bombard(.05)
    verify(g.r.barrage.size()==9,"no early impact")
    g.r.time+=.31
    g.bombard(.05)
    verify(g.r.barrage.size()==6,"staggered broadsides")
    g.r.time+=1.1
    g.bombard(.05)
    verify(not g.r.barrage,"resolve shells")
    g.r.charge=100.
    var target=Vector2(7.,3.)
    click(g.project(target),MOUSE_BUTTON_RIGHT,true)
    verify(g.ui.aiming,"aiming")
    click(g.project(target),MOUSE_BUTTON_RIGHT,false)
    verify(g.r.salvos==2 and g.r.barrage[4][1].distance_to(target)<.05,"direct aim")
    g.draw_cards()
    key(KEY_1)
    verify(g.mode!="cards","card choice")
    g.start(29)
    g.r.start=true
    g.r.time=40.
    g.r.ambush=39.
    g.schedule()
    var magazine=null
    for e in g.enemies:
        if e.has("magazine"):magazine=e
    verify(magazine!=null,"magazine convoy")
    if magazine:
        g.hit(magazine,1000000)
        verify(g.r.convoys==1 and g.r.kills>=3,"blast chain")
    var boss=g.spawn(8,Vector2(9,0),true)
    g.arrive(boss)
    t=g.r.time
    g._process(.07)
    verify(g.r.time==t and g.reveal!=null,"arrival freezes clock")
    key(KEY_SPACE)
    verify(g.reveal==null and g.cam.projection==Camera3D.PROJECTION_ORTHOGONAL,"skip")
    g.start(2)
    g.r.start=true
    g.r.time=65.
    g.r.ambush=60.
    g.schedule()
    g.visuals(.016)
    var transport=null
    for e in g.enemies:
        if e.has("bullion"):transport=e
    verify(transport!=null,"treasure escort")
    if transport:
        var old_gold=g.r.gold
        g.hit(transport,999999)
        g.hit(transport,999999)
        verify(g.r.gold-old_gold==45,"one cargo prize")
        verify(g.tides.debris.size()==1,"cosmetic wreck")
        g.tides.settle(g,2.5)
        verify(g.tides.debris[0].hull!=null,"foundering hull remains visible")
        g.tides.settle(g,g.tides.debris[0].span-2.5+.05)
        verify(g.tides.debris.is_empty(),"ship sinks")
        g.tides.settle(g,6.)
        verify(g.tides.debris.is_empty(),"debris cleaned")
    for j in 5000:
        g.player.p=Vector2.from_angle(j*.2)*12.
        g.r.time+=1.3
        g.sample_track()
    verify(g.r.track.points.size()<=480,"bounded log")
    g.finish(true)
    verify(g.d.charts[0].has("treasure"),"treasure map")
    g.home()
    verify(g.tides.workers.size()==3 and g.tides.traffic.size()==2,"port actors")
    g.tides.pier_time=77.
    g.visuals(.016)
    verify(g.tides.night>.9,"night at pier")
    g.start(0)
    g.r.time=65.
    g.r.ambush=60.
    g.schedule()
    for e in g.enemies:verify(not e.has("bullion"),"first level unchanged")
    g.start(1)
    g.r.time=64.
    g.r.ambush=61.
    g.schedule()
    var previous=g.r.gold
    g.r.time+=46.
    g.schedule()
    verify(g.r.gold==previous and g.r.last_cargo==0,"skipping cargo")
    for e in g.enemies:verify(not e.has("bullion"),"cargo left")
    g.home()
    for a in g.sfx:a.stop()
    g.queue_free()
    await create_timer(.22).timeout
    print("Desktop QA failures ",errors)
    quit(errors)

