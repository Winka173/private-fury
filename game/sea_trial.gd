extends RefCounted
# Runs from port only. Never writes to the captain's book.
var saved={}
var start_us=0
var last_us=0
var elapsed=0.
var stage=0
var gpu_timer=false
var preparation=0
var warmup_us=0
var setup_ms=[]
var done=false
var times=[PackedFloat32Array(),PackedFloat32Array()]
var stats=[]
var gpu_ms=[PackedFloat32Array(),PackedFloat32Array()]
var history=PackedFloat32Array()
var inputs=PackedFloat32Array()
var pending=0
var device=""
var strikes=0
var pulse=0.
var written=false
var min_scale=1.
var column=0
var peak_ms=0.

func begin(g):
    if g.mode!="home" or g.ui.cover or saved:return
    warmup_us=Time.get_ticks_usec()
    saved={"book":g.book,"seed":g.map_seed,"zoom":g.zoom,"clock":g.clock,"meter":g.meter.enabled,"radar":g.radar}
    g.book=g.Book.new()
    g.book.path=""
    g.d=g.book.d
    for key in ["quality","density","cap","samples","adaptive","flashes","sound","music","volume","shake"]:
        g.d[key]=saved.book.d[key]
    g.d.clear=80
    g.d.intro=true
    g.d.rank[2]=4
    g.d.hull=2
    g.map_seed=686
    g.radar=false
    g.zoom=.85
    g.start(29)
    g.clock=0.
    g.r.time=129.
    g.r.start=true
    g.r.loot.clear()
    g.enemies.clear()
    g.storm=.96
    g.wildlife.rain=.84
    g.meter.enabled=true
    g.apply_settings()
    min_scale=g.meter.base
    gpu_timer=not RenderingServer.get_video_adapter_name().to_lower().contains("emulator")
    if gpu_timer:RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(),true)
    populate(g,12,26)
    g.visuals(.016)
    g.ui.release()

func populate(g,count,rounds):
    for j in range(g.enemies.size(),count):
        var angle=j*2.39996
        var pos=Vector2.from_angle(angle)*(5.+(j%7)*1.98)
        var e=g.spawn(j%6,g.constrain(pos,1.1))
        if j%4==1:
            e.hp=roundi(e.max*.18)
            e.weathering=.82
            e.smolder=.86
            e.burn=30.
    for j in range(g.shots.size(),rounds):
        var axis=Vector2.from_angle(j*2.4)
        g.shots.append({"p":axis*(3.+j%13),"v":axis*12.,"good":j%3==0,"type":-1})
    if count==40:
        g.vortex=Vector2(7.,4.)
        g.r.extra_vortex=[Vector2(-6.,1.),g.r.time+30.,true,g.r.time]

func tick(g,dt):
    if done:return
    var now=Time.get_ticks_usec()
    # Give both scenes time to compile shaders before starting their clocks.
    if preparation<4:
        preparation+=1
        last_us=now
    elif not start_us:
        setup_ms.append((now-warmup_us)*.001)
        start_us=now
        g.meter.last=0
        last_us=now
        if stage==1:start_us-=9000000
    elapsed=(now-start_us)*.000001 if start_us else (9. if stage==1 else 0.)
    if last_us and now>last_us and ((stage==0 and elapsed>=2.) or (stage==1 and elapsed>=10.)):
        var ms=(now-last_us)*.001
        times[stage].append(ms)
        var gpu=RenderingServer.viewport_get_measured_render_time_gpu(g.get_viewport().get_viewport_rid()) if gpu_timer else 0.
        if gpu>0. and is_finite(gpu):gpu_ms[stage].append(gpu)
        peak_ms=maxf(peak_ms,ms)
        if elapsed>=column*.125:
            history.append(peak_ms)
            peak_ms=0.
            column=int(elapsed*8.)+1
    last_us=now
    if stage==0 and elapsed>=9.:
        stage=1
        preparation=0
        start_us=0
        elapsed=9.
        warmup_us=now
        populate(g,40,112)
    min_scale=minf(min_scale,g.meter.scale)
    if elapsed>=20. and stage==1:
        finish(g)
        return
    if start_us:g.meter.sample(g)
    g.powder.update(g,dt)
    g.clock+=dt
    g.r.time+=dt
    if stage:
        g.funnel=12.
        g.r.funnel_age=elapsed-9.
    g.age_effects(dt)
    for e in g.enemies:e.dir+=dt*.31
    for shot in g.shots:
        shot.p+=shot.v*dt
        if shot.p.length_squared()>289.:shot.p=shot.v*.15
    if elapsed>=strikes*.23:
        var index=(strikes*7)%g.enemies.size()
        var foe=g.enemies[index]
        g.effect(foe.p,"hit")
        g.impact(foe,foe.p,Vector2.from_angle(strikes),0)
        strikes=int(elapsed/.23)+1
    pulse=maxf(0.,pulse-dt)
    g.visuals(dt)
    g.ui.queue_redraw()

func press(kind):
    if done or pending or elapsed<2.:return
    device=kind
    pulse=.24
    pending=Time.get_ticks_usec()
    RenderingServer.frame_post_draw.connect(rendered,CONNECT_ONE_SHOT)

func rendered():
    if pending and not done and saved:inputs.append((Time.get_ticks_usec()-pending)*.001)
    pending=0

func summarize(a):
    if a.is_empty():return {"frames":0,"fps":0.,"p50":0.,"p95":0.,"slow":0}
    a.sort()
    var total=0.
    var slow=0
    for ms in a:
        total+=ms
        if ms>50.:slow+=1
    return {"frames":a.size(),"fps":1000.*a.size()/maxf(total,.001),"p50":a[(a.size()-1)/2],"p95":a[ceili(.95*a.size())-1],"slow":slow}

func finish(g):
    done=true
    g.artillery.gust.stop()
    stats=[summarize(times[0]),summarize(times[1]),summarize(inputs)]
    if gpu_timer:RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(),false)
    for j in 2:
        stats[j].gpu_ms=summarize(gpu_ms[j]).p50 if gpu_ms[j].size()>=10 else null
    var report={"setup_ms":setup_ms,"game":ProjectSettings.get_setting("application/config/version"),"platform":OS.get_name(),"adapter":RenderingServer.get_video_adapter_name(),"size":str(g.get_viewport().size),"quality":g.d.quality,"fps_cap":Engine.max_fps,"base_scale":g.meter.base,"min_scale":min_scale,"normal":stats[0],"storm":stats[1],"input_samples":inputs.size(),"input_p50_ms":stats[2].p50,"input_p95_ms":stats[2].p95}
    var file=FileAccess.open("user://sea-trial-test.json" if g.test else "user://sea-trial.json",FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(report,"  "))
        file.flush()
        written=file.get_error()==OK
        file.close()
    print("Sea trial ",JSON.stringify(report))
    g.ui.queue_redraw()

func close(g):
    if not saved:return
    if gpu_timer:RenderingServer.viewport_set_measure_render_time(g.get_viewport().get_viewport_rid(),false)
    g.artillery.gust.stop()
    g.meter.enabled=saved.meter
    g.clock=saved.clock
    g.map_seed=saved.seed
    g.zoom=saved.zoom
    g.radar=saved.radar
    g.funnel=0.
    g.strike=0.
    g.home()
    g.book=saved.book
    g.d=g.book.d
    g.route=mini(79,g.d.clear)
    saved={}
    g.tab=g.TABS[7]
    g.build_port()
    g.apply_settings()
    g.visuals(.0)
    g.ui.release()
    g.trial=null
